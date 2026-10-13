import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// O `Input` do design system: rótulo 12/600 acima, campo 52 radius 14
/// borda `lineStrong`, anel de foco `receber` (ou `pagar` com erro).
/// Campos de senha ganham o toggle de olho automaticamente.
class AppInput extends StatefulWidget {
  const AppInput({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.errorText,
    this.helperText,
    this.onChanged,
    this.enabled = true,
    this.inputFormatters,
    this.textInputAction,
    this.onSubmitted,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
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
    setState(() => _focused = _focusNode.hasFocus);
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

    final borderColor = hasError
        ? colors.pagar
        : _focused
            ? colors.receber
            : colors.lineStrong;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.meta.copyWith(fontSize: 12, fontWeight: FontWeight.w600).on(colors.textBody),
        ),
        const SizedBox(height: 6),
        Container(
          height: AppSpacing.minTouchTarget + 8,
          decoration: BoxDecoration(
            color: widget.enabled ? colors.surface : colors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.input),
            border: Border.all(color: borderColor, width: _focused ? 1.5 : 1),
            boxShadow: _focused && !hasError
                ? [
                    BoxShadow(
                      color: colors.receber.withValues(alpha: 0.1),
                      blurRadius: 0,
                      spreadRadius: 3,
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              if (widget.prefixIcon != null) ...[
                Icon(widget.prefixIcon, size: 18, color: colors.textMuted),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  obscureText: widget.obscureText && _obscured,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  textInputAction: widget.textInputAction,
                  onSubmitted: widget.onSubmitted,
                  scrollPadding: widget.scrollPadding,
                  onChanged: widget.onChanged,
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
                    icon: Icon(
                      _obscured ? LucideIcons.eye : LucideIcons.eyeOff,
                      size: 18,
                      color: colors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  ),
                )
              else
                const SizedBox(width: 14),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Text(widget.errorText!, style: AppTypography.listRowSub.on(colors.pagar)),
        ] else if (widget.helperText != null) ...[
          const SizedBox(height: 4),
          Text(widget.helperText!, style: AppTypography.listRowSub.on(colors.textMuted)),
        ],
      ],
    );
  }
}
