import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Marca do Panela pulsando — o loader de marca do handoff ("manter
/// `PanelaLoader` (logo pulsando) — só troque o rótulo para 13px
/// `textMuted`"). Recria o `PanelaLoader.tsx` do app Expo antigo (pulso de
/// escala + opacidade em loop, 700ms por meia-volta), com amplitude menor e
/// **começando em escala 1 / opacidade 1**: no bootstrap ele substitui o
/// splash nativo, que mostra a mesma marca parada — se nascesse encolhido ou
/// esmaecido, a troca nativo → Flutter daria um "pulo" visível.
///
/// Respeita `MediaQuery.disableAnimations` (reduzir movimento): fica parado.
class PanelaLoader extends StatefulWidget {
  const PanelaLoader({super.key, this.size = 72, this.label});

  /// Lado do quadrado da imagem da marca (a marca ocupa ~68% dele, o resto é
  /// respiro transparente do PNG).
  final double size;

  /// Rótulo opcional abaixo da marca (13px `textMuted`).
  final String? label;

  static const assetPath = 'assets/images/panela_icon_sem_fundo_sem_escrita.png';

  /// Meia-volta do pulso (encolhe ou volta) — a mesma do Expo.
  static const halfCycle = Duration(milliseconds: 700);

  @override
  State<PanelaLoader> createState() => _PanelaLoaderState();
}

class _PanelaLoaderState extends State<PanelaLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: PanelaLoader.halfCycle);
  late final Animation<double> _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  late final Animation<double> _scale = Tween<double>(begin: 1, end: 0.94).animate(_curve);
  late final Animation<double> _opacity = Tween<double>(begin: 1, end: 0.7).animate(_curve);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mark = Image.asset(
      PanelaLoader.assetPath,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      // Sem isso a imagem entra com um frame vazio enquanto decodifica.
      gaplessPlayback: true,
    );

    return Semantics(
      label: widget.label ?? 'Carregando',
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: FadeTransition(
              opacity: _opacity,
              child: ScaleTransition(scale: _scale, child: mark),
            ),
          ),
          if (widget.label != null) ...[
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: Text(
                widget.label!,
                textAlign: TextAlign.center,
                style: AppTypography.meta.on(context.colors.textMuted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tela cheia do bootstrap (`AuthGate` enquanto a sessão salva é lida):
/// fundo `paper` + [PanelaLoader] centralizado, no mesmo tamanho e posição
/// da marca do splash nativo (Android 12+: ícone de 288dp com a marca em
/// ~41% → ~119dp; aqui 176dp × 68% ≈ 119dp), pra a troca nativo → Flutter
/// não ter salto.
class PanelaSplashScreen extends StatelessWidget {
  const PanelaSplashScreen({super.key});

  static const markImageSize = 176.0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: context.colors.paper,
        body: const Center(child: PanelaLoader(size: markImageSize)),
      ),
    );
  }
}
