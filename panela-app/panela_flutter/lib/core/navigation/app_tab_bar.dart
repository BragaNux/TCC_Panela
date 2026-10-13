import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';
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

/// Barra de abas do handoff: Saldo · Panelas · **[+]** · Amigos · Perfil.
/// O botão central não é uma aba — [onCreatePressed] abre uma rota modal
/// (ver `CreateGroupScreen`), corrigindo o bug do app antigo onde o "+"
/// era `Tabs.Screen` e ficava com o ícone "selecionado" e o pulso
/// permanentemente ativos.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.currentIndex, required this.onTap, required this.onCreatePressed});

  /// Índice entre 0 e 3, referente às 4 abas reais (o "+" não conta).
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onCreatePressed;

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
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          // Sem isto, o `Center` do FAB (abaixo) recebe a altura "solta"
          // que o Scaffold dá ao bottomNavigationBar (0 até a altura toda
          // da tela) e tenta preencher todo esse espaço, fazendo a Row
          // inteira "pensar" que precisa da tela inteira — e sobra altura
          // zero pro body do Scaffold.
          child: IntrinsicHeight(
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
          borderRadius: BorderRadius.circular(AppRadius.chip),
          onTap: () => onTap(index),
          child: AnimatedContainer(
            duration: duration,
            curve: AppMotion.standard,
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: active ? colors.surfaceAlt : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: duration,
                  curve: AppMotion.standard,
                  builder: (context, c, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedScale(
                        scale: active ? 1.06 : 1,
                        duration: duration,
                        curve: AppMotion.standard,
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
              ],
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
        child: Tooltip(
          message: 'Nova panela',
          child: PressScale(
            scale: 0.94,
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
                  onTap: onCreatePressed,
                  child: Icon(LucideIcons.plus, size: 24, color: isDark ? colors.ink : colors.textOnInk),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
