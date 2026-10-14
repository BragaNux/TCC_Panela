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
          // Duas colunas que ocupam a largura toda (antes eram chips do
          // tamanho do texto, sobrando espaço à direita); uma reserva só
          // ocupa a linha inteira.
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              final columns = items.length == 1 ? 1 : 2;
              final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in items)
                    SizedBox(
                      width: width,
                      child: _EnvelopeTile(
                        item: item,
                        active: item.id == selectedId,
                        onTap: () => onSelect(item.id),
                      ),
                    ),
                ],
              );
            },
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

/// Uma reserva: ícone da categoria, nome e "R$ 85 de R$ 100" com uma
/// barrinha do quanto já saiu dela (em `pagar` quando passou do previsto),
/// pra escolher sabendo como cada uma está.
class _EnvelopeTile extends StatelessWidget {
  const _EnvelopeTile({required this.item, required this.active, required this.onTap});

  final PlanItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = planCategoryFor(item.categoria);
    final fg = active ? colors.receber : colors.text;
    final previsto = item.valorPrevisto;
    final realizado = item.valorRealizado;
    final over = previsto > 0 && realizado > previsto;
    final progress = previsto <= 0 ? 0.0 : (realizado / previsto).clamp(0.0, 1.0);

    return Semantics(
      button: true,
      selected: active,
      child: AnimatedInkSurface(
        color: active ? colors.receberBg : colors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(category.icon, size: 15, color: active ? colors.receber : colors.textBody),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        item.descricao,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.listRowTrailingLegend.copyWith(fontSize: 13, fontWeight: FontWeight.w600).on(fg),
                      ),
                    ),
                    if (active) ...[
                      const SizedBox(width: 4),
                      Icon(LucideIcons.check, size: 14, color: colors.receber),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: MoneyText.format(realizado),
                        style: TextStyle(fontWeight: FontWeight.w600, color: over ? colors.pagar : colors.textBody),
                      ),
                      TextSpan(text: ' de ${MoneyText.format(previsto)}'),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(fontSize: 11, height: 1.2, color: colors.textMuted),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 3,
                    backgroundColor: colors.line,
                    color: over ? colors.pagar : colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
