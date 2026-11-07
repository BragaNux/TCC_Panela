import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';

/// Guia passo a passo por cima das telas de verdade (pedido do autor, 07/11:
/// "abre meio que um helper, foca no local que vai escrever"). A pessoa faz o
/// próprio evento enquanto o guia escurece o resto da tela, destaca onde
/// tocar ou escrever e explica o que aquilo faz.
///
/// Como funciona:
/// - cada lugar que o guia pode destacar é envolvido por [GuideTarget] com um
///   id (`'create.name'`, `'expense.total'`...);
/// - um [GuideTour] é a lista de [GuideStep]s, cada um apontando para um id;
/// - o [GuideHost], logo acima do `Navigator`, desenha o escurecido com o
///   recorte e o balão. Toque dentro do recorte passa para a tela; fora, não;
/// - passo [GuideAdvance.next] avança no "Próximo"; passo [GuideAdvance.tap]
///   avança sozinho quando o alvo do passo seguinte aparece (a pessoa tocou
///   no botão destacado e a tela mudou). Se o botão estava desabilitado, nada
///   muda e o guia espera.
///
/// Um alvo só conta quando está na rota do topo e ela terminou de entrar, de
/// modo que diálogos e folhas pausam o guia sem apagá-lo. Se a pessoa voltou
/// uma tela, o guia volta ao último passo visível do mesmo capítulo; se pulou
/// uma etapa (ex.: "Só abrir a panela" em vez de planejar), avança até o
/// primeiro passo visível adiante.
enum GuideAdvance { next, tap }

class GuideStep {
  const GuideStep({
    required this.chapter,
    required this.title,
    required this.text,
    this.target,
    this.advance = GuideAdvance.next,
  });

  /// Índice em [GuideTour.chapters].
  final int chapter;

  /// Id do [GuideTarget] destacado. `null`: balão no centro, sem recorte.
  final String? target;
  final String title;
  final String text;
  final GuideAdvance advance;
}

class GuideChapter {
  const GuideChapter({required this.label, required this.pausedHint});

  final String label;

  /// O que dizer quando a pessoa saiu das telas deste capítulo.
  final String pausedHint;
}

class GuideTour {
  const GuideTour({required this.chapters, required this.steps});

  final List<GuideChapter> chapters;
  final List<GuideStep> steps;
}

/// Estado do guia, um só para o app inteiro.
class GuideController extends ChangeNotifier {
  GuideController._();

  static final instance = GuideController._();

  /// Quanto tempo sem alvo à vista até aparecer o aviso de guia pausado. Uma
  /// troca de tela leva uns 300 ms; o aviso não pisca nela.
  static const pausedHintDelay = Duration(milliseconds: 900);

  /// Quanto tempo um alvo de outro passo precisa ficar à vista para o guia
  /// saltar até ele (voltar uma tela, pular uma etapa).
  static const jumpConfirmDelay = Duration(milliseconds: 250);

  final Map<String, Set<_GuideTargetState>> _targets = {};
  GuideTour? _tour;
  int _index = 0;
  Rect? _rect;
  bool _paused = false;
  bool _showPausedHint = false;
  Timer? _pausedTimer;
  Timer? _jumpTimer;
  int? _pendingJump;
  int? _confirmedJump;
  int? _scrolledFor;
  bool _framesHooked = false;
  bool _evaluateScheduled = false;

  /// Rota no topo do `Navigator` (ver [GuideRouteObserver]).
  Route<dynamic>? _topRoute;

  bool get active => _tour != null;
  GuideTour? get tour => _tour;
  int get index => _index;
  GuideStep? get step => _tour?.steps[_index];
  bool get isLast => _tour != null && _index == _tour!.steps.length - 1;

  /// Área do alvo em coordenadas globais (o [GuideHost] fica na origem).
  Rect? get targetRect => _rect;

  /// O passo atual tem alvo, mas ele não está à vista.
  bool get paused => _paused;

  /// Pausado há tempo suficiente, numa tela cheia (não num diálogo).
  bool get showPausedHint => _showPausedHint && _topRoute is PageRoute;

