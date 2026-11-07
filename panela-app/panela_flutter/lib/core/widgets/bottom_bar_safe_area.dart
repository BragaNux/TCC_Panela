import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Espaço embaixo das barras de ação fixas ("Nova despesa", "Salvar
/// despesa", "Continuar").
///
/// `SafeArea(minimum: 30)` usa o maior entre o mínimo e a barra do Android:
/// na navegação por gestos (barra de ~24) sobra o mínimo, mas com os três
/// botões (~48) o botão encostava na barra, sem folga nenhuma (07/11). Aqui
/// fica o mínimo ou a barra mais [gap], o que for maior.
class BottomBarSafeArea extends StatelessWidget {
  const BottomBarSafeArea({super.key, required this.minimum, this.gap = 12, required this.child});

  final double minimum;
  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final system = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: math.max(minimum, system > 0 ? system + gap : 0)),
      child: child,
    );
  }
}
