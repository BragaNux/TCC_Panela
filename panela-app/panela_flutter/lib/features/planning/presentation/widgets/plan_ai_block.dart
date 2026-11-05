import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/ai_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/money_input_formatter.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/theme/app_motion.dart';
import '../viewmodels/plan_viewmodel.dart';
import 'plan_format.dart';
import '../../../../core/widgets/tap_to_edit.dart';
import '../../../legal/ai_consent.dart';

/// Bloco de IA da `PlanScreen` (borda tracejada + ícone em `iaBg`, como o
/// "Planejar com IA" da 1b). É só a porta de entrada: "Sugerir itens com IA"
/// abre a folha [showPlanSuggestionsSheet], onde ficam o estado "pensando",
/// a lista de sugestões (checkbox + valor editável) e o "Adicionar N itens"
/// fixo no rodapé. Antes a lista inteira crescia dentro do cartão, no meio
/// do planejamento (pedido do autor: "abrir num dialog, nível sênior").
class PlanAiBlock extends StatelessWidget {
  const PlanAiBlock({
    super.key,
    required this.viewModel,
    required this.onSuggest,
    required this.onAccept,
    this.onEditDescription,
  });

  final PlanViewModel viewModel;

  /// Nulos quando a panela está finalizada (escrita bloqueada). [onSuggest]
  /// abre a folha (ver `PlanScreen`).
  final VoidCallback? onSuggest;
  final VoidCallback? onAccept;

  /// Abre o diálogo "Descrição da panela" (aviso de panela sem descrição).
  final VoidCallback? onEditDescription;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final pending = viewModel.suggestions?.length ?? 0;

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
                        'Sugerir itens com IA',
                        style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600, color: colors.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'A IA monta as reservas a partir do evento (o que é, data, local e '
                        'teto), e você revisa os valores antes de adicionar.',
                        style: AppTypography.body.copyWith(fontSize: 12, color: colors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (viewModel.suggestions == null && !viewModel.groupHasDescription) ...[
              // A2 do piloto: sem descrição a IA só tem o nome da panela e a
              // sugestão sai genérica. Avisa e oferece preencher, sem
              // bloquear o botão de sugerir.
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(LucideIcons.info, size: 13, color: colors.textBody),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Esta panela está sem descrição. A IA usa a descrição pra entender o '
                            'evento (tipo, quantas pessoas, duração). Vale preencher antes.',
                            style: AppTypography.listRowSub.on(colors.textBody),
                          ),
                        ),
                      ],
                    ),
                    if (onEditDescription != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: onEditDescription,
                          style: TextButton.styleFrom(
                            foregroundColor: colors.text,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            minimumSize: const Size(0, AppSpacing.minTouchTarget),
                          ),
                          icon: const Icon(LucideIcons.pencil, size: 14),
                          label: Text(
                            'Descrever a panela',
                            style: AppTypography.listRowSub.copyWith(fontWeight: FontWeight.w600).on(colors.text),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            AppButton(
              // Fechou a folha sem decidir: as sugestões continuam guardadas.
              label: pending > 0 ? 'Ver sugestões ($pending)' : 'Sugerir itens com IA',
              icon: LucideIcons.sparkles,
              variant: AppButtonVariant.iaTonal,
              height: 44,
              onPressed: onSuggest,
            ),
          ],
        ),
      ),
    );
  }
}