  void start(GuideTour tour) {
    _hookFrames();
    _tour = tour;
    _index = 0;
    _rect = null;
    // Escondido até o primeiro quadro achar o alvo (senão o balão aparece
    // no centro por um instante e pula).
    _paused = tour.steps.first.target != null;
    _scrolledFor = null;
    _clearPausedTimer();
    _clearJump();
    notifyListeners();
    _scheduleEvaluate();
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void stop() {
    if (_tour == null) return;
    _tour = null;
    _rect = null;
    _paused = false;
    _clearPausedTimer();
    _clearJump();
    notifyListeners();
  }

  /// "Próximo": o passo seguinte que dá para mostrar agora. Pula o que não
  /// está na tela (um cartão que não existe nesta panela, por exemplo).
  void next() {
    final tour = _tour;
    if (tour == null) return;
    if (isLast) {
      stop();
      return;
    }
    for (var i = _index + 1; i < tour.steps.length; i++) {
      final target = tour.steps[i].target;
      if (target == null || _visibleTarget(target) != null) {
        _setIndex(i);
        return;
      }
    }
    _setIndex(_index + 1);
  }

  /// Posição do passo atual dentro do capítulo, para o "2 de 7" do balão.
  (int, int) get chapterProgress {
    final tour = _tour!;
    final chapter = tour.steps[_index].chapter;
    var position = 0;
    var total = 0;
    for (var i = 0; i < tour.steps.length; i++) {
      if (tour.steps[i].chapter != chapter) continue;
      total++;
      if (i <= _index) position++;
    }
    return (position, total);
  }

  void _setIndex(int i) {
    if (i == _index) return;
    _index = i;
    _scrolledFor = null;
    _evaluate(notify: false);
    notifyListeners();
  }

  void _register(String id, _GuideTargetState state) {
    (_targets[id] ??= {}).add(state);
    _scheduleEvaluate();
  }

  void _unregister(String id, _GuideTargetState state) {
    _targets[id]?.remove(state);
    _scheduleEvaluate();
  }

  void _routeChanged(Route<dynamic>? top) {
    _topRoute = top;
    _scheduleEvaluate();
  }

  _GuideTargetState? _visibleTarget(String id) {
    final states = _targets[id];
    if (states == null) return null;
    for (final s in states) {
      if (s.visibleRect != null) return s;
    }
    return null;
  }

  bool _isVisible(String? id) => id != null && _visibleTarget(id) != null;

  /// Toda vez que o app desenha um quadro (rolagem, teclado, troca de tela),
  /// o guia confere depois do quadro onde está o alvo. Parado, nada roda.
  void _hookFrames() {
    if (_framesHooked) return;
    _framesHooked = true;
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      if (_tour != null) _scheduleEvaluate();
    });
  }

  void _scheduleEvaluate() {
    if (_tour == null || _evaluateScheduled) return;
    _evaluateScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _evaluateScheduled = false;
      _evaluate();
    });
  }

  void _evaluate({bool notify = true}) {
    final tour = _tour;
    if (tour == null) return;
    final before = (_index, _rect, _paused);

    var step = tour.steps[_index];
    // Tocou no botão destacado e a tela seguinte apareceu.
    if (step.advance == GuideAdvance.tap &&
        _index + 1 < tour.steps.length &&
        _isVisible(tour.steps[_index + 1].target)) {
      _index++;
      _scrolledFor = null;
      step = tour.steps[_index];
    }

    if (step.target != null && !_isVisible(step.target)) {
      int? found;
      for (var i = _index - 1; i >= 0 && tour.steps[i].chapter == step.chapter; i--) {
        if (_isVisible(tour.steps[i].target)) {
          found = i;
          break;
        }
      }
      if (found == null) {
        for (var i = _index + 1; i < tour.steps.length; i++) {
          if (_isVisible(tour.steps[i].target)) {
            found = i;
            break;
          }
        }
      }
      // Só salta para um alvo que ficou à vista por [jumpConfirmDelay]: na
      // troca de telas, uma tela intermediária pode aparecer por um instante
      // (a do planejamento vazio, antes do passo a passo) e enganar o guia.
      if (found != null && _confirmedJump == found) {
        _index = found;
        _scrolledFor = null;
        step = tour.steps[_index];
        _clearJump();
      } else if (found != null && _pendingJump != found) {
        _pendingJump = found;
        _jumpTimer?.cancel();
        _jumpTimer = Timer(jumpConfirmDelay, () {
          _confirmedJump = _pendingJump;
          _evaluate();
        });
      } else if (found == null) {
        _clearJump();
      }
    } else {
      _clearJump();
    }

    if (step.target == null) {
      _rect = null;
      _paused = false;
    } else {
      final target = _visibleTarget(step.target!);
      if (target == null) {
        _paused = true;
      } else {
        _paused = false;
        _rect = target.visibleRect;
        if (_scrolledFor != _index) {
          _scrolledFor = _index;
          _bringIntoView(target);
        }
      }
    }

    if (_paused) {
      _pausedTimer ??= Timer(pausedHintDelay, () {
        _showPausedHint = true;
        notifyListeners();
      });
    } else {
      _clearPausedTimer();
    }

    if (notify && before != (_index, _rect, _paused)) notifyListeners();
  }

  void _clearJump() {
    _jumpTimer?.cancel();
    _jumpTimer = null;
    _pendingJump = null;
    _confirmedJump = null;
  }

  void _clearPausedTimer() {
    _pausedTimer?.cancel();
    _pausedTimer = null;
    _showPausedHint = false;
  }

  /// Alvo cortado pela borda, pelo teclado ou atrás do balão: rola a lista
  /// até ele ficar no terço de cima.
  void _bringIntoView(_GuideTargetState target) {
    final rect = target.visibleRect;
    if (rect == null) return;
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) return;
    final dpr = view.devicePixelRatio;
    final height = view.physicalSize.height / dpr;
    final top = view.padding.top / dpr;
    final bottom = math.max(view.viewInsets.bottom, view.padding.bottom) / dpr;
    if (rect.top >= top && rect.bottom <= height - bottom - 140) return;
    if (Scrollable.maybeOf(target.context) == null) return;
    Scrollable.ensureVisible(target.context, alignment: 0.2, duration: const Duration(milliseconds: 260));
  }

  @visibleForTesting
  void debugReset() {
    _tour = null;
    _rect = null;
    _paused = false;
    _clearPausedTimer();
    _clearJump();
    _topRoute = null;
  }
}

