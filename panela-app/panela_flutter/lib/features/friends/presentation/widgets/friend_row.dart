import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/friend_models.dart';
import 'friend_format.dart';

/// Uma linha de amigo nas seções "CONTAS ABERTAS"/"EM DIA" (1e). Não reusa
/// `ListRow` porque cada seção precisa de um estilo de valor diferente
/// (assinado 15/700 x neutro 13.5/600) e a seção em aberto ganha uma barra
/// de ações inteira sob a linha — mais controle do que `ListRow` expõe hoje.
class FriendRow extends StatelessWidget {
  const FriendRow({
    super.key,
    required this.friend,
    this.onPagarPix,
    this.onCobrar,
    this.onVerContas,
  });

  final Friend friend;

  /// Só chamado quando `friend.saldo < 0` (você deve).
  final VoidCallback? onPagarPix;

  /// Só chamado quando `friend.saldo > 0` (te devem).
  final VoidCallback? onCobrar;
  final VoidCallback? onVerContas;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = friend.contaAberta;
    final voceDeve = friend.saldo < 0;

    final Color avatarBg;
    final Color avatarFg;
    if (!open) {
      avatarBg = colors.surfaceAlt;
      avatarFg = colors.textBody;
    } else if (voceDeve) {
      avatarBg = colors.pagarBg;
      avatarFg = colors.pagar;
    } else {
      avatarBg = colors.receberBg;
      avatarFg = colors.receber;
    }

    final String subtitle;
    final Color subtitleColor;
    if (open) {
      if (friend.temChavePix) {
        subtitle = '${formatPanelasJuntas(friend.panelasJuntas)} · Pix cadastrado';
        subtitleColor = colors.textMuted;
      } else {
        subtitle = 'Sem chave Pix cadastrada';
        subtitleColor = colors.pagar;
      }
    } else {
      subtitle = formatPanelasJuntas(friend.panelasJuntas);
      subtitleColor = colors.textMuted;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MemberAvatar(
                name: friend.nome,
                size: 42,
                radius: 13,
                backgroundColor: avatarBg,
                foregroundColor: avatarFg,
                fontSize: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowName.copyWith(fontSize: 14.5).on(colors.text),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowSub.on(subtitleColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (open)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MoneyText(friend.saldo, size: 15, signed: true, tone: MoneyTone.auto),
                    const SizedBox(height: 2),
                    Text(
                      voceDeve ? 'você deve' : 'te devem',
                      style: AppTypography.listRowTrailingLegend.on(colors.textMuted),
                    ),
                  ],
                )
              else
                Text(
                  'R\$ 0,00',
                  style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.textMuted),
                ),
            ],
          ),
        ),
        if (open) ...[
          Row(
            children: [
              Expanded(
                child: voceDeve
                    ? AppButton(
                        label: 'Pagar com Pix',
                        icon: LucideIcons.qrCode,
                        height: 40,
                        onPressed: onPagarPix,
                      )
                    : AppButton(
                        label: 'Cobrar',
                        icon: LucideIcons.bellRing,
                        variant: AppButtonVariant.outline,
                        height: 40,
                        onPressed: onCobrar,
                      ),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Ver contas',
                variant: AppButtonVariant.outline,
                height: 40,
                expand: false,
                onPressed: onVerContas,
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
