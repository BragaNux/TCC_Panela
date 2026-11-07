import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_snack_bar.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/ink_header_layout.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/screen_header.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../onboarding/guide/guide.dart';
import '../viewmodels/plan_viewmodel.dart';
import '../widgets/plan_category_card.dart';
import '../widgets/plan_event_card.dart';
import '../widgets/plan_header.dart';
import '../widgets/plan_items_card.dart';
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 32),
                children: staggered(gap: 12, [
                  if (readOnly) _ReadOnlyBanner(reason: viewModel.readOnlyReason!),
                  if (viewModel.hasStoredDraft && !readOnly)
                    _DraftBanner(onContinue: () => _openWizard(context, viewModel)),
                  if (empty && !readOnly && !viewModel.hasStoredDraft)
                    _StartCard(onStart: () => _openWizard(context, viewModel))
                  else if (!empty || readOnly) ...[
                    PlanEventCard(info: viewModel.info, onEdit: null),
                    PlanItemsCard(viewModel: viewModel, onAddItem: null, onEditItem: null),
                    PlanCategoryCard(categories: viewModel.progress.porCategoria),
                  ],
                ]),
              ),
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

/// Panela sem planejamento: explica as 3 etapas antes de começar, pra pessoa
/// saber o caminho (o autor viu gente pedir sugestão à IA sem data definida).
class _StartCard extends StatelessWidget {
  const _StartCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const steps = [
      ('O evento', 'Do que se trata, data, local e o teto de gastos.'),
      ('As reservas', 'Quanto separar pra cada tipo de gasto. A IA pode sugerir.'),
      ('Revisar e salvar', 'Nada é gravado antes disso.'),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Planeje antes de gastar', style: AppTypography.listRowName.copyWith(fontSize: 17).on(colors.text)),
          const SizedBox(height: 4),
          Text(
            'Em 3 etapas a panela ganha um orçamento, e cada despesa lançada depois mostra quanto ainda cabe.',
            style: AppTypography.body.copyWith(fontSize: 13, height: 1.4, color: colors.textBody),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                    child: Text('${i + 1}', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w700).on(colors.text)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].$1, style: AppTypography.listRowName.copyWith(fontSize: 14).on(colors.text)),
                        Text(steps[i].$2, style: AppTypography.body.copyWith(fontSize: 12.5, color: colors.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          AppButton(label: 'Começar planejamento', icon: LucideIcons.arrowRight, onPressed: onStart),
        ],
      ),
    );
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

/// Planejamento começado e não salvo neste aparelho (teste de usabilidade,
/// 02/11: um participante saiu achando que tinha salvo). Diz o que falta e
/// leva de volta pro passo a passo, na etapa em que a pessoa parou.
class _DraftBanner extends StatelessWidget {
  const _DraftBanner({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(11)),
                child: Icon(LucideIcons.fileClock, size: 17, color: colors.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planejamento não salvo',
                      style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.text),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Você começou e ainda não salvou, então ele não vale pra panela. '
                      'Continue e toque em "Salvar planejamento" na última etapa.',
                      style: AppTypography.body.copyWith(fontSize: 12.5, height: 1.4, color: colors.textBody),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Continuar de onde parei',
            icon: LucideIcons.arrowRight,
            variant: AppButtonVariant.dark,
            height: 46,
            onPressed: onContinue,
          ),
        ],
      ),
    );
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
