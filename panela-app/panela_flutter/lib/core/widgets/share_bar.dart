import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Barra proporcional de participação (quem pagou o quê / como a despesa
/// é dividida). Cada valor de [parts] vira um segmento com largura
/// proporcional; as cores ciclam pela paleta `share[]` de [AppColors].
///
/// Altura sugerida pelo handoff: 6px na lista de panelas, 10px na tela de
/// nova despesa.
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
          decoration: BoxDecoration(
            color: context.colors.surfaceAlt,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: ClipRRect(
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
                flex: (parts[i].clamp(0.0, double.infinity) * 1000)
                    .clamp(1, 100000)
                    .round(),
                child: ColoredBox(color: colors[i % colors.length]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
