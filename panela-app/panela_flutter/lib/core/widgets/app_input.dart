import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'motion.dart';
import 'tap_to_edit.dart';

/// O `Input` do design system: rótulo 12/600 acima, campo 52 radius 14
/// borda `lineStrong`, anel de foco `receber` (ou `pagar` com erro).
/// Campos de senha ganham o toggle de olho automaticamente.
///
/// A caixa inteira (52 de altura, ícone incluso) foca o campo ao toque, não
/// só a linha do texto: o `TextField` é "colapsado" no meio da caixa e, sem
/// isso, um toque perto da borda não fazia nada.
class AppInput extends StatefulWidget {
  const AppInput({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.prefixText,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.enabled = true,
    this.inputFormatters,
    this.textInputAction,
    this.onSubmitted,
    this.scrollPadding = const EdgeInsets.all(20),
    this.onFocusChange,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.maxLines = 1,
  });

  final String label;

  /// Acima de 1, o campo começa com uma linha e cresce pra baixo conforme o
  /// texto aumenta (até esse número de linhas), em vez de rolar pro lado
  /// (autor, 02/11: "Do que se trata" ficava escondido). O texto quebra
  /// sozinho; Enter continua sendo a ação do teclado, sem linha nova.
  final int maxLines;
  final TextEditingController? controller;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;

  /// Texto fixo antes do valor (ex.: "R$" nos campos de dinheiro), pra ficar
  /// claro que é um valor e em que moeda.
  final String? prefixText;
  final String? errorText;
  final String? helperText;
  final ValueChanged<String>? onChanged;

  /// `false` pra campos somente-leitura (ex: e-mail no diálogo "Nome e
  /// e-mail" — "o e-mail não pode ser alterado"): sem cursor/foco, texto em
  /// `textMuted`, sem alterar o layout dos outros campos.
  final bool enabled;

  /// Formatadores do `TextField` interno (ex: `CentsInputFormatter` num campo
  /// de dinheiro dentro de um diálogo — primeiro uso: valor previsto e
  /// orçamento total do planejamento).
  final List<TextInputFormatter>? inputFormatters;

  /// Tecla de ação do teclado (`next` pula pro próximo campo; `done` com
  /// [onSubmitted] envia o formulário — ex: Login).
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Margem que o `Scrollable` ancestral garante visível em volta do campo
  /// quando ele ganha foco — um `bottom` maior deixa à vista também o botão
  /// logo abaixo (ex: "Entrar" com o teclado aberto).
  final EdgeInsets scrollPadding;

  /// Avisado quando o campo ganha ou perde o foco. Ex.: o Login só valida um
  /// campo depois que a pessoa sai dele (nunca enquanto ela ainda está
  /// digitando pela primeira vez).
  final ValueChanged<bool>? onFocusChange;

  /// Dicas pro preenchimento automático do sistema (e-mail, senha salva).
  final Iterable<String>? autofillHints;

  final TextCapitalization textCapitalization;

  /// `false` em e-mail: o corretor "consertava" o endereço (maiúscula no
  /// começo, sugestão trocando o domínio). Desliga as sugestões junto.
  final bool autocorrect;

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  final _focusNode = FocusNode();
  late bool _obscured = widget.obscureText;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
    widget.onFocusChange?.call(_focused);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final fast = AppMotion.durationOf(context, AppMotion.fast);

    final borderColor = hasError
        ? colors.pagar
        : _focused
        ? colors.receber
        : colors.lineStrong;
    // Anel de foco também no erro (em `pagar`): o campo com problema é o que
    // mais precisa chamar o olho.
    final ringColor = hasError ? colors.pagar : colors.receber;
    final iconColor = hasError
        ? colors.pagar
        : _focused
        ? colors.text
        : colors.textMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.meta.copyWith(fontSize: 12, fontWeight: FontWeight.w600).on(colors.textBody),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? () => TapToEdit.editFieldIn(context) : null,
          child: AnimatedContainer(
            duration: fast,
            curve: AppMotion.standard,
            height: widget.maxLines == 1 ? AppSpacing.minTouchTarget + 8 : null,
            constraints: widget.maxLines == 1 ? null : const BoxConstraints(minHeight: AppSpacing.minTouchTarget + 8),
            padding: widget.maxLines == 1 ? null : const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: widget.enabled ? colors.surface : colors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(color: borderColor, width: _focused ? 1.5 : 1),
              boxShadow: [
                BoxShadow(
                  color: ringColor.withValues(alpha: _focused ? 0.1 : 0),
                  blurRadius: 0,
                  spreadRadius: _focused ? 3 : 0,
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                if (widget.prefixIcon != null) ...[
                  TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: iconColor),
                    duration: fast,
                    builder: (context, c, _) => Icon(widget.prefixIcon, size: 18, color: c),
                  ),
                  const SizedBox(width: 10),
                ],
                if (widget.prefixText != null) ...[
                  Text(
                    widget.prefixText!,
                    style: AppTypography.input
                        .copyWith(fontWeight: FontWeight.w600)
                        .on(hasError ? colors.pagar : colors.textMuted),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    enabled: widget.enabled,
                    obscureText: widget.obscureText && _obscured,
                    keyboardType: widget.keyboardType,
                    minLines: 1,
                    maxLines: widget.obscureText ? 1 : widget.maxLines,
                    inputFormatters: widget.inputFormatters,
                    textInputAction: widget.textInputAction,
                    onSubmitted: widget.onSubmitted,
                    scrollPadding: widget.scrollPadding,
                    onChanged: widget.onChanged,
                    autofillHints: widget.enabled ? widget.autofillHints : null,
                    textCapitalization: widget.textCapitalization,
                    autocorrect: widget.autocorrect,
                    enableSuggestions: widget.autocorrect,
                    style: AppTypography.input.on(widget.enabled ? colors.text : colors.textMuted),
                    cursorColor: colors.receber,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      hintText: widget.hint,
                      hintStyle: AppTypography.input.on(colors.textMuted),
                    ),
                  ),
                ),
                if (widget.obscureText)
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: _obscured ? 'Mostrar senha' : 'Ocultar senha',
                      icon: AnimatedSwitcher(
                        duration: fast,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(scale: Tween(begin: 0.8, end: 1.0).animate(animation), child: child),
                        ),
                        child: Icon(
                          _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                          key: ValueKey(_obscured),
                          size: 18,
                          color: colors.textMuted,
                        ),
                      ),
                      onPressed: () => setState(() => _obscured = !_obscured),
                    ),
                  )
                else
                  const SizedBox(width: 14),
              ],
            ),
          ),
        ),
        // A mensagem abaixo do campo abre e fecha com a altura animada, pra
        // um erro de validação não dar um "pulo" no formulário.
        RevealSize(
          visible: hasError || widget.helperText != null,
          contentKey: hasError ? 'erro: ${widget.errorText}' : 'ajuda: ${widget.helperText}',
          duration: AppMotion.fast,
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(LucideIcons.circleAlert, size: 13, color: colors.pagar),
                      ),
                      const SizedBox(width: 6),
                      Expanded(child: Text(widget.errorText!, style: AppTypography.listRowSub.on(colors.pagar))),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(widget.helperText ?? '', style: AppTypography.listRowSub.on(colors.textMuted)),
                ),
        ),
      ],
    );
  }
}
