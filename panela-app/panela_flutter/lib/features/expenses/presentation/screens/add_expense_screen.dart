import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/bottom_bar_safe_area.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/date_parts_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/disabled_reason.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../groups/presentation/widgets/discard_draft_dialog.dart';
import '../../../planning/presentation/widgets/plan_dialogs.dart' show showNewReservaDialog;
import '../../data/receipt_repository.dart';
import '../viewmodels/add_expense_viewmodel.dart';
import '../widgets/expense_saved_celebration.dart';
import '../widgets/receipt_card.dart';
import '../widgets/receipt_sheets.dart';
import '../widgets/expense_description_card.dart';
import '../widgets/expense_envelope_card.dart';
import '../widgets/expense_header.dart';
import '../widgets/expense_split_card.dart';
import '../../../legal/ai_consent.dart';
import '../../../onboarding/guide/guide.dart';

/// "Nova despesa" (1c) — aberta a partir do botão de mesmo nome em
/// `GroupDetailScreen`. Fecha (`Navigator.pop(true)`) quando salva com
/// sucesso, pra `GroupDetailScreen` recarregar despesas/resumo ao voltar.
///
/// Com [expenseId] vira "Editar despesa" (aberta pelo "Editar" do detalhe
/// da despesa): mesma tela, campos preenchidos pelo `GET`, "Salvar
/// alterações" faz o `PUT` e fecha com `pop(true)` sem a animação de
/// despesa nova (quem abriu mostra o aviso de sucesso).
class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    this.expenseId,
    this.createViewModel,
  });

  final String groupId;
  final String groupName;

  /// Despesa a editar; `null` = Nova despesa.
  final String? expenseId;

  /// Só para testes: monta o viewmodel com repositórios falsos.
  @visibleForTesting
  final AddExpenseViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final factory = createViewModel;
        if (factory != null) return factory();
        final user = context.read<AuthViewModel>().user!;
        return AddExpenseViewModel(
          groupId: groupId,
          currentUserId: user.id,
          currentUserName: user.nome,
          expenseId: expenseId,
        );
      },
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

  late final AddExpenseViewModel _viewModel;

  /// Na edição, os campos de texto recebem a despesa uma vez, quando o `GET`
  /// chega (os controllers são da tela, não do viewmodel).
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<AddExpenseViewModel>();
    _viewModel.addListener(_prefillOnLoad);
    _prefillOnLoad();
  }

  void _prefillOnLoad() {
    if (_prefilled || !_viewModel.isEditing || _viewModel.status != LoadStatus.loaded) return;
    _prefilled = true;
    _syncFieldsFrom(_viewModel);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_prefillOnLoad);
    _totalController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  final _picker = ImagePicker();

  /// "Ler cupom": escolhe a origem, tira/escolhe a foto já comprimida
  /// (`maxWidth 1600`, `imageQuality 80`), manda pra IA e, com a leitura em
  /// mãos, preenche os campos (perguntando antes se a pessoa já tinha
  /// digitado algo). Nada é salvo aqui.
  Future<void> _scanReceipt(AddExpenseViewModel viewModel) async {
    FocusScope.of(context).unfocus();
    // A foto vai para a IA: consentimento próprio antes (LGPD, art. 33).
    if (!await AiConsent.ensure(context) || !mounted) return;
    final source = await showReceiptSourceSheet(context);
    if (source == null || !mounted) return;

    XFile? file;
    try {
      file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 80);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        source == ImageSource.camera
            ? 'Não foi possível abrir a câmera. Tente escolher da galeria.'
            : 'Não foi possível abrir a galeria.',
        tone: SnackTone.error,
      );
      return;
    }
    if (file == null || !mounted) return;

    var bytes = await file.readAsBytes();
    bytes = await shrinkReceiptImage(bytes, maxBytes: ReceiptRepository.maxBytes);
    if (!mounted) return;

    final reading = await viewModel.scanReceipt(bytes, filename: file.name.isEmpty ? 'cupom.jpg' : file.name);
    if (reading == null || !mounted) return;

    var overwrite = true;
    if (viewModel.receiptNeedsOverwriteConfirmation) {
      overwrite = await confirmReceiptOverwrite(context, reading);
      if (!mounted) return;
    }
    viewModel.applyReceipt(overwrite: overwrite);
    _syncFieldsFrom(viewModel);
  }

  /// Leva para os campos de texto o que o viewmodel tem depois de aplicar o
  /// cupom (os controllers são da tela, não do viewmodel).
  void _syncFieldsFrom(AddExpenseViewModel viewModel) {
    final total = viewModel.totalValue > 0.009 ? formatMoneyInput(viewModel.totalValue) : '';
    if (parseMoneyInput(_totalController.text) != viewModel.totalValue || _totalController.text.isEmpty) {
      _totalController.value = TextEditingValue(
        text: total,
        selection: TextSelection.collapsed(offset: total.length),
      );
    }
    if (_descricaoController.text != viewModel.descricao) {
      final d = viewModel.descricao;
      _descricaoController.value = TextEditingValue(
        text: d,
        selection: TextSelection.collapsed(offset: d.length),
      );
    }
  }

  /// "Nova reserva" sem sair da despesa: abre o diálogo do planejamento já
  /// com a descrição, a categoria e o valor digitados; a reserva criada fica
  /// marcada nesta despesa.
  Future<void> _createReserva(AddExpenseViewModel viewModel) async {
    FocusScope.of(context).unfocus();
    final created = await showNewReservaDialog(
      context,
      members: viewModel.members,
      currentUserId: viewModel.currentUserId,
      onSave: viewModel.createPlanItem,
      initialDescricao: viewModel.descricao.trim().isEmpty ? null : viewModel.descricao.trim(),
      initialCategoria: viewModel.activeCategory,
      initialValor: viewModel.totalValue > 0.009 ? viewModel.totalValue : null,
    );
    if (created != true || !mounted) return;
    final item = viewModel.selectedItem;
    if (item != null && _descricaoController.text.trim().isEmpty) {
      _descricaoController.text = item.descricao;
      _descricaoController.selection = TextSelection.collapsed(offset: item.descricao.length);
      viewModel.setDescricao(item.descricao);
    }
    AppSnackBar.show(context, 'Reserva criada e marcada nesta despesa.', tone: SnackTone.success);
  }

  Future<void> _submit(AddExpenseViewModel viewModel) async {
    final ok = await viewModel.submit();
    if (!ok || !mounted) return;
    if (viewModel.isEditing) {
      Navigator.of(context).pop(true);
      return;
    }
    await showExpenseSavedCelebration(
      context,
      amount: viewModel.totalValue,
      detail: viewModel.splitWithGroup
          ? 'Os saldos da panela já foram atualizados.'
          : 'Só sua, sem dividir com a panela.',
    );
    if (mounted) Navigator.of(context).pop(true);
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
        final discard = await (viewModel.isEditing
            ? confirmDiscardDraft(
                context,
                title: 'Sair sem salvar?',
                message: 'As alterações nesta despesa vão ser perdidas.',
              )
            : confirmDiscardDraft(context, title: 'Descartar a despesa?'));
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        resizeToAvoidBottomInset: true,
        body: InkHeaderLayout(
          header: ExpenseHeader(
            groupName: widget.groupName,
            title: viewModel.isEditing ? 'Editar despesa' : 'Nova despesa',
            payerName: viewModel.payerName,
            payerId: viewModel.payerId,
            payerIsYou: viewModel.payerIsYou,
            autofocusTotal: !viewModel.isEditing,
            showScanReceipt: !viewModel.isEditing,
            totalController: _totalController,
            onTotalChanged: (text) => viewModel.setTotalValue(parseMoneyInput(text)),
            onClose: () => Navigator.of(context).maybePop(),
            onScanReceipt: viewModel.status == LoadStatus.loaded && !viewModel.readingReceipt
                ? () => _scanReceipt(viewModel)
                : null,
          ),
          body: _buildBody(context, viewModel),
        ),
        bottomNavigationBar: viewModel.editBlocked
            ? null
            : _Footer(
                label: viewModel.isEditing ? 'Salvar alterações' : 'Salvar despesa',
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
      return const SkeletonList(count: 2, card: SkeletonCard(leading: false, lines: 3, footer: true));
    }

    if (viewModel.status == LoadStatus.error) {
      // Acerto aberto pela edição: não há o que tentar de novo.
      if (viewModel.editBlocked) {
        return Center(
          child: EmptyState(
            icon: LucideIcons.lock,
            message: viewModel.errorMessage ?? AddExpenseViewModel.acertoBlockedMessage,
            actionLabel: 'Voltar',
            actionIcon: LucideIcons.arrowLeft,
            onAction: () => Navigator.of(context).maybePop(),
          ),
        );
      }
      return Center(
        child: EmptyState(
          icon: LucideIcons.receipt,
          error: true,
          message: viewModel.errorMessage ?? 'Não foi possível carregar os membros da panela.',
          actionLabel: 'Tentar de novo',
          actionIcon: LucideIcons.rotateCw,
          onAction: viewModel.load,
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 24),
      children: [
        ReceiptCard(
          status: viewModel.receiptStatus,
          photo: viewModel.receiptPhoto,
          reading: viewModel.receipt,
          error: viewModel.receiptError,
          dateUsed: viewModel.receiptDateUsable,
          onCancel: viewModel.cancelReceipt,
          onDismiss: viewModel.clearReceipt,
          onRetry: () => _scanReceipt(viewModel),
          onPhotoTap: () {
            final photo = viewModel.receiptPhoto;
            if (photo != null) showReceiptPhoto(context, photo);
          },
        ),
        GuideTarget(
          id: 'expense.description',
          child: ExpenseDescriptionCard(
            controller: _descricaoController,
            activeCategory: viewModel.activeCategory,
            categoryFromAi: viewModel.categoryFromAi,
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
        ),
        if (viewModel.isEditing) ...[
          const SizedBox(height: 14),
          AppCard(
            child: DatePartsField(
              label: 'Data da despesa',
              value: viewModel.dateParts,
              onChanged: viewModel.setDateParts,
              // Data incompleta já aparece no motivo acima do botão; aqui
              // só o erro de uma data completa (no futuro).
              errorText: viewModel.dateParts.date == null ? null : viewModel.dateError,
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
            ),
          ),
        ],
        // Sempre visível: sem reservas, vira o convite de criar a primeira.
        ...[
          const SizedBox(height: 14),
          ExpenseEnvelopeCard(
            onCreate: () => _createReserva(viewModel),
            items: viewModel.planItems,
            selectedId: viewModel.selectedItemId,
            autoPick: viewModel.itemAutoPick,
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
        if (viewModel.splitReviewMessage != null) ...[
          _SplitReviewNotice(message: viewModel.splitReviewMessage!),
          const SizedBox(height: 10),
        ],
        GuideTarget(
          id: 'expense.split',
          child: ExpenseSplitCard(viewModel: viewModel),
        ),
        if (viewModel.submitError != null) ...[
          const SizedBox(height: 14),
          Text(viewModel.submitError!, style: AppTypography.listRowSub.on(colors.pagar)),
        ],
      ],
    );
  }
}

/// Edição de uma despesa em que alguém da divisão saiu da panela: avisa que
/// a cota dessa pessoa ficou de fora e a divisão precisa ser revista. Neutro
/// (não é erro nem dinheiro a receber).
class _SplitReviewNotice extends StatelessWidget {
  const _SplitReviewNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(AppRadius.chip + 2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.info, size: 16, color: colors.textBody),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: AppTypography.listRowSub.on(colors.textBody))),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.label,
    required this.enabled,
    this.disabledReason,
    required this.loading,
    required this.onPressed,
  });

  /// "Salvar despesa" ou, na edição, "Salvar alterações".
  final String label;
  final bool enabled;
  final String? disabledReason;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: BottomBarSafeArea(
        minimum: 16,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 14, AppSpacing.lg, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DisabledReason(reason: disabledReason),
              GuideTarget(
                id: 'expense.save',
                child: AppButton(label: label, height: 52, loading: loading, onPressed: enabled ? onPressed : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
