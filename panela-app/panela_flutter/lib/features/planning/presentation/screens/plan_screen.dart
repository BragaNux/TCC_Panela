import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../data/plan_models.dart';
import '../viewmodels/plan_viewmodel.dart';
import '../widgets/plan_ai_block.dart';
import '../widgets/plan_category_card.dart';
import '../widgets/plan_dialogs.dart';
import '../widgets/plan_event_card.dart';
import '../widgets/plan_header.dart';
import '../widgets/plan_items_card.dart';

/// "Planejamento" (RF03) — rota normal aberta a partir do Resumo da panela
/// (1b). Não tem frame no handoff: header `ink` com herói PLANEJADO/REALIZADO
/// + 4 blocos (Evento, Envelopes, IA, Por categoria) montados só com os
/// tokens/componentes de `core/` e os padrões das telas já feitas.
///
/// Fecha com `pop(true)` se alguma escrita teve sucesso, pra
/// `GroupDetailScreen` recarregar (mesmo gancho da "Nova despesa").
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.groupId, this.autoSuggest = false});

  final String groupId;

  /// Abre já pedindo sugestões pra IA. Ninguém usa desde o piloto (A2): a
  /// sugestão só roda quando a pessoa toca "Sugerir itens com IA".
  final bool autoSuggest;

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthViewModel>().user!.id;

    return ChangeNotifierProvider(
      create: (_) => PlanViewModel(groupId: groupId, currentUserId: currentUserId, autoSuggest: autoSuggest),
      child: const _PlanBody(),
    );
  }
}

class _PlanBody extends StatelessWidget {
  const _PlanBody();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlanViewModel>();
    final colors = context.colors;

    void close() => Navigator.of(context).pop(viewModel.changed);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) close();
      },
      child: Scaffold(
        backgroundColor: colors.paper,
        body: _buildBody(context, viewModel, close),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PlanViewModel viewModel, VoidCallback onBack) {
    final colors = context.colors;

    if (viewModel.status == LoadStatus.loading) {
      // Título e voltar reais desde o primeiro frame; só o conteúdo é esqueleto.
      return InkHeaderLayout(
        header: ScreenHeader(title: 'Planejamento', onBack: onBack),
        body: const SkeletonList(count: 3, card: SkeletonCard(lines: 3, footer: true)),
      );
    }

    if (viewModel.status == LoadStatus.error || viewModel.group == null) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.clipboardList, size: 28, color: colors.textMuted),
                const SizedBox(height: 10),
                Text(
                  viewModel.errorMessage ?? 'Não foi possível carregar o planejamento.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.on(colors.textMuted),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppButton(
                      label: 'Voltar',
                      variant: AppButtonVariant.outline,
                      expand: false,
                      height: 44,
                      onPressed: onBack,
                    ),
                    const SizedBox(width: 10),
                    AppButton(
                      label: 'Tentar de novo',
                      variant: AppButtonVariant.outline,
                      expand: false,
                      height: 44,
                      onPressed: viewModel.load,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    final readOnly = viewModel.readOnly;

    return InkHeaderLayout(
      header: PlanHeader(viewModel: viewModel, onBack: onBack),
      body: EntranceGroup(
        child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 32),
        children: staggered(gap: 12, [
          if (readOnly) _ReadOnlyBanner(reason: viewModel.readOnlyReason!),
          PlanEventCard(
            info: viewModel.info,
            onEdit: readOnly ? null : () => _editEvent(context, viewModel),
          ),
          PlanItemsCard(
            viewModel: viewModel,
            onAddItem: readOnly ? null : () => _editItem(context, viewModel, null),
            onEditItem: readOnly ? null : (item) => _editItem(context, viewModel, item),
          ),
          PlanAiBlock(
            viewModel: viewModel,
            onSuggest: readOnly
                ? null
                : () => showPlanSuggestionsSheet(
                      context,
                      viewModel,
                      onAccept: () => _acceptSuggestions(context, viewModel),
                    ),
            onAccept: readOnly ? null : () => _acceptSuggestions(context, viewModel),
            onEditDescription: readOnly ? null : () => _editDescription(context, viewModel),
          ),
          PlanCategoryCard(categories: viewModel.progress.porCategoria),
        ]),
      ),
      ),
    );
  }

  Future<void> _editEvent(BuildContext context, PlanViewModel viewModel) async {
    final saved = await showEditPlanDialog(context, viewModel);
    if (saved == true && context.mounted) {
      _toast(context, 'Evento atualizado.');
    }
  }

  Future<void> _editItem(BuildContext context, PlanViewModel viewModel, PlanItem? item) async {
    final saved = await showPlanItemDialog(context, viewModel, item: item);
    if (saved == true && context.mounted) {
      _toast(context, item == null ? 'Reserva criada.' : 'Reserva atualizada.');
    }
  }

  Future<void> _editDescription(BuildContext context, PlanViewModel viewModel) async {
    final saved = await showEditGroupDescriptionDialog(context, viewModel);
    if (saved == true && context.mounted) {
      _toast(context, 'Descrição salva. A IA vai usá-la na próxima sugestão.');
    }
  }

  Future<void> _acceptSuggestions(BuildContext context, PlanViewModel viewModel) async {
    final count = viewModel.selectedSuggestionCount;
    final error = await viewModel.acceptSuggestions();
    if (!context.mounted) return;
    _toast(
      context,
      error ?? (count == 1 ? '1 reserva adicionada.' : '$count reservas adicionadas.'),
      tone: error == null ? SnackTone.success : SnackTone.error,
    );
  }

  void _toast(BuildContext context, String message, {SnackTone tone = SnackTone.success}) {
    AppSnackBar.show(context, message, tone: tone);
  }
}

/// Aviso de panela finalizada: os botões ficam desabilitados e este bloco
/// explica o motivo (o backend rejeita qualquer escrita com 400).
class _ReadOnlyBanner extends StatelessWidget {
  const _ReadOnlyBanner({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.lock, size: 16, color: colors.textMuted),
          const SizedBox(width: 10),
          Expanded(child: Text(reason, style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textBody))),
        ],
      ),
    );
  }
}
