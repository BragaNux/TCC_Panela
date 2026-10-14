import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_motion.dart';

/// Feedback de toque: o filho encolhe para [AppMotion.pressedScale] enquanto
/// o dedo está em cima e volta ao soltar. Não participa da arena de gestos
/// (é um `Listener`), então não rouba o toque do `InkWell` de dentro nem o
/// arrasto do `ListView` de fora: se o dedo andar mais que o "touch slop"
/// (começou a rolar), solta na hora.
///
/// Com reduzir movimento, não escala (a tinta do `InkWell` continua).
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.enabled = true, this.scale = AppMotion.pressedScale});

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;
  Offset? _origin;

  void _set(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.reduced(context)) return widget.child;
    return Listener(
      onPointerDown: (e) {
        _origin = e.position;
        _set(true);
      },
      onPointerMove: (e) {
        if (_origin != null && (e.position - _origin!).distance > kTouchSlop) _set(false);
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        child: widget.child,
      ),
    );
  }
}

/// `IndexedStack` que faz um fade curto (com um leve deslocamento pra cima)
/// na página que acabou de ficar visível. Todas as páginas continuam vivas
/// (mesmo estado/rolagem do `IndexedStack` puro) e a árvore não muda de
/// forma ao trocar de índice: só a animação da página ativa é trocada.
///
/// Usado na troca das 4 abas do `RootShell` e das 3 abas da panela aberta.
class FadeIndexedStack extends StatefulWidget {
  const FadeIndexedStack({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppMotion.medium, value: 1);
  late final Animation<double> _opacity = CurvedAnimation(parent: _controller, curve: AppMotion.standard);
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 0.008),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.standard));

  static const _still = AlwaysStoppedAnimation<double>(1);
  static const _noOffset = AlwaysStoppedAnimation<Offset>(Offset.zero);

  @override
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      if (AppMotion.reduced(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.index,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          FadeTransition(
            opacity: i == widget.index ? _opacity : _still,
            child: SlideTransition(position: i == widget.index ? _offset : _noOffset, child: widget.children[i]),
          ),
      ],
    );
  }
}

/// Marca o "primeiro render" de uma lista: os [Entrance] abaixo só animam se
/// forem montados logo depois deste widget aparecer (janela de
/// [_window]). Assim a lista entra escalonada quando o dado chega, mas um
/// refresh silencioso, um item que volta ao rolar ou um item novo depois não
/// repetem a animação.
///
/// Coloque-o no lugar onde a tela troca de "carregando" para "conteúdo"
/// (ele nasce junto com o conteúdo).
class EntranceGroup extends StatefulWidget {
  const EntranceGroup({super.key, required this.child});

  final Widget child;

  static const _window = Duration(milliseconds: 600);

  @override
  State<EntranceGroup> createState() => _EntranceGroupState();
}

class _EntranceGroupState extends State<EntranceGroup> {
  // Relógio de frames (não `DateTime.now()`): avança junto com o `pump` nos
  // testes e não depende do relógio de parede.
  final _born = _frameClock();

  @override
  Widget build(BuildContext context) => _EntranceScope(born: _born, child: widget.child);
}

class _EntranceScope extends InheritedWidget {
  const _EntranceScope({required this.born, required super.child});

  final Duration born;

  @override
  bool updateShouldNotify(_EntranceScope oldWidget) => born != oldWidget.born;
}

/// Item que aparece com fade + subida curta ([AppMotion.entranceOffset]),
/// escalonado por [index]. Só anima dentro de um [EntranceGroup] recém-criado
/// (ver lá) e nunca com reduzir movimento. Um controlador por item, sem
/// `Future.delayed` (o atraso é um `Interval` na própria curva).
class Entrance extends StatefulWidget {
  const Entrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _curve;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final scope = context.getInheritedWidgetOfExactType<_EntranceScope>();
    final fresh = scope != null && _frameClock() - scope.born < EntranceGroup._window;
    if (!fresh || AppMotion.reduced(context)) return;

    final slot = widget.index.clamp(0, AppMotion.maxStaggered - 1);
    final delay = AppMotion.staggerStep * slot;
    final total = delay + AppMotion.medium;
    final controller = AnimationController(vsync: this, duration: total);
    _controller = controller;
    _curve = CurvedAnimation(
      parent: controller,
      curve: Interval(delay.inMicroseconds / total.inMicroseconds, 1, curve: AppMotion.standard),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = _curve;
    if (curve == null) return widget.child;
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (context, child) {
        final t = curve.value;
        if (t >= 1) return child!;
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * AppMotion.entranceOffset), child: child),
        );
      },
    );
  }
}

