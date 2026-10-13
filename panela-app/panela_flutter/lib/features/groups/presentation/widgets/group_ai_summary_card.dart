import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/theme/app_motion.dart';
import '../viewmodels/group_detail_viewmodel.dart';

/// Bloco "Entender as contas com IA" da aba Resumo (RF07 — A1 do piloto: o
/// resumo por IA existia no backend, `GET /api/ai/group/{id}/summary`, mas
/// não tinha nenhuma entrada na interface; a tarefa "peça um resumo" falhou).
///
/// Mesmo padrão visual do bloco de IA do handoff (borda tracejada, ícone
/// `sparkles` em `iaBg`/`ia`, título 13/600, descrição 12 `textMuted`). O
/// nome evita "Resumo" sozinho porque a aba já se chama assim. Só chama a
/// IA quando a pessoa toca o botão; o texto fica dentro do próprio cartão.
class GroupAiSummaryCard extends StatelessWidget {
  const GroupAiSummaryCard({super.key, required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final summary = viewModel.aiSummary;
    final loading = viewModel.aiSummaryLoading;
    final error = viewModel.aiSummaryError;

    return DashedBorder(
      color: colors.lineStrong,
      // O cartão cresce suave quando o resumo (ou o erro) chega, e o texto
      // entra com fade, em vez de empurrar o resto da aba de uma vez.
      child: AnimatedSize(
        duration: AppMotion.durationOf(context, AppMotion.medium),
        curve: AppMotion.standard,
        alignment: Alignment.topCenter,
        child: Padding(
        padding: const EdgeInsets.all(15),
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
                  decoration: BoxDecoration(color: colors.iaBg, borderRadius: BorderRadius.circular(11)),
                  child: Icon(LucideIcons.sparkles, size: 17, color: colors.ia),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Entender as contas com IA',
                        style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Um resumo em poucas palavras de quem pagou, quem deve e para quem.',
                        style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (summary != null) ...[
              const SizedBox(height: 12),
              GrowIn(
                key: ValueKey(summary),
                value: 1,
                builder: (context, t) => Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    child: Text(
                      summary,
                      style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.45).on(colors.text),
                    ),
                  ),
                ),
              ),
            ],
            if (error != null) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(LucideIcons.circleAlert, size: 14, color: colors.pagar),
                  ),
                  const SizedBox(width: 6),
                  Expanded(child: Text(error, style: AppTypography.listRowSub.on(colors.pagar))),
                ],
              ),
            ],
            const SizedBox(height: 12),
            AppButton(
              label: loading
                  ? 'Gerando resumo…'
                  : summary == null
                      ? 'Gerar resumo'
                      : 'Gerar de novo',
              icon: summary == null ? LucideIcons.sparkles : LucideIcons.refreshCw,
              variant: AppButtonVariant.outline,
              height: 44,
              loading: loading,
              onPressed: loading ? null : viewModel.generateAiSummary,
            ),
          ],
        ),
      ),
      ),
    );
  }
}
