import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_haptics.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/money_text.dart';

/// Comemoração curta depois de salvar uma despesa (pedido do autor, 31/10):
/// a panela entra quicando, três moedas caem dentro dela (a panela "pula" a
/// cada uma) e aparece o selo de confirmado com o valor. Some sozinha em
/// ~1,9 s ou com um toque. Com "reduzir animações" vira só o cartão parado.
Future<void> showExpenseSavedCelebration(BuildContext context, {required double amount, required String detail}) {
  AppHaptics.success();
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: AppMotion.durationOf(context, AppMotion.medium),
    pageBuilder: (context, animation, secondary) => _Celebration(amount: amount, detail: detail),
    transitionBuilder: (context, animation, _, child) => FadeTransition(opacity: animation, child: child),
  );
}

class _Celebration extends StatefulWidget {
  const _Celebration({required this.amount, required this.detail});

  final double amount;
  final String detail;

  @override
  State<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<_Celebration> with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 1900);

  late final AnimationController _c = AnimationController(vsync: this, duration: _total);

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) _c.value = 0.7; // pula direto pro cartão
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Fração de [t] dentro da janela [a, b] (0 antes, 1 depois).
  double _win(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).maybePop(),
      child: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            // Entrada da panela: quique (0 a 0,25).
            final enter = Curves.elasticOut.transform(_win(t, 0, 0.3));
            // Três moedas caindo em sequência; cada pouso dá um "pulo".
            const drops = [(0.18, 0.40), (0.30, 0.52), (0.42, 0.64)];
            var bump = 0.0;
            for (final (_, b) in drops) {
              final land = _win(t, b, b + 0.08);
              if (land > 0 && land < 1) bump = math.max(bump, math.sin(land * math.pi));
            }
            final card = Curves.easeOutBack.transform(_win(t, 0.62, 0.82));

            return Material(
              color: Colors.transparent,
              child: Container(
                width: 280,
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 30, offset: const Offset(0, 12))],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 150,
                      height: 132,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.bottomCenter,
                        children: [
                          for (var i = 0; i < drops.length; i++)
                            _Coin(
                              progress: _win(t, drops[i].$1, drops[i].$2),
                              dx: (i - 1) * 22.0,
                              colors: colors,
                            ),
                          Transform.translate(
                            offset: Offset(0, -6 * bump),
                            child: Transform.scale(
                              scale: (0.6 + 0.4 * enter) * (1 + 0.06 * bump),
                              child: Image.asset(
                                'assets/images/panela_icon_sem_fundo_sem_escrita.png',
                                width: 130,
                                height: 130,
                              ),
                            ),
                          ),
                          // Selo de confirmado no canto da panela.
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Transform.scale(
                              scale: card,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: colors.receberSolid,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: colors.surface, width: 3),
                                ),
                                child: const Icon(LucideIcons.check, size: 18, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Opacity(
                      opacity: card.clamp(0.0, 1.0),
                      child: Column(
                        children: [
                          Text('Despesa lançada', style: AppTypography.listRowName.copyWith(fontSize: 18).on(colors.text)),
                          const SizedBox(height: 6),
                          MoneyText(widget.amount, size: 22, tone: MoneyTone.neutral),
                          const SizedBox(height: 4),
                          Text(
                            widget.detail,
                            textAlign: TextAlign.center,
                            style: AppTypography.body.copyWith(fontSize: 13, color: colors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Moeda "R$" caindo do alto até a boca da panela (some ao entrar).
class _Coin extends StatelessWidget {
  const _Coin({required this.progress, required this.dx, required this.colors});

  final double progress;
  final double dx;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) return const SizedBox.shrink();
    final fall = Curves.easeIn.transform(progress);
    return Positioned(
      // Do alto até a boca da panela (a panela é desenhada por cima).
      bottom: 120 - fall * 80,
      left: 75 - 13 + dx,
      child: Opacity(
        opacity: progress > 0.85 ? (1 - progress) / 0.15 : 1,
        child: Transform.rotate(
          angle: progress * math.pi,
          child: Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF2C14E),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD69E2E), width: 2),
            ),
            child: Text('R\$', style: AppTypography.listRowTrailingLegend.copyWith(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFF7A5410))),
          ),
        ),
      ),
    );
  }
}