/// Acompanha a rota do topo, para o aviso de pausa não cobrir um diálogo.
class GuideRouteObserver extends NavigatorObserver {
  void _update() => GuideController.instance._routeChanged(_top);

  Route<dynamic>? _top;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _top = route;
    _update();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _top = previousRoute;
    _update();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route == _top) _top = previousRoute;
    _update();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute == _top) _top = newRoute;
    _update();
  }
}

/// Marca um lugar que o guia pode destacar. Não muda nada no desenho.
class GuideTarget extends StatefulWidget {
  const GuideTarget({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  State<GuideTarget> createState() => _GuideTargetState();
}

class _GuideTargetState extends State<GuideTarget> {
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    GuideController.instance._register(widget.id, this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void didUpdateWidget(GuideTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      GuideController.instance._unregister(oldWidget.id, this);
      GuideController.instance._register(widget.id, this);
    }
  }

  @override
  void dispose() {
    GuideController.instance._unregister(widget.id, this);
    super.dispose();
  }

  /// Onde o alvo está na tela, ou `null` se não está à vista: rota coberta
  /// por outra, ainda entrando ou saindo, ou sem tamanho.
  Rect? get visibleRect {
    if (!mounted) return null;
    final route = _route;
    if (route != null) {
      if (!route.isCurrent) return null;
      if (route.animation != null && route.animation!.status != AnimationStatus.completed) return null;
      if (route.secondaryAnimation != null && route.secondaryAnimation!.status != AnimationStatus.dismissed) {
        return null;
      }
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Fica entre o `MaterialApp` e as telas (`builder`), por cima de tudo.
class GuideHost extends StatelessWidget {
  const GuideHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        ListenableBuilder(
          listenable: GuideController.instance,
          builder: (context, _) => _GuideLayer(controller: GuideController.instance),
        ),
      ],
    );
  }
}

class _GuideLayer extends StatelessWidget {
  const _GuideLayer({required this.controller});

  final GuideController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.active) return const SizedBox.shrink();
    final step = controller.step!;
    final tour = controller.tour!;
    final media = MediaQuery.of(context);
    final spotlight = !controller.paused;
    final hole = step.target == null ? null : controller.targetRect?.inflate(6);
    final (position, total) = controller.chapterProgress;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (spotlight) ...[
          Positioned.fill(
            child: hole == null
                ? const _Barrier(hole: null)
                : TweenAnimationBuilder<Rect?>(
                    tween: RectTween(end: hole),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (context, rect, _) => _Barrier(hole: rect),
                  ),
          ),
          Positioned.fill(
            child: CustomSingleChildLayout(
              delegate: _CardPlacement(
                hole: hole,
                top: media.padding.top + 12,
                bottom: math.max(media.viewInsets.bottom, media.padding.bottom) + 12,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _GuideCard(
                  key: ValueKey(controller.index),
                  chapter: tour.chapters[step.chapter].label,
                  position: position,
                  total: total,
                  step: step,
                  last: controller.isLast,
                  onNext: controller.next,
                  onExit: controller.stop,
                ),
              ),
            ),
          ),
        ] else if (controller.showPausedHint)
          Positioned(
            left: 16,
            right: 16,
            bottom: math.max(media.viewInsets.bottom, media.padding.bottom) + 96,
            child: _PausedPill(hint: tour.chapters[step.chapter].pausedHint, onExit: controller.stop),
          ),
      ],
    );
  }
}

/// Escurecido com o recorte. Toque dentro do recorte atravessa para a tela
/// (o teste de acerto devolve `false` e a pilha passa para o filho de
/// baixo); fora, para aqui.
class _Barrier extends LeafRenderObjectWidget {
  const _Barrier({required this.hole});

