import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/pix_key.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/member_avatar.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/status_badge.dart';
import '../../friends/data/friend_repository.dart';
import '../data/people_repository.dart';
import '../data/person_models.dart';

/// Perfil de uma pessoa (autor, 31/10: "clicar e abrir o perfil dela").
/// Abre de qualquer lugar onde aparece alguém (Amigos, Pessoas da panela,
/// busca do convite): foto grande, nome, e-mail, o que vocês têm em comum,
/// a chave Pix quando faz sentido e a ação de amizade que cabe agora.
///
/// [preview]: o cartão já buscado (ex.: pela busca por e-mail), sem nova
/// chamada. Devolve `true` se a relação mudou (convite enviado ou aceito),
/// pra quem abriu recarregar a lista.
Future<bool?> showPersonSheet(
  BuildContext context, {
  required String userId,
  required String name,
  PersonCard? preview,
  PeopleRepository? people,
  FriendRepository? friends,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (_) => _PersonSheet(
      userId: userId,
      name: name,
      preview: preview,
      people: people ?? PeopleRepository(),
      friends: friends ?? FriendRepository(),
    ),
  );
}

/// Frase curta da relação, usada também na busca do convite.
String personRelationLabel(PersonRelation r) => switch (r) {
  PersonRelation.you => 'Este é você',
  PersonRelation.friend => 'Vocês já são amigos',
  PersonRelation.sent => 'Convite de amizade enviado',
  PersonRelation.received => 'Te convidou para ser amigo',
  PersonRelation.none => 'Ainda não são amigos',
};

const _months = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String _monthYear(DateTime d) {
  final l = d.toLocal();
  return '${_months[l.month - 1]} de ${l.year}';
}

class _PersonSheet extends StatefulWidget {
  const _PersonSheet({
    required this.userId,
    required this.name,
    required this.preview,
    required this.people,
    required this.friends,
  });

  final String userId;
  final String name;
  final PersonCard? preview;
  final PeopleRepository people;
  final FriendRepository friends;

  @override
  State<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends State<_PersonSheet> {
  PersonCard? _card;
  String? _error;
  bool _busy = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _card = widget.preview;
    if (_card == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final c = await widget.people.fetchCard(widget.userId);
      if (mounted) setState(() => _card = c);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível carregar o perfil.');
    }
  }

  Future<void> _act() async {
    final c = _card;
    if (c == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (c.relacao == PersonRelation.none) {
        await widget.friends.sendRequest(c.email);
        _card = c.copyWith(relacao: PersonRelation.sent);
        AppSnackBar.showOn(messenger, 'Convite enviado para ${c.nome}.', tone: SnackTone.success);
      } else if (c.relacao == PersonRelation.received && c.solicitacaoId != null) {
        await widget.friends.acceptRequest(c.solicitacaoId!);
        _card = c.copyWith(relacao: PersonRelation.friend, amigosDesde: DateTime.now());
        AppSnackBar.showOn(messenger, 'Agora você e ${c.nome} são amigos.', tone: SnackTone.success);
      }
      _changed = true;
    } on ApiException catch (e) {
      AppSnackBar.showOn(messenger, e.message, tone: SnackTone.error);
    } catch (_) {
      AppSnackBar.showOn(messenger, 'Não foi possível concluir. Tente de novo.', tone: SnackTone.error);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _copyPix(String key) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: key));
    AppSnackBar.showOn(messenger, 'Chave Pix copiada.', tone: SnackTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final c = _card;
    final name = c?.nome ?? widget.name;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 10, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: colors.lineStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: MemberAvatar(
                userId: widget.userId,
                name: name,
                size: 88,
                radius: 28,
                backgroundColor: colors.surfaceAlt,
                foregroundColor: colors.textBody,
                fontSize: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(name, textAlign: TextAlign.center, style: AppTypography.screenTitle.on(colors.text)),
            if (c != null) ...[
              const SizedBox(height: 3),
              Text(c.email, textAlign: TextAlign.center, style: AppTypography.meta.on(colors.textMuted)),
              const SizedBox(height: 12),
              Center(
                child: StatusBadge(label: personRelationLabel(c.relacao), tone: StatusBadgeTone.neutral),
              ),
              const SizedBox(height: 18),
              _Facts(card: c),
              if (c.temChavePix) ...[
                const SizedBox(height: 10),
                _PixRow(pix: c.chavePix!, onCopy: () => _copyPix(c.chavePix!)),
              ],
              ..._action(c),
            ] else if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!, textAlign: TextAlign.center, style: AppTypography.body.on(colors.textMuted)),
              const SizedBox(height: 12),
              AppButton(label: 'Tentar de novo', variant: AppButtonVariant.outline, height: 46, onPressed: _load),
            ] else ...[
              const SizedBox(height: 16),
              const Skeleton(
                child: Column(
                  children: [
                    FractionallySizedBox(widthFactor: 0.6, child: SkeletonBox(height: 12)),
                    SizedBox(height: 18),
                    SkeletonBox(height: 64, radius: 16),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            AppButton(
              label: 'Fechar',
              variant: AppButtonVariant.outline,
              height: 46,
              onPressed: () => Navigator.of(context).pop(_changed),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _action(PersonCard c) {
    final String? label = switch (c.relacao) {
      PersonRelation.none => 'Adicionar amigo',
      PersonRelation.received => 'Aceitar convite de amizade',
      _ => null,
    };
    if (label == null) return const [];
    return [
      const SizedBox(height: 16),
      AppButton(
        label: label,
        icon: c.relacao == PersonRelation.none ? LucideIcons.userPlus : LucideIcons.userCheck,
        height: 50,
        loading: _busy,
        onPressed: _busy ? null : _act,
      ),
    ];
  }
}

/// Panelas juntas, amizade e tempo de Panela, em linhas com ícone.
class _Facts extends StatelessWidget {
  const _Facts({required this.card});

  final PersonCard card;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = <(IconData, String)>[
      if (card.relacao != PersonRelation.you)
        (
          LucideIcons.cookingPot,
          switch (card.panelasJuntas) {
            0 => 'Nenhuma panela em comum',
            1 => '1 panela em comum',
            final n => '$n panelas em comum',
          },
        ),
      if (card.amigosDesde != null) (LucideIcons.heartHandshake, 'Amigos desde ${_monthYear(card.amigosDesde!)}'),
      (LucideIcons.calendarDays, 'No Panela desde ${_monthYear(card.membroDesde)}'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: i == 0
                  ? null
                  : BoxDecoration(
                      border: Border(top: BorderSide(color: colors.divider)),
                    ),
              child: Row(
                children: [
                  Icon(rows[i].$1, size: 16, color: colors.textBody),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rows[i].$2, style: AppTypography.meta.on(colors.textBody))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PixRow extends StatelessWidget {
  const _PixRow({required this.pix, required this.onCopy});

  final String pix;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.qrCode, size: 16, color: colors.textBody),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Chave Pix', style: AppTypography.listRowSub.on(colors.textMuted)),
                Text(
                  displayPixKey(pix),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.text),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onCopy,
            icon: Icon(LucideIcons.copy, size: 15, color: colors.text),
            label: Text('Copiar', style: AppTypography.listRowName.copyWith(fontSize: 12.5).on(colors.text)),
          ),
        ],
      ),
    );
  }
}
