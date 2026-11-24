import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../expenses/presentation/screens/add_expense_screen.dart';
import '../../data/group_models.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import 'expense_format.dart';

/// Detalhe de uma despesa lançada (HE01 da avaliação heurística): tocar no
/// cartão da aba Despesas abre esta folha com descrição, valor, quem pagou,
/// data, nº de participantes e envelope, e as ações "Editar" e "Excluir"
/// (com confirmação) enquanto a panela estiver aberta. "Editar" (pedido da
/// banca) fecha a folha e abre a Nova despesa em modo edição; não aparece
/// em acerto Pix (o backend recusa: apague e registre de novo).
Future<void> showExpenseDetailSheet(
  BuildContext context, {
  required GroupDetailViewModel viewModel,
  required GroupExpense expense,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
    ),
    builder: (sheetContext) => _ExpenseDetailSheet(
      viewModel: viewModel,
      expense: expense,
      onDeleted: (message) => AppSnackBar.showOn(messenger, message, tone: SnackTone.success),
      onEdit: () => _openEdit(navigator, messenger, viewModel, expense),
    ),
  );
}

/// Abre "Editar despesa" por cima da panela; salvou, recarrega lista, saldos
/// e resumo (o mesmo refresh do excluir) e avisa.
Future<void> _openEdit(
  NavigatorState navigator,
  ScaffoldMessengerState messenger,
  GroupDetailViewModel viewModel,
  GroupExpense expense,
) async {
  final saved = await navigator.push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => AddExpenseScreen(
        groupId: viewModel.groupId,
        groupName: viewModel.group?.nome ?? '',
        expenseId: expense.id,
      ),
    ),
  );
  if (saved != true) return;
  await viewModel.onExpenseEdited();
  AppSnackBar.showOn(messenger, 'Despesa atualizada. Saldos recalculados.', tone: SnackTone.success);
}

class _ExpenseDetailSheet extends StatelessWidget {
  const _ExpenseDetailSheet({
    required this.viewModel,
    required this.expense,
    required this.onDeleted,
    required this.onEdit,
  });

  final GroupDetailViewModel viewModel;
  final GroupExpense expense;
  final ValueChanged<String> onDeleted;

  /// Chamado depois de fechar a folha.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isYou = expense.payerId == viewModel.currentUserId;
    final envelope = expense.itemPlanejadoId == null ? null : (viewModel.planItemName(expense.itemPlanejadoId) ?? 'reserva');
    final n = expense.participantesCount;
    final canEdit = viewModel.canEditExpense(expense);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 10, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(color: colors.lineStrong, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(13)),
                  child: Icon(iconForExpense(expense.descricao, categoria: expense.categoria), size: 20, color: colors.textBody),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        expense.descricao,
                        style: AppTypography.listRowName.copyWith(fontSize: 17, height: 1.3).on(colors.text),
                      ),
                      const SizedBox(height: 4),
                      MoneyText(expense.amount, size: 24, tone: MoneyTone.neutral),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _DetailLine(icon: LucideIcons.user, label: 'Pago por', value: isYou ? 'Você' : expense.pagadorNome),
            _DetailLine(icon: LucideIcons.calendar, label: 'Data', value: formatExpenseDateLong(expense.date)),
            _DetailLine(
              icon: LucideIcons.users,
              label: n <= 1 ? 'Divisão' : 'Dividida entre',
              value: n <= 1 ? 'Sem divisão' : '$n pessoas',
            ),
            if (expense.minhaParte != null && n > 1)
              _DetailLine(
                icon: LucideIcons.chartPie,
                label: 'Sua parte',
                value: MoneyText.format(expense.minhaParte!),
              ),
            if (envelope != null) _DetailLine(icon: LucideIcons.clipboardList, label: 'Reserva', value: envelope),
            const SizedBox(height: 20),
            if (viewModel.canDeleteExpenses) ...[
              ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) {
                  final deleting = viewModel.deletingExpenseId == expense.id;
                  final delete = AppButton(
                    label: canEdit ? 'Excluir' : 'Excluir despesa',
                    icon: LucideIcons.trash2,
                    variant: AppButtonVariant.danger,
                    height: 48,
                    loading: deleting,
                    onPressed: () => _confirmAndDelete(context),
                  );
                  if (!canEdit) return delete;
                  // Lado a lado: editar (secundário neutro) e excluir.
                  return Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Editar',
                          icon: LucideIcons.pencil,
                          variant: AppButtonVariant.outline,
                          height: 48,
                          onPressed: deleting ? null : () => _edit(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: delete),
                    ],
                  );
                },
              ),
              if (!canEdit) ...[
                const SizedBox(height: 10),
                Text(
                  'Acertos não podem ser editados. Apague e registre de novo.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
                ),
              ],
            ] else
              Text(
                'Panela encerrada: as despesas não podem mais ser editadas nem excluídas.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(fontSize: 12.5).on(colors.textMuted),
              ),
          ],
        ),
      ),
    );
  }

  void _edit(BuildContext context) {
    Navigator.of(context).pop();
    onEdit();
  }

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await confirmDeleteExpense(context, descricao: expense.descricao);
    if (!confirmed || !context.mounted) return;
    final error = await viewModel.deleteExpense(expense);
    if (!context.mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      onDeleted('Despesa "${expense.descricao}" excluída. Saldos recalculados.');
    } else {
      AppSnackBar.show(context, error, tone: SnackTone.error);
    }
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.divider))),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colors.textMuted),
          const SizedBox(width: 10),
          Text(label, style: AppTypography.body.copyWith(fontSize: 13.5).on(colors.textMuted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTypography.body.copyWith(fontSize: 13.5, fontWeight: FontWeight.w600).on(colors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Excluir 'Decoração'? Os saldos serão recalculados." — `true` só se a
/// pessoa confirmou. Mesmo esqueleto do `confirmDiscardDraft`.
Future<bool> confirmDeleteExpense(BuildContext context, {required String descricao}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.colors;
      return Dialog(
        backgroundColor: colors.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: colors.pagarBg, borderRadius: BorderRadius.circular(11)),
                    child: Icon(LucideIcons.trash2, size: 17, color: colors.pagar),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Excluir "$descricao"?',
                      style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Os saldos serão recalculados para todos da panela.',
                style: AppTypography.body.copyWith(fontSize: 13.5).on(colors.textBody),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancelar',
                      variant: AppButtonVariant.outline,
                      height: 48,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: 'Excluir',
                      variant: AppButtonVariant.dangerSolid,
                      height: 48,
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
