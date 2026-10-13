import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/screen_header.dart';
import '../viewmodels/plan_viewmodel.dart';

/// Terracota fixo do tema escuro (`AppColors.dark.pagar`) pro valor
/// "REALIZADO" estourado continuar legível sobre a faixa `ink`, que é escura
/// nos dois temas. Dentro do previsto o realizado é neutro (`textOnInk`) — o
/// verde de antes violava a regra "verde só pra a receber" (M4 do piloto).
const _kPagarOnInk = Color(0xFFE98B64);

/// Faixa `ink` da `PlanScreen`: voltar, "Planejamento" + nome da panela e o
/// herói "PLANEJADO · REALIZADO" (mesmo padrão de `TOTAL NA PANELA · SUA
/// PARTE` em `group_header.dart`). Não há frame no handoff pra esta tela —
/// deriva de `ScreenHeader` + o herói da 1b.
class PlanHeader extends StatelessWidget {
  const PlanHeader({super.key, required this.viewModel, required this.onBack});

  final PlanViewModel viewModel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final planejado = viewModel.planejadoTotal;

    // Neutro, a menos que tenha passado do planejado (sem nada planejado
    // não existe "estouro").
    final realizadoColor = planejado > 0 && viewModel.estourou ? _kPagarOnInk : colors.textOnInk;

    return ScreenHeader(
      title: 'Planejamento',
      subtitle: viewModel.group?.nome,
      onBack: onBack,
      bottom: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _HeroStat(label: 'PLANEJADO', value: planejado, colors: colors),
          const SizedBox(width: 14),
          Container(width: 1, height: 34, color: const Color(0xFF33362C)),
          const SizedBox(width: 14),
          _HeroStat(label: 'REALIZADO', value: viewModel.realizadoTotal, colors: colors, valueColor: realizadoColor),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, required this.colors, this.valueColor});

  final String label;
  final double value;
  final AppColors colors;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTypography.heroLabel.on(colors.mutedOnInk)),
        const SizedBox(height: 3),
        AnimatedMoneyText(
          value,
          size: 24,
          tone: MoneyTone.neutral,
          style: TextStyle(color: valueColor ?? colors.textOnInk, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
