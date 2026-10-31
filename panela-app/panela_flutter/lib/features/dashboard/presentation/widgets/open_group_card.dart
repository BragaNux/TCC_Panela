import 'package:flutter/material.dart';

import '../../../../core/widgets/group_avatar.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/share_bar.dart';
import '../../data/dashboard_models.dart';
import 'dashboard_format.dart';

/// Cartão de "Panelas abertas" (1a): nome, "N pessoas · M despesas", total
/// à direita com a linha de status do usuário ("sobra R$ X pra você" /
/// "você deve R$ X" / "em dia") e o `ShareBar` de 6px de quem pagou o quê.
class OpenGroupCard extends StatelessWidget {
  const OpenGroupCard({super.key, required this.summary, required this.onTap});

  final OpenGroupSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final saldo = summary.saldoUsuario;

    final String status;
    final Color statusColor;
    if (saldo > 0.005) {
      status = 'Sobra ${formatBrl(saldo)} pra você';
      statusColor = colors.receber;
    } else if (saldo < -0.005) {
      status = 'Você deve ${formatBrl(saldo)}';
      statusColor = colors.pagar;
    } else {
      status = 'Em dia';
      statusColor = colors.textMuted;
    }

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GroupAvatar(
                fotoUrl: summary.group.fotoUrl,
                size: 42,
                radius: 13,
                backgroundColor: colors.surfaceAlt,
                iconColor: colors.textBody,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      summary.group.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowName.copyWith(height: 1.3).on(colors.text),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      formatGroupMeta(
                        pessoas: summary.activeMemberCount,
                        despesas: summary.expenseCount,
                        pendentes: summary.pendingInviteCount,
                      ),
                      style: AppTypography.metaSmall.copyWith(fontSize: 12).on(colors.textMuted),
                    ),
                    // Só aparece na aba Panelas (o Início lista só abertas).
                    if (summary.group.finalizado) ...[
                      const SizedBox(height: 8),
                      const StatusBadge(label: 'Encerrada', tone: StatusBadgeTone.pagar),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedMoneyText(summary.total, size: 16, tone: MoneyTone.neutral),
                  const SizedBox(height: 2),
                  Text(status, style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w500).on(statusColor)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ShareBar(parts: summary.paidShares, height: 6),
        ],
      ),
    );
  }
}
