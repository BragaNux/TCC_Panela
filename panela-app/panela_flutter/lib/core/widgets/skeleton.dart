import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Esqueleto de carregamento: um pulso lento e discreto de opacidade em
/// blocos `surfaceAlt`, no lugar do spinner solto. Um único controlador por
/// área ([Skeleton]); os blocos ([SkeletonBox]) só leem a animação dele.
///
/// Com reduzir movimento, fica parado. Semântica: anuncia "Carregando" uma
/// vez para a área toda (os blocos não têm significado).
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, required this.child, this.label = 'Carregando'});

  final Widget child;
  final String label;

  /// Meia-volta do pulso. Lento de propósito: é "ainda estou buscando", não
  /// alerta.
  static const halfCycle = Duration(milliseconds: 850);

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: Skeleton.halfCycle);
  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: 0.55,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduced) {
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
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: FadeTransition(opacity: _opacity, child: widget.child),
        ),
      ),
    );
  }
}

/// Bloco do esqueleto. [onInk] = sobre a faixa escura do header.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius = 6, this.onInk = false});

  final double? width;
  final double height;
  final double radius;
  final bool onInk;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: onInk ? colors.inkAlt : colors.surfaceAlt,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Cartão-fantasma no formato dos cartões de lista do app (ícone/avatar +
/// duas linhas + valor à direita), com a mesma borda/raio de `AppCard`.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.leading = true, this.trailing = true, this.lines = 2, this.footer = false});

  final bool leading;
  final bool trailing;
  final int lines;

  /// Linha extra de largura total embaixo (barra/ações).
  final bool footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading) ...[const SkeletonBox(width: 38, height: 38, radius: 12), const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FractionallySizedBox(widthFactor: 0.62, child: SkeletonBox(height: 13)),
                    for (var i = 1; i < lines; i++) ...[
                      const SizedBox(height: 8),
                      FractionallySizedBox(widthFactor: i.isOdd ? 0.42 : 0.3, child: const SkeletonBox(height: 10)),
                    ],
                  ],
                ),
              ),
              if (trailing) ...[const SizedBox(width: 12), const SkeletonBox(width: 64, height: 15)],
            ],
          ),
          if (footer) ...[const SizedBox(height: 14), const SkeletonBox(height: 6, radius: 3)],
        ],
      ),
    );
  }
}

/// Lista padrão de esqueleto: [count] cartões com o espaçamento das listas
/// reais (10) e o padding de tela (20). [header] opcional acima (ex.: o
/// título de seção).
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.card = const SkeletonCard(), this.header});

  final int count;
  final Widget card;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: AppSpacing.screenPadding,
        children: [
          if (header != null) ...[Align(alignment: Alignment.centerLeft, child: header!), const SizedBox(height: 12)],
          for (var i = 0; i < count; i++) ...[if (i > 0) const SizedBox(height: 10), card],
        ],
      ),
    );
  }
}