  final Rect? hole;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBarrier(hole: hole, ring: context.colors.surface);

  @override
  void updateRenderObject(BuildContext context, _RenderBarrier renderObject) {
    renderObject
      ..hole = hole
      ..ring = context.colors.surface;
  }
}

class _RenderBarrier extends RenderBox {
  _RenderBarrier({Rect? hole, required Color ring}) : _hole = hole, _ring = ring;

  static const _scrim = Color(0xA6000000);
  static const _radius = 14.0;

  Rect? _hole;
  set hole(Rect? value) {
    if (value == _hole) return;
    _hole = value;
    markNeedsPaint();
  }

  Color _ring;
  set ring(Color value) {
    if (value == _ring) return;
    _ring = value;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final hole = _hole;
    if (hole != null && hole.contains(position)) return false;
    return super.hitTest(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(offset & size);
    final hole = _hole;
    RRect? rrect;
    if (hole != null) {
      rrect = RRect.fromRectAndRadius(hole.shift(offset), const Radius.circular(_radius));
      path.addRRect(rrect);
    }
    canvas.drawPath(path, Paint()..color = _scrim);
    if (rrect != null) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _ring.withValues(alpha: 0.9),
      );
    }
  }
}

/// Balão abaixo do recorte se couber, senão acima; sem recorte, no centro.
/// Respeita o teclado aberto.
class _CardPlacement extends SingleChildLayoutDelegate {
  _CardPlacement({required this.hole, required this.top, required this.bottom});

  final Rect? hole;
  final double top;
  final double bottom;

  static const _gap = 14.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = math.min(constraints.maxWidth - 32, 420.0);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: math.max(0, constraints.maxHeight - top - bottom),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (size.width - child.width) / 2;
    final h = hole;
    final maxY = size.height - bottom - child.height;
    if (h == null) return Offset(x, math.max(top, (top + maxY) / 2));
    final below = h.bottom + _gap;
    if (below <= maxY) return Offset(x, below);
    final above = h.top - _gap - child.height;
    if (above >= top) return Offset(x, above);
    // Não cabe em nenhum lado: encosta no lado com mais espaço.
    final spaceBelow = size.height - bottom - h.bottom;
    final spaceAbove = h.top - top;
    return Offset(x, spaceBelow >= spaceAbove ? math.max(top, maxY) : top);
  }

  @override
  bool shouldRelayout(_CardPlacement old) => old.hole != hole || old.top != top || old.bottom != bottom;
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    super.key,
    required this.chapter,
    required this.position,
    required this.total,
    required this.step,
    required this.last,
    required this.onNext,
    required this.onExit,
  });

  final String chapter;
  final int position;
  final int total;
  final GuideStep step;
  final bool last;
  final VoidCallback onNext;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tap = step.advance == GuideAdvance.tap;

    return Material(
      color: colors.surface,
      elevation: 0,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md + 2, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${chapter.toUpperCase()}  ·  $position DE $total',
                style: AppTypography.heroLabel.on(colors.textMuted),
              ),
              const SizedBox(height: 6),
              Text(step.title, style: AppTypography.listRowName.copyWith(fontSize: 16).on(colors.text)),
              const SizedBox(height: 4),
              Text(step.text, style: AppTypography.body.copyWith(fontSize: 13.5, height: 1.45).on(colors.textBody)),
              const SizedBox(height: 8),
              // Os dois lados encolhem: em celular estreito ou com fonte
              // grande, o texto quebra em vez de estourar a linha.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: TextButton(
                      onPressed: onExit,
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                      child: Text('Sair do guia', style: AppTypography.meta.on(colors.textMuted)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (tap)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(LucideIcons.pointer, size: 15, color: colors.text),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Toque no destaque',
                                textAlign: TextAlign.right,
                                style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(colors.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    AppButton(
                      label: last ? 'Concluir' : 'Próximo',
                      icon: last ? LucideIcons.check : LucideIcons.arrowRight,
                      variant: last ? AppButtonVariant.primary : AppButtonVariant.dark,
                      expand: false,
                      height: 42,
                      onPressed: onNext,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PausedPill extends StatelessWidget {
  const _PausedPill({required this.hint, required this.onExit});

  final String hint;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? colors.surfaceAlt : colors.ink;
    final fg = isDark ? colors.text : colors.textOnInk;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        child: Row(
          children: [
            Icon(LucideIcons.lifeBuoy, size: 17, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Guia pausado. $hint',
                style: AppTypography.metaSmall.copyWith(fontWeight: FontWeight.w500).on(fg),
              ),
            ),
            TextButton(
              onPressed: onExit,
              child: Text('Sair', style: AppTypography.meta.copyWith(fontWeight: FontWeight.w600).on(fg)),
            ),
          ],
        ),
      ),
    );
  }
}