/// Valor numérico que anima do anterior para o novo quando muda (contador).
/// No primeiro build não anima (o número já nasce certo); depois, cada
/// mudança corre em [AppMotion.slow] com [AppMotion.standard]. Com reduzir
/// movimento, troca seca.
///
/// [countFrom] faz o primeiro build contar a partir dele (só no herói do
/// Início, quando o saldo chega: a contagem curta diz "isto acabou de ser
/// calculado"). Listas e cartões nascem no valor certo, sem contar.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({super.key, required this.value, required this.builder, this.countFrom});

  final double value;
  final Widget Function(BuildContext context, double value) builder;
  final double? countFrom;

  /// Duração da contagem inicial ([countFrom]): mais longa que uma mudança
  /// comum pra dar tempo de o olho acompanhar, ainda abaixo de meio segundo.
  static const countUpDuration = Duration(milliseconds: 650);

  @override
  Widget build(BuildContext context) {
    final from = AppMotion.reduced(context) ? null : countFrom;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: from ?? value, end: value),
      duration: AppMotion.durationOf(context, from != null ? countUpDuration : AppMotion.slow),
      curve: from != null ? AppMotion.emphasized : AppMotion.standard,
      builder: (context, v, _) => builder(context, v),
    );
  }
}

/// Fração 0..1 que nasce em 0 e cresce até [value] na primeira vez (barras
/// que "crescem ao aparecer") e depois anima entre valores. Com reduzir
/// movimento, já nasce no valor final.
class GrowIn extends StatelessWidget {
  const GrowIn({super.key, required this.value, required this.builder});

  final double value;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduced ? value : 0, end: value),
      duration: reduced ? Duration.zero : AppMotion.slow,
      curve: AppMotion.emphasized,
      builder: (context, v, _) => builder(context, v),
    );
  }
}

/// Atalho pra filhos de `ListView`/`Column`: envolve cada item num
/// [Entrance] escalonado e intercala espaçadores de [gap].
List<Widget> staggered(List<Widget> items, {double gap = 0, int startIndex = 0}) => [
  for (var i = 0; i < items.length; i++) ...[
    if (i > 0 && gap > 0) SizedBox(height: gap),
    Entrance(index: startIndex + i, child: items[i]),
  ],
];

/// `Material` cuja cor de fundo faz cross-fade ([AppMotion.fast]) quando
/// muda: chips de categoria/envelope e segmentados (Igual/Porcentagem/Valor
/// fixo, Entrar/Criar conta) trocam de estado sem "piscar". A tinta do
/// `InkWell` de dentro continua funcionando normalmente.
class AnimatedInkSurface extends StatelessWidget {
  const AnimatedInkSurface({super.key, required this.color, required this.borderRadius, required this.child});

  final Color color;
  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: AppMotion.durationOf(context, AppMotion.fast),
      curve: AppMotion.standard,
      child: child,
      builder: (context, c, child) => Material(color: c, borderRadius: borderRadius, child: child),
    );
  }
}

/// Mostra/esconde [child] abrindo a altura com fade, ancorado em cima (campo
/// de nome do cadastro, mensagem de erro de um campo, aviso do servidor).
///
/// Diferente de `AnimatedSize`, mede certo nos intrínsecos em todo quadro (a
/// altura é um `SizeTransition`), então pode morar dentro de
/// `SliverFillRemaining`/`IntrinsicHeight` sem estourar no meio da animação.
/// Trocar o conteúdo visível por outro com outra [contentKey] (ex.: outra
/// mensagem de erro) faz o cross-fade dos dois, também com a altura animada.
class RevealSize extends StatelessWidget {
  const RevealSize({super.key, required this.visible, required this.child, this.contentKey, this.duration});

  final bool visible;
  final Widget child;

  /// Identidade do conteúdo visível; muda → cross-fade. Padrão: um só.
  final Object? contentKey;

  /// Padrão [AppMotion.medium].
  final Duration? duration;

  static const _hiddenKey = ValueKey<String>('reveal-hidden');

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.durationOf(context, duration ?? AppMotion.medium),
      switchInCurve: AppMotion.standard,
      switchOutCurve: AppMotion.exit,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SizeTransition(sizeFactor: animation, axisAlignment: -1, child: child),
      ),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topLeft,
        children: [...previous, ?current],
      ),
      child: visible
          ? KeyedSubtree(key: ValueKey<Object>(contentKey ?? 'reveal-visible'), child: child)
          : const SizedBox.shrink(key: _hiddenKey),
    );
  }
}

Duration _frameClock() => SchedulerBinding.instance.currentSystemFrameTimeStamp;
