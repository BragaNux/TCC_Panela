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
import '../../../onboarding/guide/guide.dart';
import '../viewmodels/plan_viewmodel.dart';
import '../widgets/plan_header.dart';
import '../widgets/plan_overview.dart';
import 'plan_wizard_screen.dart';

/// "Planejamento" (RF03) — rota normal aberta a partir do Resumo da panela
/// (1b). Não tem frame no handoff: header `ink` com herói PLANEJADO/REALIZADO
/// + 4 blocos (Evento, Envelopes, IA, Por categoria) montados só com os
/// tokens/componentes de `core/` e os padrões das telas já feitas.
///
/// Fecha com `pop(true)` se alguma escrita teve sucesso, pra
/// `GroupDetailScreen` recarregar (mesmo gancho da "Nova despesa").
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.groupId, this.autoSuggest = false, this.startWizard = false});

  final String groupId;

  /// Abre o passo a passo assim que carregar, se ainda não há planejamento
  /// (é o "Abrir e planejar agora" da Nova panela).
  final bool startWizard;

  /// Abre já pedindo sugestões pra IA. Ninguém usa desde o piloto (A2): a
  /// sugestão só roda quando a pessoa toca "Sugerir itens com IA".
  final bool autoSuggest;

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthViewModel>().user!.id;

    return ChangeNotifierProvider(
      create: (_) => PlanViewModel(groupId: groupId, currentUserId: currentUserId, autoSuggest: autoSuggest),
      child: _PlanBody(startWizard: startWizard),
    );
  }
}

class _PlanBody extends StatefulWidget {
  const _PlanBody({required this.startWizard});

  final bool startWizard;

  @override
  State<_PlanBody> createState() => _PlanBodyState();
}

class _PlanBodyState extends State<_PlanBody> {
  bool _wizardStarted = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlanViewModel>();
    final colors = context.colors;

    if (widget.startWizard &&
        !_wizardStarted &&
        viewModel.status == LoadStatus.loaded &&
        !viewModel.readOnly &&
        !viewModel.hasContent) {
      _wizardStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openWizard(context, viewModel).then((saved) {
          // Entrou direto no passo a passo e desistiu: volta pra panela em
          // vez de parar no resumo vazio.
          if (!saved && mounted && !viewModel.hasContent) Navigator.of(this.context).pop(viewModel.changed);
        });
      });
    }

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
    final empty = !viewModel.hasContent;

    // Resumo só de leitura: mexer no planejamento é sempre pelo passo a passo
    // (`PlanWizardScreen`), que guia evento → reservas → revisar.
    return Column(
      children: [
        Expanded(
          child: InkHeaderLayout(
            // Alvo do guia só com planejamento salvo: vazia, esta tela passa
            // um instante à vista antes de abrir o passo a passo, e o guia
            // pularia direto para "Planejamento salvo".
            header: empty
                ? PlanHeader(viewModel: viewModel, onBack: onBack)
                : GuideTarget(id: 'plan.summary', child: PlanHeader(viewModel: viewModel, onBack: onBack)),
            body: EntranceGroup(
              child: PlanOverview(viewModel: viewModel, onOpenWizard: () => _openWizard(context, viewModel)),
            ),
          ),
        ),
        if (!readOnly && !empty)
          _EditBar(
            label: viewModel.hasStoredDraft ? 'Continuar planejamento' : 'Editar planejamento',
            onEdit: () => _openWizard(context, viewModel),
          ),
      ],
    );
  }

  Future<bool> _openWizard(BuildContext context, PlanViewModel viewModel) async {
    final saved = await PlanWizardScreen.open(context, viewModel);
    if (saved && context.mounted) {
      AppSnackBar.show(context, 'Planejamento salvo.', tone: SnackTone.success);
    }
    return saved;
  }
}

class _EditBar extends StatelessWidget {
  const _EditBar({required this.label, required this.onEdit});

  final String label;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.line))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 12, AppSpacing.lg, 12),
          child: AppButton(
            label: label,
            icon: LucideIcons.pencil,
            variant: AppButtonVariant.dark,
            height: 52,
            onPressed: onEdit,
          ),
        ),
      ),
    );
  }
}
