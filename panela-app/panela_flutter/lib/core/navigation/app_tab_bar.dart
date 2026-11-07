import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../features/onboarding/guide/guide.dart';
import '../theme/app_colors.dart';
import '../theme/app_haptics.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/motion.dart';

class _TabSpec {
  const _TabSpec(this.icon, this.label);
  final IconData icon;
  final String label;
}

const _tabs = [
  _TabSpec(LucideIcons.walletMinimal, 'Saldo'),
  _TabSpec(LucideIcons.cookingPot, 'Panelas'),
  _TabSpec(LucideIcons.usersRound, 'Amigos'),
  _TabSpec(LucideIcons.user, 'Perfil'),
];

/// Altura da faixa de itens (handoff: itens de 56).
const _barHeight = 56.0;

/// Barra de abas do handoff: Saldo · Panelas · **[+]** · Amigos · Perfil.
/// O botão central não é uma aba — [onCreatePressed] abre uma rota modal
/// (ver `CreateGroupScreen`), corrigindo o bug do app antigo onde o "+"
/// era `Tabs.Screen` e ficava com o ícone "selecionado" e o pulso
/// permanentemente ativos.
///
/// O fundo da aba ativa (`surfaceAlt`) é **um só** e desliza até a aba
/// tocada, passando por baixo do "+" quando atravessa o meio; o ícone e o
/// rótulo trocam de cor junto. Trocar de aba dá um toque de seleção.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.currentIndex, required this.onTap, required this.onCreatePressed});

  /// Índice entre 0 e 3, referente às 4 abas reais (o "+" não conta).
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCreatePressed;

  /// Posição (0..4) de uma aba na linha, contando o "+" no meio.
  static int _slotOf(int tab) => tab < 2 ? tab : tab + 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            height: _barHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slot = constraints.maxWidth / 5;
                return Stack(
                  children: [
                    AnimatedPositioned(
                      duration: AppMotion.durationOf(context, AppMotion.slow),
                      curve: AppMotion.emphasized,
                      left: _slotOf(currentIndex) * slot + 2,
                      width: slot - 4,
                      top: 0,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surfaceAlt,
                          borderRadius: BorderRadius.circular(AppRadius.chip + 3),
                        ),
                      ),
                    ),
                    // Transparente: a tinta do toque é pintada aqui, por cima
                    // do fundo deslizante (sem isso ela ficaria atrás dele).
                    Material(
                      type: MaterialType.transparency,
                      child: Row(
                        children: [
                          _tabItem(context, 0),
                          _tabItem(context, 1),
                          _fab(context),
                          _tabItem(context, 2),
                          _tabItem(context, 3),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabItem(BuildContext context, int index) {
    final colors = context.colors;
    final spec = _tabs[index];
    final active = index == currentIndex;
    final color = active ? colors.receber : colors.textMuted;
    final duration = AppMotion.durationOf(context, AppMotion.fast);

    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.chip + 3),
          onTap: () {
            if (!active) AppHaptics.selection();
            onTap(index);
          },
          child: SizedBox(
            height: _barHeight,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: color),
              duration: duration,
              curve: AppMotion.standard,
              builder: (context, c, _) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: active ? 1.08 : 1,
                    duration: AppMotion.durationOf(context, AppMotion.medium),
                    curve: AppMotion.emphasized,
                    child: Icon(spec.icon, size: 21, color: c),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    spec.label,
                    style: AppTypography.listRowTrailingLegend.copyWith(
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: c,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fab(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Center(
        // Botão só-ícone: o tooltip é também o rótulo do leitor de tela.
        child: GuideTarget(
          id: 'shell.create',
          child: Tooltip(
            message: 'Nova panela',
            child: PressScale(
              scale: 0.92,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(color: colors.ink.withValues(alpha: 0.28), blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: Material(
                  // No escuro `ink` some sobre a barra; inverte como o AppButton.dark.
                  color: isDark ? colors.text : colors.ink,
                  borderRadius: BorderRadius.circular(17),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: () {
                      AppHaptics.selection();
                      onCreatePressed();
                    },
                    child: Icon(LucideIcons.plus, size: 24, color: isDark ? colors.ink : colors.textOnInk),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
