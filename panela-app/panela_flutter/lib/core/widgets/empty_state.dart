import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';

/// Estado vazio/erro do app: ícone num ladrilho 56 radius 18 (`surfaceAlt`,
/// mesmo desenho dos ícones de categoria, em escala maior), título opcional
/// 15/600, mensagem 13.5 `textMuted` e uma ação opcional (botão outline 44).
///
/// Neutro por regra: estado vazio não é "a receber" nem ação primária, então
/// não leva verde. [tone] `pagar` só pra erro.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.error = false,
  });

  final IconData icon;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  /// Erro de carregamento: ladrilho no tom `pagarBg`/`pagar`.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: error ? colors.pagarBg : colors.surfaceAlt,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.line),
            ),
            child: Icon(icon, size: 24, color: error ? colors.pagar : colors.textBody),
          ),
          const SizedBox(height: 16),
          if (title != null) ...[
            Text(
              title!,
              textAlign: TextAlign.center,
              style: AppTypography.listRowName.copyWith(fontSize: 15).on(colors.text),
            ),
            const SizedBox(height: 6),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(message, textAlign: TextAlign.center, style: AppTypography.body.on(colors.textMuted)),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            AppButton(
              label: actionLabel!,
              icon: actionIcon,
              variant: AppButtonVariant.outline,
              expand: false,
              height: AppSpacing.minTouchTarget,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
