import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'motion.dart';

/// Cor de ícone sobre `inkAlt` (handoff): a faixa `ink` é escura nos dois
/// temas, então não muda com claro/escuro.
const kIconOnInk = Color(0xFFD9D6CB);

/// Botão quadrado só-ícone sobre a faixa `ink` (voltar, fechar, menu, sino):
/// fundo `inkAlt`, ícone claro, alvo de 44 e o mesmo "afundar" ao toque dos
/// cartões e botões do app. O [tooltip] é também o rótulo do leitor de tela.
///
/// [overlay] desenha algo por cima do ícone (ex.: o ponto de não lidas do
/// sino do Início).
class InkIconButton extends StatelessWidget {
  const InkIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = AppSpacing.minTouchTarget,
    this.iconSize = 19,
    this.radius = AppRadius.chip + 2,
    this.overlay,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final double radius;

  /// Desenhado por cima do ícone (ex.: ponto de não lidas).
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = BorderRadius.circular(radius);
    return Tooltip(
      message: tooltip,
      child: PressScale(
        scale: 0.92,
        enabled: onPressed != null,
        child: SizedBox(
          width: size,
          height: size,
          child: Material(
            color: colors.inkAlt,
            borderRadius: shape,
            child: InkWell(
              borderRadius: shape,
              onTap: onPressed,
              child: Stack(
                children: [
                  Center(child: Icon(icon, size: iconSize, color: kIconOnInk)),
                  ?overlay,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
