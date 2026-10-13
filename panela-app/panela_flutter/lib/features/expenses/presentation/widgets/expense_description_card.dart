import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/spend_categories.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/motion.dart';

/// Cartão "Descrição" de `AddExpenseScreen` (1c).
///
/// Chips de categoria (HE04): a **mesma** lista e os mesmos ícones do
/// planejamento (`planCategories` — Comida, Bebida, Mercado, Transporte,
/// Hospedagem, Ingresso, Outros), numa linha rolável. O backend não guarda
/// categoria de despesa, então o chip é só UI: destaca [activeCategory]
/// (escolhida à mão → do envelope vinculado → inferida da descrição) e, com
/// a descrição vazia, preenche com o rótulo da categoria.
class ExpenseDescriptionCard extends StatelessWidget {
  const ExpenseDescriptionCard({
    super.key,
    required this.controller,
    required this.activeCategory,
    required this.onChanged,
    required this.onCategoryTap,
  });

  final TextEditingController controller;

  /// Chave da categoria destacada (`null` = nenhuma).
  final String? activeCategory;
  final ValueChanged<String> onChanged;

  /// Recebe a categoria tocada.
  final ValueChanged<PlanCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Descrição', style: AppTypography.listRowName.copyWith(fontSize: 13).on(colors.text)),
          const SizedBox(height: 10),
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: colors.lineStrong),
            ),
            child: Center(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: AppTypography.input.on(colors.text),
                cursorColor: colors.receber,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: 'Do que se trata essa despesa?',
                  hintStyle: AppTypography.input.on(colors.textMuted),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          // Rolagem lateral até a borda do cartão (sem cortar o último chip
          // no padding de 15). A faixa tem 44 de altura (alvo de toque
          // mínimo) com o chip de 34 centralizado: tocar logo acima ou abaixo
          // do chip também escolhe a categoria.
          SizedBox(
            height: AppSpacing.minTouchTarget,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: planCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final category = planCategories[i];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onCategoryTap(category),
                  child: Center(
                    child: _CategoryChip(
                      category: category,
                      active: activeCategory == category.key,
                      onTap: () => onCategoryTap(category),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.active, required this.onTap});

  final PlanCategory category;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      selected: active,
      button: true,
      child: AnimatedInkSurface(
        color: active ? colors.receberBg : colors.surfaceAlt,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(category.icon, size: 14, color: active ? colors.receber : colors.textBody),
                const SizedBox(width: 6),
                Text(
                  category.label,
                  style: AppTypography.listRowTrailingLegend
                      .copyWith(fontWeight: FontWeight.w600)
                      .on(active ? colors.receber : colors.textBody),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

