import 'package:flutter/material.dart';

/// Bloco de ação ou de estado vazio ("Planejar esta panela", "Entender as
/// contas com IA", "Nova reserva", "nada pendente"...).
///
/// Era uma borda tracejada (handoff). O autor pediu, em 02/11, que nada no app
/// fosse contornado, porque o padrão ficava feio. Agora o bloco é **preenchido**
/// com [color] e não tem traço: `surface` (cartão branco) em cima do fundo da
/// tela, `surfaceAlt` dentro de um cartão. O nome e os parâmetros ficaram
/// iguais para não mexer na estrutura das telas; os de traço ([strokeWidth],
/// [dashWidth], [gapWidth]) não têm mais efeito.
class DashedBorder extends StatelessWidget {
  const DashedBorder({
    super.key,
    required this.child,
    required this.color,
    this.radius = 16,
    this.strokeWidth = 1,
    this.dashWidth = 5,
    this.gapWidth = 4,
  });

  final Widget child;
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double gapWidth;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
