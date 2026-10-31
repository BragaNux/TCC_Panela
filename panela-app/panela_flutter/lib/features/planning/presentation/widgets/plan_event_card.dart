import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/plan_models.dart';
import 'plan_format.dart';

/// Card "Evento" da `PlanScreen`: data prevista, local e orçamento total
/// (teto opcional). Tocar o card abre o diálogo de edição (`onEdit`), a não
/// ser que a panela esteja finalizada (`onEdit` nulo → sem lápis, sem toque).
class PlanEventCard extends StatelessWidget {
  const PlanEventCard({super.key, required this.info, required this.onEdit});

  final PlanInfo? info;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final data = info?.dataPrevista;
    final dias = data == null ? 1 : planEventDays(data, info?.dataFim);
    final local = info?.local;
    final teto = info?.orcamentoTotal;

    return AppCard(
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Evento', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
              const Spacer(),
              if (onEdit != null) Icon(LucideIcons.pencil, size: 15, color: colors.textMuted),
            ],
          ),
          const SizedBox(height: 12),
          _InfoRow(
            icon: LucideIcons.calendarDays,
            label: dias > 1 ? 'Período ($dias dias)' : 'Data prevista',
            value: data == null ? null : formatPlanPeriod(data, info?.dataFim),
            placeholder: 'Não definida',
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: LucideIcons.mapPin,
            label: 'Local',
            value: (local == null || local.trim().isEmpty) ? null : local,
            placeholder: 'Não definido',
          ),
          const SizedBox(height: 10),
          _InfoRow(
            icon: LucideIcons.walletMinimal,
            label: 'Orçamento total',
            valueWidget: teto == null ? null : MoneyText(teto, size: 13.5, tone: MoneyTone.neutral),
            placeholder: 'Sem teto (usa a soma das reservas)',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.placeholder,
    this.value,
    this.valueWidget,
  });

  final IconData icon;
  final String label;
  final String placeholder;
  final String? value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final defined = value != null || valueWidget != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, size: 15, color: colors.textBody),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.body.copyWith(fontSize: 12, height: 1.2, color: colors.textMuted)),
              const SizedBox(height: 2),
              if (valueWidget != null)
                valueWidget!
              else
                Text(
                  value ?? placeholder,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.listRowName
                      .copyWith(fontSize: 13.5, fontWeight: defined ? FontWeight.w600 : FontWeight.w400)
                      .on(defined ? colors.text : colors.textMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
