import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ai_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../viewmodels/group_detail_viewmodel.dart';
import '../../../legal/ai_consent.dart';

/// Bloco "Entender as contas com IA" da aba Resumo (RF07 — A1 do piloto: o
/// resumo por IA existia no backend, `GET /api/ai/group/{id}/summary`, mas
/// não tinha nenhuma entrada na interface; a tarefa "peça um resumo" falhou).
///
/// O cartão é só a porta de entrada: o resumo abre numa folha própria
/// ([showAiSummarySheet]), com o estado "pensando", o texto em destaque e as
/// ações "Copiar" e "Gerar de novo". Antes o texto aparecia espremido dentro
/// do cartão (pedido do autor: "abrir num dialog, nível sênior").
class GroupAiSummaryCard extends StatelessWidget {
  const GroupAiSummaryCard({super.key, required this.viewModel});

  final GroupDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasSummary = viewModel.aiSummary != null;

    return DashedBorder(
      color: colors.surface,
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
            const SizedBox(height: 12),
            AppButton(
              label: hasSummary ? 'Ver resumo' : 'Gerar resumo',
              icon: LucideIcons.sparkles,
              variant: AppButtonVariant.iaTonal,
              height: 44,
              onPressed: () => showAiSummarySheet(context, viewModel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Abre a folha do resumo e, se ainda não há resumo, já pede um à IA.
Future<void> showAiSummarySheet(BuildContext context, GroupDetailViewModel viewModel) async {
  // Consentimento próprio para a IA antes do primeiro envio (LGPD, art. 33).
  if (!await AiConsent.ensure(context) || !context.mounted) return;
  if (viewModel.aiSummary == null && !viewModel.aiSummaryLoading) viewModel.generateAiSummary();
  return showAiSheet<void>(
    context: context,
    title: 'Resumo da panela',
    subtitle: 'Gerado pela IA a partir das despesas',
    listenable: viewModel,
    body: (context) {
      final summary = viewModel.aiSummary;
      if (viewModel.aiSummaryLoading) {
        return const AiThinking(
          messages: ['Lendo as despesas…', 'Somando quem pagou o quê…', 'Escrevendo o resumo…'],
        );
      }
      if (viewModel.aiSummaryError != null && summary == null) {
        return AiSheetError(message: viewModel.aiSummaryError!, onRetry: viewModel.generateAiSummary);
      }
      if (summary == null) return const SizedBox(key: ValueKey('ai-empty'), height: 40);
      return _SummaryResult(key: ValueKey(summary), summary: summary);
    },
    footer: (context) {
      final summary = viewModel.aiSummary;
      if (summary == null || viewModel.aiSummaryLoading) return null;
      return Row(
        children: [
          Expanded(child: _CopyButton(text: summary)),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              label: 'Gerar de novo',
              icon: LucideIcons.refreshCw,
              variant: AppButtonVariant.outline,
              height: AppSpacing.minTouchTarget + 4,
              onPressed: viewModel.generateAiSummary,
            ),
          ),
        ],
      );
    },
  );
}

class _SummaryResult extends StatelessWidget {
  const _SummaryResult({super.key, required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Citação com a barra lateral em `ia`: é texto da IA, não do app.
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: colors.iaBg.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppRadius.input),
            border: Border(left: BorderSide(color: colors.ia, width: 3)),
          ),
          child: SelectableText(
            summary,
            style: AppTypography.body.copyWith(fontSize: 16, height: 1.55).on(colors.text),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(LucideIcons.info, size: 13, color: colors.textMuted),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Texto gerado por IA. Os valores exatos estão no "Acerto sugerido".',
                style: AppTypography.listRowSub.on(colors.textMuted),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Copiar" que vira "Copiado" por 2 s: o aviso de rodapé ficaria escondido
/// atrás da folha.
class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text});

  final String text;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    AppHaptics.success();
    if (!mounted) return;
    setState(() => _copied = true);
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.durationOf(context, AppMotion.fast),
      child: AppButton(
        key: ValueKey(_copied),
        label: _copied ? 'Copiado' : 'Copiar',
        icon: _copied ? LucideIcons.check : LucideIcons.copy,
        height: AppSpacing.minTouchTarget + 4,
        onPressed: _copied ? () {} : _copy,
      ),
    );
  }
}
