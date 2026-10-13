import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Linha "por que o botão está desabilitado" logo acima do botão principal
/// de um formulário (HE11 da avaliação heurística: "Abrir panela"/"Salvar
/// despesa" ficavam cinza sem explicar o que faltava). 12 `textMuted`,
/// centralizada; [reason] nulo não desenha nada.
class DisabledReason extends StatelessWidget {
  const DisabledReason({super.key, required this.reason, this.bottomSpacing = 8});

  final String? reason;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final text = reason;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.metaSmall.copyWith(fontSize: 12).on(context.colors.textMuted),
      ),
    );
  }
}
