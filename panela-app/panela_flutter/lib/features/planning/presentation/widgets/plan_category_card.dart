import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/plan_models.dart';
import 'plan_format.dart';
import 'plan_progress_bar.dart';

/// Card "Por categoria" da `PlanScreen`: uma linha por
/// `progresso.porCategoria` com "realizado / previsto" e a barra de consumo.
class PlanCategoryCard extends StatelessWidget {
  const PlanCategoryCard({super.key, required this.categories});

  final List<PlanCategoryProgress> categories;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Por categoria', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text)),
          const SizedBox(height: 4),
          Text(
            'Previsto vs. realizado por tipo de gasto — só conta o que foi vinculado a um envelope.',
            style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
          ),
          if (categories.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Sem envelopes ainda — as categorias aparecem aqui conforme você adiciona itens.',
                style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textMuted),
              ),
            )
          else ...[
            const SizedBox(height: 6),
            for (final c in categories) _CategoryRow(progress: c),
          ],
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.progress});

  final PlanCategoryProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = planCategoryFor(progress.categoria);
    final over = progress.estourou;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(9)),
            child: Icon(category.icon, size: 15, color: colors.textBody),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.listRowName.copyWith(fontSize: 13.5).on(colors.text),
                      ),
                    ),
                    MoneyText(
                      progress.realizado,
                      size: 13.5,
                      tone: over ? MoneyTone.pagar : MoneyTone.neutral, // M4 do piloto: gasto não é verde
                    ),
                    Text(' de ', style: AppTypography.body.copyWith(fontSize: 11.5, color: colors.textMuted)),
                    MoneyText(progress.previsto, size: 13.5, tone: MoneyTone.neutral),
                  ],
                ),
                const SizedBox(height: 7),
                // `ShareBar`-like: trilho = previsto, preenchimento = realizado.
                PlanProgressBar(fraction: progress.fraction, over: over, height: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
