import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/motion.dart';
import '../../../planning/data/plan_models.dart';
import '../../../planning/presentation/widgets/plan_format.dart';
import '../viewmodels/add_expense_viewmodel.dart';

/// Cartão "Vincular a um envelope" de `AddExpenseScreen` (1c, RF03): um chip
/// por item planejado da panela (descrição + previsto). Só é montado quando
/// a panela tem envelopes; tocar o chip ativo desmarca. Quando a reserva foi
/// marcada pela descrição ([autoPick]), uma linha embaixo diz isso e como
/// desfazer, pra escolha automática nunca passar despercebida.
class ExpenseEnvelopeCard extends StatelessWidget {
  const ExpenseEnvelopeCard({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelect,
    this.autoPick,
  });

  final List<PlanItem> items;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final AutoPick? autoPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Descontar de uma reserva',
                  style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.text),
                ),
              ),
              const SizedBox(width: 8),
              const StatusBadge(label: 'opcional', tone: StatusBadgeTone.neutral),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Entra no "realizado" da reserva escolhida no planejamento.',
            style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                _EnvelopeChip(
                  item: item,
                  active: item.id == selectedId,
                  onTap: () => onSelect(item.id),
                ),
            ],
          ),
          RevealSize(
            visible: autoPick != null && selectedId != null,
            contentKey: autoPick,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      autoPick == AutoPick.ai ? LucideIcons.sparkles : LucideIcons.link,
                      size: 13,
                      color: autoPick == AutoPick.ai ? colors.ia : colors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      autoPick == AutoPick.ai
                          ? 'A IA escolheu pela descrição. Toque na reserva pra desfazer.'
                          : 'Escolhida pela descrição. Toque na reserva pra desfazer.',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnvelopeChip extends StatelessWidget {
  const _EnvelopeChip({required this.item, required this.active, required this.onTap});

  final PlanItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = planCategoryFor(item.categoria);
    final fg = active ? colors.receber : colors.textBody;

    return AnimatedInkSurface(
      color: active ? colors.receberBg : colors.surfaceAlt,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(category.icon, size: 14, color: fg),
              const SizedBox(width: 7),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      item.descricao,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowTrailingLegend.copyWith(fontWeight: FontWeight.w600).on(fg),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('previsto ', style: AppTypography.body.copyWith(fontSize: 10.5, height: 1.2, color: colors.textMuted)),
                      MoneyText(
                        item.valorPrevisto,
                        size: 10.5,
                        tone: MoneyTone.neutral,
                        style: TextStyle(color: colors.textMuted, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
