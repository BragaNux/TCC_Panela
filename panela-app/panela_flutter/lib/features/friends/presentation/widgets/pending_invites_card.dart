import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../data/friend_models.dart';
import 'friend_format.dart';

/// Cartão "{N} CONVITE(S) ESPERANDO VOCÊ" no topo da tela Amigos (1e) — uma
/// linha por remetente, com "Aceitar"/"Recusar". A borda `#cfe0d6` do
/// handoff não é um token de `AppColors` (é um verde bem claro, só usado
/// aqui) — deriva de `colors.receber` com baixa opacidade em vez de um hex
/// fixo, pra continuar coerente se o tema escuro mudar o tom do verde.
class PendingInvitesCard extends StatefulWidget {
  const PendingInvitesCard({
    super.key,
    required this.requests,
    required this.onAccept,
    required this.onReject,
  });

  final List<FriendRequestInfo> requests;
  final Future<bool> Function(FriendRequestInfo request) onAccept;
  final Future<bool> Function(FriendRequestInfo request) onReject;

  @override
  State<PendingInvitesCard> createState() => _PendingInvitesCardState();
}

class _PendingInvitesCardState extends State<PendingInvitesCard> {
  final _busyIds = <String>{};

  Future<void> _handle(FriendRequestInfo request, Future<bool> Function(FriendRequestInfo) action) async {
    setState(() => _busyIds.add(request.id));
    await action(request);
    if (mounted) setState(() => _busyIds.remove(request.id));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final requests = widget.requests;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.receber.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.mail, size: 15, color: colors.receber),
              const SizedBox(width: 8),
              Text(
                requests.length == 1 ? '1 CONVITE ESPERANDO VOCÊ' : '${requests.length} CONVITES ESPERANDO VOCÊ',
                style: AppTypography.label.on(colors.receber),
              ),
            ],
          ),
          for (var i = 0; i < requests.length; i++) ...[
            if (i > 0) Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: colors.divider),
            ) else
              const SizedBox(height: 12),
            _InviteRow(
              request: requests[i],
              busy: _busyIds.contains(requests[i].id),
              onAccept: () => _handle(requests[i], widget.onAccept),
              onReject: () => _handle(requests[i], widget.onReject),
            ),
          ],
        ],
      ),
    );
  }
}

class _InviteRow extends StatelessWidget {
  const _InviteRow({
    required this.request,
    required this.busy,
    required this.onAccept,
    required this.onReject,
  });

  final FriendRequestInfo request;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MemberAvatar(
              userId: request.senderId,
              name: request.senderNome,
              size: 40,
              radius: 13,
              backgroundColor: colors.receberBg,
              foregroundColor: colors.receber,
              fontSize: 14,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.senderNome,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.listRowName.copyWith(fontSize: 14).on(colors.text),
                  ),
                  Text(
                    formatRelativeTime(request.createdAt),
                    style: AppTypography.listRowSub.on(colors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Aceitar',
                icon: LucideIcons.check,
                height: 44,
                loading: busy,
                onPressed: busy ? null : onAccept,
              ),
            ),
            const SizedBox(width: 8),
            AppButton(
              label: 'Recusar',
              variant: AppButtonVariant.danger,
              height: 44,
              expand: false,
              onPressed: busy ? null : onReject,
            ),
          ],
        ),
      ],
    );
  }
}
