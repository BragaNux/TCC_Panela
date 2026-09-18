import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../groups/presentation/widgets/expense_format.dart';

class _CategoryOption {
  const _CategoryOption({required this.label, required this.icon, required this.fillText});
  final String label;
  final IconData icon;

  /// Texto que preenche a descrição ao tocar o chip.
  final String fillText;
}

/// 3 chips de categoria — mesmos ícones (e a mesma lógica de inferência por
/// palavra-chave, `iconForExpense`) já usados na aba Despesas de
/// `GroupDetailScreen` (`group_expenses_tab.dart`), pra não inventar uma
/// segunda taxonomia. O backend não tem campo de categoria (`Expense` não
/// guarda isso) — os chips só preenchem a descrição com um rótulo comum;
/// o ícone "ativo" é inferido da descrição atual, não guardado à parte.
const _categories = [
  _CategoryOption(label: 'Carne', icon: LucideIcons.beef, fillText: 'Churrasco'),
  _CategoryOption(label: 'Bebidas', icon: LucideIcons.cupSoda, fillText: 'Bebidas'),
  _CategoryOption(label: 'Mercado', icon: LucideIcons.shoppingBasket, fillText: 'Mercado'),
];

/// Cartão "Descrição" de `AddExpenseScreen` (1c).
class ExpenseDescriptionCard extends StatelessWidget {
  const ExpenseDescriptionCard({
    super.key,
    required this.controller,
    required this.descricao,
    required this.onChanged,
    required this.onCategoryTap,
  });

  final TextEditingController controller;

  /// Valor atual (espelha [controller].text) — usado só para decidir qual
  /// chip fica destacado (`iconForExpense(descricao)`).
  final String descricao;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeIcon = descricao.trim().isEmpty ? null : iconForExpense(descricao);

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
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                  hintText: 'Do que se trata essa despesa?',
                  hintStyle: AppTypography.input.on(colors.textMuted),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final category in _categories) ...[
                _CategoryChip(
                  option: category,
                  active: activeIcon == category.icon,
                  onTap: () => onCategoryTap(category.fillText),
                ),
                if (category != _categories.last) const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.option, required this.active, required this.onTap});

  final _CategoryOption option;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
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
              Icon(option.icon, size: 14, color: active ? colors.receber : colors.textBody),
              const SizedBox(width: 6),
              Text(
                option.label,
                style: AppTypography.listRowTrailingLegend
                    .copyWith(fontWeight: FontWeight.w600)
                    .on(active ? colors.receber : colors.textBody),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
