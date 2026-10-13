import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/disabled_reason.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../groups/presentation/widgets/discard_draft_dialog.dart';
import '../viewmodels/add_expense_viewmodel.dart';
import '../widgets/expense_description_card.dart';
import '../widgets/expense_envelope_card.dart';
import '../widgets/expense_header.dart';
import '../widgets/expense_split_card.dart';

/// "Nova despesa" (1c) — aberta a partir do botão de mesmo nome em
/// `GroupDetailScreen`. Fecha (`Navigator.pop(true)`) quando salva com
/// sucesso, pra `GroupDetailScreen` recarregar despesas/resumo ao voltar.
class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key, required this.groupId, required this.groupName});

  final String groupId;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthViewModel>().user!;

    return ChangeNotifierProvider(
      create: (_) => AddExpenseViewModel(
        groupId: groupId,
        currentUserId: user.id,
        currentUserName: user.nome,
      ),
      child: _AddExpenseBody(groupName: groupName),
    );
  }
}

class _AddExpenseBody extends StatefulWidget {
  const _AddExpenseBody({required this.groupName});

  final String groupName;

  @override
  State<_AddExpenseBody> createState() => _AddExpenseBodyState();
}

class _AddExpenseBodyState extends State<_AddExpenseBody> {
  final _totalController = TextEditingController();
  final _descricaoController = TextEditingController();

  @override
  void dispose() {
    _totalController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _submit(AddExpenseViewModel viewModel) async {
    final ok = await viewModel.submit();
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final viewModel = context.watch<AddExpenseViewModel>();

    // M6 do piloto: BACK/"x" com valor ou descrição preenchidos pergunta
    // antes de descartar. O `pop(true)` de sucesso em `_submit` é um `pop`
    // direto (não `maybePop`), então não passa por aqui.
    return PopScope(
      canPop: !viewModel.hasUnsavedInput,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirmDiscardDraft(context, title: 'Descartar a despesa?');
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ExpenseHeader(
                groupName: widget.groupName,
                payerName: viewModel.currentUserName,
                totalController: _totalController,
                onTotalChanged: (text) => viewModel.setTotalValue(parseMoneyInput(text)),
                onClose: () => Navigator.of(context).maybePop(),
              ),
              Expanded(child: _buildBody(context, viewModel)),
            ],
          ),
        ),
        bottomNavigationBar: _Footer(
          enabled: viewModel.canSubmit,
          disabledReason: viewModel.status == LoadStatus.loaded ? viewModel.disabledReason : null,
          loading: viewModel.submitting,
          onPressed: () => _submit(viewModel),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AddExpenseViewModel viewModel) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      return Center(child: CircularProgressIndicator(color: colors.receber));
    }

    if (viewModel.status == LoadStatus.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.receipt, size: 28, color: colors.textMuted),
              const SizedBox(height: 10),
              Text(
                viewModel.errorMessage ?? 'Não foi possível carregar os membros da panela.',
                textAlign: TextAlign.center,
                style: AppTypography.body.on(colors.textMuted),
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Tentar de novo',
                variant: AppButtonVariant.outline,
                expand: false,
                height: 44,
                onPressed: viewModel.load,
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 24),
      children: [
        ExpenseDescriptionCard(
          controller: _descricaoController,
          activeCategory: viewModel.activeCategory,
          onChanged: viewModel.setDescricao,
          onCategoryTap: (category) {
            viewModel.chooseCategory(category.key);
            // Só preenche a descrição se ela estiver vazia — não apaga o que
            // a pessoa já escreveu.
            if (_descricaoController.text.trim().isEmpty) {
              final fillText = category.label;
              _descricaoController.text = fillText;
              _descricaoController.selection = TextSelection.collapsed(offset: fillText.length);
              viewModel.setDescricao(fillText);
            }
          },
        ),
        if (viewModel.hasPlanItems) ...[
          const SizedBox(height: 14),
          ExpenseEnvelopeCard(
            items: viewModel.planItems,
            selectedId: viewModel.selectedItemId,
            onSelect: (itemId) {
              viewModel.selectItem(itemId);
              // Envelope escolhido com a descrição ainda vazia: preenche com
              // a descrição do envelope (o chip de categoria da 1c é inferido
              // da descrição, então ele acompanha sozinho). Decisão local —
              // o usuário pode sobrescrever à vontade.
              final item = viewModel.selectedItem;
              if (item != null && _descricaoController.text.trim().isEmpty) {
                _descricaoController.text = item.descricao;
                _descricaoController.selection = TextSelection.collapsed(offset: item.descricao.length);
                viewModel.setDescricao(item.descricao);
              }
            },
          ),
        ],
        const SizedBox(height: 14),
        ExpenseSplitCard(viewModel: viewModel),
        if (viewModel.submitError != null) ...[
          const SizedBox(height: 14),
          Text(viewModel.submitError!, style: AppTypography.listRowSub.on(colors.pagar)),
        ],
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.enabled, this.disabledReason, required this.loading, required this.onPressed});

  final bool enabled;
  final String? disabledReason;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DisabledReason(reason: disabledReason),
              AppButton(
                label: 'Salvar despesa',
                height: 52,
                loading: loading,
                onPressed: enabled ? onPressed : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
