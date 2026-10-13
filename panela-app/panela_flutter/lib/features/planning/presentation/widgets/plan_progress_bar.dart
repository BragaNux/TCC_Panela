import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/motion.dart';

/// Barra de 5px "realizado sobre previsto": trilho `surfaceAlt` e
/// preenchimento proporcional em `receber` (dentro do previsto) ou `pagar`
/// (estourou). Mesmo traço da barra de "Quem pagou o quê" (1b), só que com
/// trilho — aqui o que importa é quanto do envelope já foi consumido, não a
/// participação relativa entre pessoas (isso é o `ShareBar`).
///
/// Usada nas linhas de envelope e de categoria da `PlanScreen` e no card
/// "Orçamento" do Resumo da panela.
///
/// O preenchimento cresce do zero ao aparecer e anima entre valores quando o
/// realizado muda ([GrowIn]); a troca verde → terracota também é suave.
class PlanProgressBar extends StatelessWidget {
  const PlanProgressBar({super.key, required this.fraction, required this.over, this.height = 5});

  /// 0..1 (valores fora do intervalo são cortados).
  final double fraction;

  /// Realizado passou do previsto — pinta em `pagar`.
  final bool over;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final clamped = fraction.clamp(0.0, 1.0);
    // Um envelope com gasto minúsculo ainda mostra um traço visível.
    final visible = clamped > 0 && clamped < 0.02 ? 0.02 : clamped;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: colors.surfaceAlt),
            GrowIn(
              value: visible,
              builder: (context, v) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: v.clamp(0.0, 1.0),
                  heightFactor: 1,
                  child: AnimatedContainer(
                    duration: AppMotion.durationOf(context, AppMotion.medium),
                    color: over ? colors.pagar : colors.receber,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
