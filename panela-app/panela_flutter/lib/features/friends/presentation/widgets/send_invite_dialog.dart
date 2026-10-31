import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../people/data/people_repository.dart';
import '../../../people/data/person_models.dart';
import '../../../people/presentation/person_sheet.dart';
import '../../data/friend_repository.dart';

/// Envia o convite de amizade pro e-mail digitado. Devolve `null` em sucesso
/// ou a mensagem de erro pronta pra mostrar no diálogo (ex: e-mail não
/// cadastrado, já são amigos — `ApiException.message`).
typedef SendInviteHandler = Future<String?> Function(String email);

/// Como o diálogo terminou, pra tela escolher a confirmação.
enum InviteOutcome {
  /// Convite de amizade enviado.
  sent,

  /// A pessoa já tinha te convidado e você aceitou: já são amigos.
  accepted,
}

/// "Convidar amigo" com busca primeiro (autor, 31/10): digita o e-mail,
/// vê quem é (foto, nome, se já são amigos), toca pra abrir o perfil e só
/// então manda o convite. Antes o convite saía às cegas e um e-mail errado
/// só aparecia como erro depois.
///
/// Usado pelo `user-plus` de 1e (Amigos) e pelo "Convidar por e-mail" de 1h
/// (Nova panela); o envio fica com [onSend], de cada viewmodel.
/// [description] troca o texto de ajuda (em 1h deixa claro que é amizade).
Future<InviteOutcome?> showSendInviteDialog(
  BuildContext context, {
  required SendInviteHandler onSend,
  String description = 'Busque pelo e-mail cadastrado no Panela.',
  PeopleRepository? people,
  FriendRepository? friends,
}) {
  return showDialog<InviteOutcome>(
    context: context,
    builder: (_) => _SendInviteDialog(
      onSend: onSend,
      description: description,
      people: people ?? PeopleRepository(),
      friends: friends ?? FriendRepository(),
    ),
  );
}

class _SendInviteDialog extends StatefulWidget {
  const _SendInviteDialog({
    required this.onSend,
    required this.description,
    required this.people,
    required this.friends,
  });

  final SendInviteHandler onSend;
  final String description;
  final PeopleRepository people;
  final FriendRepository friends;

  @override
  State<_SendInviteDialog> createState() => _SendInviteDialogState();
}

class _SendInviteDialogState extends State<_SendInviteDialog> {
  final _emailController = TextEditingController();
  String? _error;
  bool _loading = false;

  /// Pessoa achada pro e-mail que está no campo (some se o e-mail mudar).
  PersonCard? _found;
  String _foundFor = '';

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() {
      if (_found != null && _emailController.text.trim().toLowerCase() != _foundFor) {
        setState(() => _found = null);
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Informe um e-mail válido.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final p = await widget.people.lookup(email);
      if (!mounted) return;
      setState(() {
        _found = p;
        _foundFor = email.toLowerCase();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Não foi possível buscar agora. Confira a conexão.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _invite() async {
    final p = _found;
    if (p == null) return;
    setState(() {
      _error = null;
      _loading = true;
    });
    String? error;
    InviteOutcome? outcome;
    if (p.relacao == PersonRelation.received && p.solicitacaoId != null) {
      try {
        await widget.friends.acceptRequest(p.solicitacaoId!);
        outcome = InviteOutcome.accepted;
      } on ApiException catch (e) {
        error = e.message;
      } catch (_) {
        error = 'Não foi possível aceitar agora.';
      }
    } else {
      error = await widget.onSend(p.email);
      if (error == null) outcome = InviteOutcome.sent;
    }
    if (!mounted) return;
    if (outcome != null) {
      Navigator.of(context).pop(outcome);
    } else {
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _openProfile() async {
    final p = _found;
    if (p == null) return;
    final changed = await showPersonSheet(
      context,
      userId: p.id,
      name: p.nome,
      preview: p,
      people: widget.people,
      friends: widget.friends,
    );
    // O convite pode ter saído (ou sido aceito) de dentro do perfil.
    if (changed == true && mounted) {
      final now = await widget.people.lookup(p.email).catchError((_) => p);
      if (!mounted) return;
      Navigator.of(context).pop(now.relacao == PersonRelation.friend ? InviteOutcome.accepted : InviteOutcome.sent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final p = _found;

    // O botão principal muda com o que a busca achou.
    final (String label, VoidCallback? action) = switch (p?.relacao) {
      null => ('Buscar', _search),
      PersonRelation.none => ('Enviar convite', _invite),
      PersonRelation.received => ('Aceitar convite', _invite),
      PersonRelation.sent => ('Convite já enviado', null),
      PersonRelation.friend => ('Já são amigos', null),
      PersonRelation.you => ('Esse é você', null),
    };

    return Dialog(
      backgroundColor: colors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.receberBg, borderRadius: BorderRadius.circular(11)),
                  child: Icon(LucideIcons.userPlus, size: 17, color: colors.receber),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Convidar amigo',
                    style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(widget.description, style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted)),
            const SizedBox(height: 16),
            AppInput(
              label: 'E-mail',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              prefixIcon: LucideIcons.mail,
              hint: 'amigo@email.com',
              errorText: _error,
            ),
            AnimatedSize(
              duration: AppMotion.durationOf(context, AppMotion.medium),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: p == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _FoundPerson(person: p, onTap: _openProfile),
                    ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancelar',
                    variant: AppButtonVariant.outline,
                    height: 48,
                    onPressed: _loading ? null : () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(label: label, height: 48, loading: _loading, onPressed: _loading ? null : action),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A pessoa achada: foto, nome, e-mail e a relação; tocar abre o perfil.
class _FoundPerson extends StatelessWidget {
  const _FoundPerson({required this.person, required this.onTap});

  final PersonCard person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surfaceAlt,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          child: Row(
            children: [
              MemberAvatar(
                userId: person.id,
                name: person.nome,
                size: 46,
                radius: 15,
                backgroundColor: colors.surface,
                foregroundColor: colors.textBody,
                fontSize: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      person.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowName.on(colors.text),
                    ),
                    Text(
                      personRelationLabel(person.relacao),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                    Text(
                      'Ver perfil',
                      style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.textBody),
                    ),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
