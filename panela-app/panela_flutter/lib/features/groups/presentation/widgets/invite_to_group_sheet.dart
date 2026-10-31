import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../friends/data/friend_models.dart';
import '../../../friends/data/friend_repository.dart';

/// Convida amigos pra uma panela que já existe (autor, 31/10: "adicionar
/// pessoas no grupo depois de criado"). Lista os amigos que ainda não estão
/// nem foram convidados, com a mesma caixa de marcar da Nova panela.
///
/// [alreadyIn]: ids de membros ativos e convidados pendentes.
/// [onInvite] manda os convites e devolve `null` ou a mensagem de erro.
/// Devolve quantas pessoas foram convidadas (`null` = fechou sem convidar).
Future<int?> showInviteToGroupSheet(
  BuildContext context, {
  required Set<String> alreadyIn,
  required Future<String?> Function(List<String> userIds) onInvite,
  FriendRepository? friends,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
    builder: (_) => _InviteSheet(alreadyIn: alreadyIn, onInvite: onInvite, friends: friends ?? FriendRepository()),
  );
}

class _InviteSheet extends StatefulWidget {
  const _InviteSheet({required this.alreadyIn, required this.onInvite, required this.friends});

  final Set<String> alreadyIn;
  final Future<String?> Function(List<String> userIds) onInvite;
  final FriendRepository friends;

  @override
  State<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<_InviteSheet> {
  List<Friend>? _available;
  String? _loadError;
  String? _sendError;
  bool _sending = false;
  final _selected = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final all = await widget.friends.fetchFriends();
      final list = all.where((f) => !widget.alreadyIn.contains(f.id)).toList()
        ..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
      if (mounted) setState(() => _available = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    } catch (_) {
      if (mounted) setState(() => _loadError = 'Não foi possível carregar seus amigos.');
    }
  }

  Future<void> _send() async {
    if (_selected.isEmpty) return;
    setState(() {
      _sending = true;
      _sendError = null;
    });
    final error = await widget.onInvite(_selected.toList());
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(_selected.length);
    } else {
      setState(() {
        _sending = false;
        _sendError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final n = _selected.length;
    final available = _available;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: colors.lineStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 18, AppSpacing.lg, 4),
              child: Text('Convidar para a panela', style: AppTypography.screenTitle.on(colors.text)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 12),
              child: Text(
                'Quem você marcar recebe o convite e entra na divisão quando aceitar.',
                style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
              ),
            ),
            Flexible(child: _body(context, available)),
            if (_sendError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 8, AppSpacing.lg, 0),
                child: Text(_sendError!, style: AppTypography.listRowSub.on(colors.pagar)),
              ),
            // Sem ninguém pra convidar, o botão some (desabilitado parecia quebrado).
            if (available == null || available.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 12, AppSpacing.lg, AppSpacing.lg),
                child: AppButton(
                  label: n == 0 ? 'Marque quem convidar' : (n == 1 ? 'Convidar 1 pessoa' : 'Convidar $n pessoas'),
                  icon: LucideIcons.send,
                  height: 50,
                  loading: _sending,
                  onPressed: n == 0 ? null : _send,
                ),
              )
            else
              const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, List<Friend>? available) {
    final colors = context.colors;
    if (_loadError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_loadError!, textAlign: TextAlign.center, style: AppTypography.body.on(colors.textMuted)),
            const SizedBox(height: 10),
            AppButton(label: 'Tentar de novo', variant: AppButtonVariant.outline, height: 44, onPressed: _load),
          ],
        ),
      );
    }
    if (available == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Skeleton(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [SkeletonBox(height: 56, radius: 16), SizedBox(height: 8), SkeletonBox(height: 56, radius: 16)],
          ),
        ),
      );
    }
    if (available.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Icon(LucideIcons.users, size: 18, color: colors.textBody),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Todos os seus amigos já estão nesta panela. Para chamar outra pessoa, '
                  'adicione ela como amiga na aba Amigos.',
                  style: AppTypography.meta.copyWith(height: 1.45).on(colors.textBody),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      itemCount: available.length,
      itemBuilder: (context, i) {
        final f = available[i];
        final on = _selected.contains(f.id);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Material(
            color: on ? colors.receberBg : colors.surfaceAlt,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _sending ? null : () => setState(() => on ? _selected.remove(f.id) : _selected.add(f.id)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                child: Row(
                  children: [
                    MemberAvatar(
                      userId: f.id,
                      name: f.nome,
                      size: 40,
                      radius: 13,
                      backgroundColor: colors.surface,
                      foregroundColor: colors.textBody,
                      fontSize: 14,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            f.nome,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.listRowName.on(colors.text),
                          ),
                          Text(
                            f.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.listRowSub.on(colors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedContainer(
                      duration: AppMotion.durationOf(context, AppMotion.fast),
                      curve: AppMotion.standard,
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: on ? colors.receberSolid : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: on ? null : Border.all(color: colors.lineStrong, width: 1.5),
                      ),
                      child: on ? const Icon(LucideIcons.check, size: 15, color: Colors.white) : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
