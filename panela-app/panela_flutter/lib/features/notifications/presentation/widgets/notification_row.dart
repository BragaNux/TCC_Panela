import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/notification_models.dart';
import 'notification_format.dart';

/// Ícone 38 radius 12 com fundo por tipo (frame 1i): convite `iaBg`+`users`,
/// despesa `pagarBg`+`receipt`, despesa editada `surfaceAlt`+`pencil`
/// (neutro: a edição pode aumentar ou diminuir sua parte), pagamento `receberBg`+`arrow-down-left`,
/// encerrada `receberBg`+`party-popper`, amizade `surfaceAlt`+
/// `user-round-check`, entrou `receberBg`+`user-plus`, desconhecido
/// `surfaceAlt`+`bell`. Alerta de orçamento: 80% neutro (`gauge`), estourado
/// em `pagar` (`triangle-alert`).
class _KindStyle {
  const _KindStyle(this.icon, this.background, this.foreground);

  final IconData icon;
  final Color background;
  final Color foreground;

  static _KindStyle of(NotificationKind kind, AppColors colors) {
    switch (kind) {
      case NotificationKind.groupInvite:
        return _KindStyle(LucideIcons.users, colors.iaBg, colors.ia);
      case NotificationKind.newExpense:
        return _KindStyle(LucideIcons.receipt, colors.pagarBg, colors.pagar);
      case NotificationKind.expenseUpdated:
        return _KindStyle(LucideIcons.pencil, colors.surfaceAlt, colors.textBody);
      case NotificationKind.payment:
        return _KindStyle(LucideIcons.arrowDownLeft, colors.receberBg, colors.receber);
      case NotificationKind.groupFinalized:
        return _KindStyle(LucideIcons.partyPopper, colors.receberBg, colors.receber);
      case NotificationKind.budgetWarning:
        return _KindStyle(LucideIcons.gauge, colors.surfaceAlt, colors.textBody);
      case NotificationKind.budgetExceeded:
        return _KindStyle(LucideIcons.triangleAlert, colors.pagarBg, colors.pagar);
      case NotificationKind.friendRequest:
      case NotificationKind.friendRequestAccepted:
        return _KindStyle(LucideIcons.userRoundCheck, colors.surfaceAlt, colors.textBody);
      case NotificationKind.memberJoined:
        // HE14: alguém entrar na panela é evento neutro (não é dinheiro a
        // receber) — mesmo tom da amizade.
        return _KindStyle(LucideIcons.userPlus, colors.surfaceAlt, colors.textBody);
      case NotificationKind.unknown:
        return _KindStyle(LucideIcons.bell, colors.surfaceAlt, colors.textBody);
    }
  }
}

/// Uma notificação (1i): ícone por tipo, mensagem 13.5/500 com os nomes em
/// 600, sub 11.5 `textMuted` (tempo relativo · panela), impacto em dinheiro
/// à direita quando houver e o ponto `receber` de 8px quando não lida. Com
/// [pendingInvite], ganha as ações "Entrar" / "Depois" de 44px.
///
/// Não desenha o cartão: quem chama decide se a linha vai sozinha num
/// cartão de não lida (borda `receber`) ou agrupada com outras lidas.
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.notification,
    required this.subtitle,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.pendingInvite = false,
    this.busy = false,
    this.onAccept,
    this.onLater,
    this.message,
  });

  final AppNotification notification;

  /// Texto a exibir no lugar de `notification.message` — ex: convite já
  /// resolvido sem o "Aceite ou recuse" (`NotificationsViewModel.displayMessage`).
  final String? message;
  final String subtitle;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool pendingInvite;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = _KindStyle.of(notification.kind, colors);
    final impacto = notification.impacto;
    final unread = !notification.isRead;

    final base = AppTypography.body.copyWith(fontWeight: FontWeight.w500).on(colors.text);
    final strong = base.copyWith(fontWeight: FontWeight.w600);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: style.background, borderRadius: BorderRadius.circular(12)),
              child: Icon(style.icon, size: 17, color: style.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        for (final span in highlightMessage(message ?? notification.message))
                          TextSpan(text: span.text, style: span.bold ? strong : null),
                      ],
                    ),
                    style: base,
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: AppTypography.listRowSub.on(colors.textMuted)),
                ],
              ),
            ),
            if (impacto != null || unread) ...[
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (impacto != null)
                    MoneyText(
                      impacto,
                      size: 13.5,
                      signed: true,
                      tone: impacto < 0 ? MoneyTone.pagar : MoneyTone.receber,
                    ),
                  if (unread)
                    Padding(
                      padding: EdgeInsets.only(top: 6, right: impacto != null ? 0 : 2),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: colors.receber, shape: BoxShape.circle),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
        if (pendingInvite) ...[
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Entrar',
                  icon: LucideIcons.check,
                  height: AppSpacing.minTouchTarget,
                  loading: busy,
                  onPressed: busy ? null : onAccept,
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Depois',
                variant: AppButtonVariant.outline,
                height: AppSpacing.minTouchTarget,
                expand: false,
                onPressed: busy ? null : onLater,
              ),
            ],
          ),
        ],
      ],
    );

    if (onTap == null) return Padding(padding: padding, child: content);

    return InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: content),
    );
  }
}

/// Cartão de notificação **não lida** (frame 1i): `surface`, borda
/// `receber` a 35% (mesmo padrão de `PendingInvitesCard`, não o hex fixo
/// `#cfe0d6` do handoff), radius 16.
class UnreadNotificationCard extends StatelessWidget {
  const UnreadNotificationCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.card);
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: colors.receber.withValues(alpha: 0.35)),
        boxShadow: appCardShadow,
      ),
      child: Material(
        color: colors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
