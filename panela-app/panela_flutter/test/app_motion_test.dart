// Tokens de movimento (AppMotion) e os widgets que os usam: nada passa de
// ~350 ms no caminho principal e tudo para com "reduzir movimento"
// (`MediaQuery.disableAnimations`).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_motion.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/widgets/app_card.dart';
import 'package:panela_flutter/core/widgets/money_text.dart';
import 'package:panela_flutter/core/widgets/motion.dart';
import 'package:panela_flutter/core/widgets/skeleton.dart';

// O `MediaQuery` vai no `builder` (acima do Navigator), como o do sistema:
// assim as rotas também enxergam o "reduzir movimento".
Widget _app(Widget child, {bool reduce = false}) => MaterialApp(
      theme: AppTheme.light(),
      builder: (context, nav) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: nav!,
      ),
      home: Scaffold(body: child),
    );

double _opacityOf(WidgetTester tester, Finder child) {
  final opacities = tester.widgetList<Opacity>(find.ancestor(of: child, matching: find.byType(Opacity)));
  return opacities.fold(1.0, (acc, o) => acc * o.opacity);
}

void main() {
  group('AppMotion tokens', () {
    test('every duration on the main path stays at or under 350 ms', () {
      for (final d in [AppMotion.fast, AppMotion.medium, AppMotion.slow, AppMotion.page, AppMotion.pageReverse]) {
        expect(d.inMilliseconds, lessThanOrEqualTo(350));
      }
      // O item mais atrasado de uma lista escalonada ainda termina em < 400 ms.
      final lastItem = AppMotion.staggerStep * (AppMotion.maxStaggered - 1) + AppMotion.medium;
      expect(lastItem.inMilliseconds, lessThan(400));
      expect(AppMotion.pageReverse, lessThanOrEqualTo(AppMotion.page));
    });

    testWidgets('durationOf respects reduce motion', (tester) async {
      late Duration normal;
      late Duration reduced;
      await tester.pumpWidget(_app(Builder(builder: (c) {
        normal = AppMotion.durationOf(c, AppMotion.slow);
        return const SizedBox();
      })));
      await tester.pumpWidget(_app(Builder(builder: (c) {
        reduced = AppMotion.durationOf(c, AppMotion.slow);
        return const SizedBox();
      }), reduce: true));
      expect(normal, AppMotion.slow);
      expect(reduced, Duration.zero);
    });

    test('the theme routes every MaterialPageRoute through PanelaPageTransitionsBuilder', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        expect(theme.pageTransitionsTheme.builders[TargetPlatform.android], isA<PanelaPageTransitionsBuilder>());
        expect(theme.pageTransitionsTheme.builders[TargetPlatform.iOS], isA<PanelaPageTransitionsBuilder>());
      }
      expect(const PanelaPageTransitionsBuilder().transitionDuration, AppMotion.page);
    });
  });

  group('route transition', () {
    Future<void> pushFrom(WidgetTester tester, {required bool modal, bool reduce = false}) async {
      await tester.pumpWidget(_app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              fullscreenDialog: modal,
              builder: (_) => const Scaffold(body: Center(child: Text('destino'))),
            )),
            child: const Text('abrir'),
          ),
        ),
        reduce: reduce,
      ));
      await tester.tap(find.text('abrir'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
    }

    testWidgets('modal route rises from the bottom', (tester) async {
      await pushFrom(tester, modal: true);
      final y = tester.getTopLeft(find.text('destino')).dy;
      await tester.pumpAndSettle();
      final settled = tester.getTopLeft(find.text('destino')).dy;
      expect(y, greaterThan(settled), reason: 'no meio da transição o conteúdo ainda está mais abaixo');
    });

    testWidgets('pushed route slides in from the right', (tester) async {
      await pushFrom(tester, modal: false);
      final x = tester.getTopLeft(find.text('destino')).dx;
      await tester.pumpAndSettle();
      final settled = tester.getTopLeft(find.text('destino')).dx;
      expect(x, greaterThan(settled));
    });

    testWidgets('with reduce motion the route appears in place on the first frames', (tester) async {
      await pushFrom(tester, modal: true, reduce: true);
      final y = tester.getTopLeft(find.text('destino')).dy;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('destino')).dy, y);
    });
  });

  group('Entrance (staggered list entry)', () {
    Widget list({bool reduce = false}) => _app(
          EntranceGroup(
            child: ListView(children: staggered([for (var i = 0; i < 3; i++) Text('item $i')])),
          ),
          reduce: reduce,
        );

    testWidgets('fades items in on first render and finishes quickly', (tester) async {
      await tester.pumpWidget(list());
      expect(_opacityOf(tester, find.text('item 2')), lessThan(1));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_opacityOf(tester, find.text('item 0')), 1);
      expect(_opacityOf(tester, find.text('item 2')), 1);
    });

    testWidgets('does not animate with reduce motion', (tester) async {
      await tester.pumpWidget(list(reduce: true));
      expect(_opacityOf(tester, find.text('item 2')), 1);
    });

    testWidgets('items mounted after the first render window appear without animation', (tester) async {
      final show = ValueNotifier(false);
      await tester.pumpWidget(_app(
        EntranceGroup(
          child: ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (_, v, _) => Column(children: [if (v) const Entrance(index: 0, child: Text('tarde'))]),
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 1));
      show.value = true;
      await tester.pump();
      expect(_opacityOf(tester, find.text('tarde')), 1);
    });
  });

  testWidgets('FadeIndexedStack keeps page state and fades only the new page', (tester) async {
    final index = ValueNotifier(0);
    await tester.pumpWidget(_app(ValueListenableBuilder<int>(
      valueListenable: index,
      builder: (_, i, _) => FadeIndexedStack(index: i, children: const [_Counter(label: 'a'), _Counter(label: 'b')]),
    )));
    await tester.tap(find.text('a:0'));
    await tester.pump();
    expect(find.text('a:1'), findsOneWidget);

    index.value = 1;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final fade = tester.widget<FadeTransition>(
      find.ancestor(of: find.text('b:0'), matching: find.byType(FadeTransition)).first,
    );
    expect(fade.opacity.value, lessThan(1));
    await tester.pumpAndSettle();

    index.value = 0;
    await tester.pumpAndSettle();
    expect(find.text('a:1'), findsOneWidget, reason: 'a aba anterior manteve o estado');
  });

  group('AnimatedMoneyText', () {
    testWidgets('shows the final value on first build, then counts on change', (tester) async {
      final value = ValueNotifier(0.0);
      await tester.pumpWidget(_app(ValueListenableBuilder<double>(
        valueListenable: value,
        builder: (_, v, _) => AnimatedMoneyText(v, tone: MoneyTone.neutral),
      )));
      expect(find.text('R\$ 0,00'), findsOneWidget);

      value.value = 100;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('R\$ 100,00'), findsNothing, reason: 'ainda contando');
      await tester.pumpAndSettle();
      expect(find.text('R\$ 100,00'), findsOneWidget);
    });

    testWidgets('jumps straight to the new value with reduce motion', (tester) async {
      final value = ValueNotifier(0.0);
      await tester.pumpWidget(_app(
        ValueListenableBuilder<double>(
          valueListenable: value,
          builder: (_, v, _) => AnimatedMoneyText(v, tone: MoneyTone.neutral),
        ),
        reduce: true,
      ));
      value.value = 100;
      await tester.pump();
      await tester.pump();
      expect(find.text('R\$ 100,00'), findsOneWidget);
    });
  });

  group('PressScale', () {
    testWidgets('a tappable card shrinks while pressed and comes back', (tester) async {
      await tester.pumpWidget(_app(Center(child: AppCard(onTap: () {}, child: const Text('cartão')))));
      final gesture = await tester.startGesture(tester.getCenter(find.text('cartão')));
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, AppMotion.pressedScale);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });

    testWidgets('no scaling with reduce motion, and none on a card without onTap', (tester) async {
      await tester.pumpWidget(_app(Center(child: AppCard(onTap: () {}, child: const Text('cartão'))), reduce: true));
      expect(find.byType(AnimatedScale), findsNothing);
      await tester.pumpWidget(_app(const Center(child: AppCard(child: Text('estático')))));
      expect(find.byType(AnimatedScale), findsNothing);
    });
  });

  testWidgets('Skeleton stays still with reduce motion (pumpAndSettle completes)', (tester) async {
    await tester.pumpWidget(_app(const SkeletonList(), reduce: true));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
  });
}

class _Counter extends StatefulWidget {
  const _Counter({required this.label});

  final String label;

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _n = 0;

  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: () => setState(() => _n++), child: Text('${widget.label}:$_n'));
}
