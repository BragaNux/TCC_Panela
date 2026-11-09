import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/plan_models.dart';
import '../viewmodels/plan_viewmodel.dart';
import 'plan_category_card.dart';
import 'plan_event_card.dart';
import 'plan_items_card.dart';
import 'plan_progress_bar.dart';

/// "Quanto já saiu do orçamento": realizado de planejado, com a barra. Usado
/// no cartão Orçamento do Resumo e na aba Plano.
class PlanBudgetNumbers extends StatelessWidget {
  const PlanBudgetNumbers({super.key, required this.plan});

  final PlanSnapshot plan;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final over = plan.estourou;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Orçamento',
              style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
            ),
            const Spacer(),
            if (over) const StatusBadge(label: 'Estourou', tone: StatusBadgeTone.pagar),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            // Gasto não é "a receber": neutro, e `pagar` só quando estourou
            // (mesma correção M4 do "REALIZADO" da PlanScreen).
            AnimatedMoneyText(plan.realizadoTotal, size: 20, tone: over ? MoneyTone.pagar : MoneyTone.neutral),
            Text(' de ', style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted)),
            MoneyText(plan.planejadoTotal, size: 14, tone: MoneyTone.neutral),
          ],
        ),
        const SizedBox(height: 10),
        PlanProgressBar(fraction: plan.fraction, over: over, height: 6),
      ],
    );
  }
}

/// O planejamento de uma panela, só de leitura: mexer nele é sempre pelo passo
/// a passo ([onOpenWizard]), que guia evento, reservas e revisão. Serve a
/// `PlanScreen`, que tem o herói e a barra de editar, e a aba Plano da panela,
/// que precisa dos dois aqui dentro ([inTab]) porque a barra de baixo já é a
/// "Nova despesa".
class PlanOverview extends StatelessWidget {
  const PlanOverview({super.key, required this.viewModel, required this.onOpenWizard, this.inTab = false});

  final PlanViewModel viewModel;
  final VoidCallback onOpenWizard;
  final bool inTab;

  @override
  Widget build(BuildContext context) {
    final readOnly = viewModel.readOnly;
    final empty = !viewModel.hasContent;

    return ListView(
      padding: inTab
          ? const EdgeInsets.all(AppSpacing.lg)
          : const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 32),
      children: staggered(gap: 12, [
        if (readOnly) _ReadOnlyBanner(reason: viewModel.readOnlyReason!),
        if (viewModel.hasStoredDraft && !readOnly) _DraftBanner(onContinue: onOpenWizard),
        if (empty && !readOnly && !viewModel.hasStoredDraft)
          _StartCard(onStart: onOpenWizard)
        else if (!empty || readOnly) ...[
          if (inTab) AppCard(child: PlanBudgetNumbers(plan: viewModel.plan)),
          PlanEventCard(info: viewModel.info, onEdit: null),
          PlanItemsCard(viewModel: viewModel, onAddItem: null, onEditItem: null),
          PlanCategoryCard(categories: viewModel.progress.porCategoria),
          if (inTab && !readOnly && !viewModel.hasStoredDraft)
            AppButton(
              label: 'Editar planejamento',
              icon: LucideIcons.pencil,
              variant: AppButtonVariant.outline,
              height: 46,
              onPressed: onOpenWizard,
            ),
        ],
      ]),
    );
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