/// Abre a folha de sugestões e, se ainda não há sugestões, já pede à IA.
/// [onAccept] roda depois de a folha fechar (o aviso de "N reservas
/// adicionadas" aparece na tela, não escondido atrás da folha).
Future<void> showPlanSuggestionsSheet(
  BuildContext context,
  PlanViewModel viewModel, {
  required VoidCallback onAccept,
}) async {
  // Consentimento próprio para a IA antes do primeiro envio (LGPD, art. 33).
  if (!await AiConsent.ensure(context) || !context.mounted) return;
  if (viewModel.suggestions == null && !viewModel.suggesting) viewModel.suggest();
  final accepted = await showAiSheet<bool>(
    context: context,
    title: 'Sugestões para o orçamento',
    subtitle: 'Revise, desmarque ou ajuste os valores',
    listenable: viewModel,
    body: (context) {
      final suggestions = viewModel.suggestions;
      if (viewModel.suggesting) {
        return const AiThinking(
          messages: ['Lendo a descrição da panela…', 'Pensando no que costuma faltar…', 'Encaixando no orçamento…'],
          lines: 4,
        );
      }
      if (viewModel.suggestError != null && suggestions == null) {
        return AiSheetError(message: viewModel.suggestError!, onRetry: viewModel.suggest);
      }
      if (suggestions == null) return const SizedBox(key: ValueKey('ai-empty'), height: 40);
      final colors = context.colors;
      return Column(
        key: const ValueKey('ai-suggestions'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (viewModel.suggestionIsFallback)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(LucideIcons.info, size: 13, color: colors.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Sugestão padrão (a IA está indisponível agora).',
                      style: AppTypography.listRowSub.on(colors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < suggestions.length; i++) ...[
            _SuggestionRow(
              key: ValueKey('suggestion-$i-${suggestions[i].descricao}'),
              draft: suggestions[i],
              onToggle: () => viewModel.toggleSuggestion(i),
              onValueChanged: (v) => viewModel.setSuggestionValue(i, v),
            ),
          ],
          if (viewModel.suggestError != null) ...[
            const SizedBox(height: 10),
            Text(viewModel.suggestError!, style: AppTypography.listRowSub.on(colors.pagar)),
          ],
        ],
      );
    },
    footer: (context) {
      if (viewModel.suggestions == null || viewModel.suggesting) return null;
      final selectedCount = viewModel.selectedSuggestionCount;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // HE10: o total vai no próprio botão ("Adicionar 4 itens ·
          // R$ 1.110,00") e acompanha cada desmarcar/editar.
          AppButton(
            label: selectedCount == 0
                ? 'Marque ao menos um item'
                : '${selectedCount == 1 ? 'Adicionar 1 item' : 'Adicionar $selectedCount itens'}'
                      ' · ${MoneyText.format(viewModel.selectedSuggestionTotal)}',
            icon: LucideIcons.plus,
            height: AppSpacing.minTouchTarget + 6,
            onPressed: selectedCount == 0 ? null : () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
          // Era um texto cinza que ninguém via (autor, 29/10): descartar
          // apaga a lista inteira, então ganha o vermelho de ação destrutiva.
          AppButton(
            label: 'Descartar sugestões',
            icon: LucideIcons.x,
            variant: AppButtonVariant.danger,
            height: AppSpacing.minTouchTarget,
            onPressed: () {
              viewModel.clearSuggestions();
              Navigator.of(context).pop(false);
            },
          ),
        ],
      );
    },
  );
  if (accepted == true) onAccept();
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({super.key, required this.draft, required this.onToggle, required this.onValueChanged});

  final SuggestionDraft draft;
  final VoidCallback onToggle;
  final ValueChanged<double> onValueChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final category = planCategoryFor(draft.categoria);

    // Cartão por sugestão (autor, 31/10: com descrições longas a lista ficava
    // "tudo grudado"). Nome inteiro em cima, justificativa embaixo em linha
    // própria e o valor numa faixa separada, à direita.
    return AnimatedOpacity(
      duration: AppMotion.durationOf(context, AppMotion.fast),
      opacity: draft.selected ? 1 : 0.5,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: draft.selected ? colors.receber.withValues(alpha: 0.35) : colors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 10, 14, 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Checkbox(checked: draft.selected, onTap: onToggle),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(9)),
                        child: Icon(category.icon, size: 15, color: colors.textBody),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              draft.descricao,
                              style: AppTypography.listRowName.copyWith(fontSize: 14.5, height: 1.3).on(colors.text),
                            ),
                            const SizedBox(height: 2),
                            Text(category.label, style: AppTypography.listRowTrailingLegend.on(colors.textMuted)),
                            if (draft.justificativa.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                draft.justificativa,
                                style: AppTypography.body.copyWith(fontSize: 12.5, height: 1.4, color: colors.textBody),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 10),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.divider)),
              ),
              child: Row(
                children: [
                  Text('Valor previsto', style: AppTypography.listRowSub.on(colors.textMuted)),
                  const Spacer(),
                  Text('R\$', style: AppTypography.meta.copyWith(fontSize: 12).on(colors.textMuted)),
                  const SizedBox(width: 6),
                  // `IntrinsicWidth`: um `TextField` dentro de `Row` sem `Expanded`
                  // precisa de largura finita (ver "Armadilhas" no PROGRESS.md).
                  IntrinsicWidth(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 96),
                      child: TapToEdit(
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(color: colors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                          child: _SuggestionValueField(initial: draft.valorPrevisto, onChanged: onValueChanged),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo de valor de uma sugestão — controller próprio (o valor canônico mora
/// no `SuggestionDraft` do viewmodel), dígitos tratados como centavos.
class _SuggestionValueField extends StatefulWidget {
  const _SuggestionValueField({required this.initial, required this.onChanged});

  final double initial;
  final ValueChanged<double> onChanged;

  @override
  State<_SuggestionValueField> createState() => _SuggestionValueFieldState();
}

class _SuggestionValueFieldState extends State<_SuggestionValueField> {
  late final TextEditingController _controller = TextEditingController(text: formatMoneyInput(widget.initial));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return TextField(
      controller: _controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [MoneyInputFormatter()],
      textAlign: TextAlign.right,
      style: AppTypography.moneyList.copyWith(fontSize: 14).on(colors.text),
      cursorColor: colors.receber,
      decoration: const InputDecoration(border: InputBorder.none, isCollapsed: true),
      onChanged: (text) => widget.onChanged(parseMoneyInput(text)),
    );
  }
}

/// Checkbox 24 radius 8 do design system (o `Checkbox` do Material não bate
/// com o handoff — mesmo raciocínio do `_Checkbox` de "Nova panela" 1h).
class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      checked: checked,
      label: 'Incluir sugestão',
      child: SizedBox(
        width: AppSpacing.minTouchTarget - 12,
        height: AppSpacing.minTouchTarget - 12,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Center(
              child: AnimatedContainer(
                duration: AppMotion.durationOf(context, AppMotion.fast),
                curve: AppMotion.standard,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checked ? colors.receberSolid : colors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: checked ? colors.receberSolid : colors.lineStrong, width: 1.5),
                ),
                child: checked ? const Icon(LucideIcons.check, size: 15, color: Colors.white) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
