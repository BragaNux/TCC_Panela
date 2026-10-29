import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_typography.dart';

/// "1. Evento · 2. Reservas · 3. Revisar": uma barra por etapa (preenchida
/// até a atual) e o nome embaixo, a atual em negrito. Usado nos fluxos em
/// etapas (planejamento, nova panela) pra pessoa saber onde está e quanto
/// falta. [onInk] para a faixa escura do cabeçalho; sem ele, sobre o papel.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.steps, required this.current, this.onInk = false});

  final List<String> steps;
  final int current;
  final bool onInk;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = onInk ? colors.textOnInk : colors.text;
    final idle = onInk ? colors.textOnInk.withValues(alpha: 0.18) : colors.line;

    return Semantics(
      label: 'Etapa ${current + 1} de ${steps.length}: ${steps[current]}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.durationOf(context, AppMotion.medium),
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= current ? colors.receber : idle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${i + 1}. ${steps[i]}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.listRowTrailingLegend.copyWith(
                        fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                        color: base.withValues(alpha: i == current ? 1 : 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
