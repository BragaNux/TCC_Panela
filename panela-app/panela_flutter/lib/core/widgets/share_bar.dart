import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'motion.dart';

/// Barra proporcional de participação (quem pagou o quê / como a despesa
/// é dividida). Cada valor de [parts] vira um segmento com largura
/// proporcional; as cores ciclam pela paleta `share[]` de [AppColors].
///
/// Altura sugerida pelo handoff: 6px na lista de panelas, 10px na tela de
/// nova despesa.
///
/// Ao aparecer, a barra é revelada da esquerda pra direita ([GrowIn], 300 ms)
/// por um recorte, sem mexer no layout dos segmentos (as larguras finais já
/// estão certas desde o primeiro frame). Com reduzir movimento, nasce cheia.
class ShareBar extends StatelessWidget {
  const ShareBar({super.key, required this.parts, this.height = 6});

  final List<double> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors.share;
    if (parts.isEmpty) {
      return SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(color: context.colors.surfaceAlt, borderRadius: BorderRadius.circular(4)),
        ),
      );
    }

    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Row(
        // Sem stretch, o ColoredBox sem filho colapsa para altura 0
        // dentro do Row (default crossAxisAlignment.center dá
        // constraints soltas no eixo cruzado).
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              // flex é inteiro no Flutter; garantimos peso mínimo para
              // que uma parte de valor 0 ainda apareça como um traço.
              flex: (parts[i].clamp(0.0, double.infinity) * 1000).clamp(1, 100000).round(),
              child: ColoredBox(color: colors[i % colors.length]),
            ),
          ],
        ],
      ),
    );

    return SizedBox(
      height: height,
      child: RepaintBoundary(
        child: GrowIn(
          value: 1,
          builder: (context, t) => t >= 1 ? bar : ClipRect(clipper: RevealClipper(t), child: bar),
        ),
      ),
    );
  }
}

/// Recorta da esquerda até a fração [fraction] da largura.
class RevealClipper extends CustomClipper<Rect> {
  const RevealClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * fraction.clamp(0.0, 1.0), size.height);

  @override
  bool shouldReclip(RevealClipper oldClipper) => oldClipper.fraction != fraction;
}
