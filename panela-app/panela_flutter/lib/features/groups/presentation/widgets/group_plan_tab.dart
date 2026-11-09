import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../planning/data/plan_models.dart';
import '../../../planning/presentation/screens/plan_wizard_screen.dart';
import '../../../planning/presentation/viewmodels/plan_viewmodel.dart';
import '../../../planning/presentation/widgets/plan_overview.dart';
import '../viewmodels/group_detail_viewmodel.dart';

/// Aba "Plano" da panela (autor, 09/11: até aqui o planejamento só abria
/// tocando no cartão Orçamento). As abas ficam todas montadas, então os dados
/// só são buscados na primeira vez em que esta aparece ([active]). Depois, ela
/// recarrega ao voltar a aparecer e quando a panela muda, porque cada despesa
/// lançada mexe no quanto já saiu de cada reserva.
class GroupPlanTab extends StatefulWidget {
  const GroupPlanTab({super.key, required this.viewModel, required this.active, this.createPlanViewModel});

  final GroupDetailViewModel viewModel;
  final bool active;

  /// Só os testes trocam.
  final PlanViewModel Function()? createPlanViewModel;

  @override
  State<GroupPlanTab> createState() => _GroupPlanTabState();
}

class _GroupPlanTabState extends State<GroupPlanTab> {
  PlanViewModel? _plan;
  PlanSnapshot? _seenGroupPlan;

  @override
  void initState() {
    super.initState();
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(covariant GroupPlanTab old) {
    super.didUpdateWidget(old);
    if (!widget.active) return;
    if (_plan == null) {
      _start();
    } else if (!old.active || !identical(widget.viewModel.plan, _seenGroupPlan)) {
      _reload();
    }
  }

  @override
  void dispose() {
    _plan?.dispose();
    super.dispose();
  }

  void _start() {
    _seenGroupPlan = widget.viewModel.plan;
    _plan = widget.createPlanViewModel?.call() ??
        PlanViewModel(groupId: widget.viewModel.groupId, currentUserId: widget.viewModel.currentUserId);
  }

  void _reload() {
    _seenGroupPlan = widget.viewModel.plan;
    // Com o passo a passo aberto, o rascunho não pode mudar por baixo da pessoa.
    final plan = _plan!;
    if (!plan.editing) plan.load(silent: true);
  }

  Future<void> _openWizard(PlanViewModel plan) async {
    final saved = await PlanWizardScreen.open(context, plan);
    if (!mounted) return;
    if (saved) {
      AppSnackBar.show(context, 'Planejamento salvo.', tone: SnackTone.success);
      await widget.viewModel.refresh();
    } else {
      await widget.viewModel.refreshPlanDraft();
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    if (plan == null) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: plan,
      builder: (context, _) {
        return switch (plan.status) {
          LoadStatus.loaded => PlanOverview(viewModel: plan, inTab: true, onOpenWizard: () => _openWizard(plan)),
          LoadStatus.error => _PlanTabError(message: plan.errorMessage, onRetry: plan.load),
          _ => const SkeletonList(count: 3, card: SkeletonCard(lines: 3, footer: true)),
        };
      },
    );
  }
}

class _PlanTabError extends StatelessWidget {
  const _PlanTabError({required this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.clipboardList, size: 28, color: colors.textMuted),
            const SizedBox(height: 10),
            Text(
              message ?? 'Não foi possível carregar o planejamento.',
              textAlign: TextAlign.center,
              style: AppTypography.body.on(colors.textMuted),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Tentar de novo',
              variant: AppButtonVariant.outline,
              expand: false,
              height: 44,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
