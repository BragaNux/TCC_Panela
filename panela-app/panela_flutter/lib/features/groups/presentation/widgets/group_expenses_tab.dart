import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../data/group_models.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import 'expense_format.dart';

/// Aba "Despesas" de `GroupDetailScreen` (1b): divisores de data + cartão
/// por despesa com o impacto pessoal do usuário logado.
class GroupExpensesTab extends StatelessWidget {
  const GroupExpensesTab({super.key, required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final byDay = viewModel.expensesByDay;

    if (byDay.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Nenhuma despesa lançada ainda nesta panela.',
            textAlign: TextAlign.center,
            style: AppTypography.body.on(colors.textMuted),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        for (final entry in byDay) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              formatExpenseDateHeader(entry.key),
              style: AppTypography.heroLabel.copyWith(color: colors.textMuted),
            ),
          ),
          for (final expense in entry.value) ...[
            AppCard(child: _ExpenseRow(viewModel: viewModel, expense: expense)),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.viewModel, required this.expense});

  final GroupDetailViewModel viewModel;
  final GroupExpense expense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isYou = expense.payerId == viewModel.currentUserId;
    final payerLabel = isYou ? 'Você' : expense.pagadorNome;
    final impacto = viewModel.impactoPessoal(expense);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
          child: Icon(iconForExpense(expense.descricao), size: 18, color: colors.textBody),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                expense.descricao,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.listRowName.copyWith(fontSize: 14, height: 1.35).on(colors.text),
              ),
              const SizedBox(height: 3),
              Text(
                '$payerLabel pagou · dividido entre ${expense.participantesCount}',
                style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            MoneyText(expense.amount, size: 16, tone: MoneyTone.neutral),
            const SizedBox(height: 2),
            MoneyText(
              impacto,
              size: 11.5,
              tone: MoneyTone.auto,
              signed: true,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ],
    );
  }
}
