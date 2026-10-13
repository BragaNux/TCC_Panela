// Cobre o `PanelaLoader` (marca pulsando do bootstrap):
//  1. começa parado em escala 1 / opacidade 1 (igual ao splash nativo, sem
//     "pulo" na troca) e depois pulsa;
//  2. com "reduzir movimento" (`disableAnimations`) fica parado;
//  3. rótulo opcional e semântica de carregamento;
//  4. o `AuthGate` mostra `PanelaSplashScreen` no bootstrap e sai dela pro
//     Login quando não há sessão salva.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/navigation/auth_gate.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/widgets/panela_loader.dart';
import 'package:panela_flutter/features/auth/presentation/screens/login_screen.dart';
import 'package:panela_flutter/features/auth/presentation/viewmodels/auth_viewmodel.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) => MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: Scaffold(body: Center(child: child)),
      ),
    );

double _scaleOf(WidgetTester tester) =>
    tester.widget<ScaleTransition>(find.descendant(
      of: find.byType(PanelaLoader),
      matching: find.byType(ScaleTransition),
    )).scale.value;

double _opacityOf(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.descendant(
      of: find.byType(PanelaLoader),
      matching: find.byType(FadeTransition),
    )).opacity.value;

void main() {
  testWidgets('starts at full size/opacity (matches native splash), then pulses', (tester) async {
    await tester.pumpWidget(_wrap(const PanelaLoader()));

    expect(_scaleOf(tester), 1);
    expect(_opacityOf(tester), 1);

    await tester.pump(PanelaLoader.halfCycle ~/ 2);
    expect(_scaleOf(tester), lessThan(1));
    expect(_opacityOf(tester), lessThan(1));

    // Meia-volta completa: chega no mínimo e volta (repeat reverse).
    await tester.pump(PanelaLoader.halfCycle ~/ 2);
    expect(_scaleOf(tester), closeTo(0.94, 0.001));
    await tester.pump(PanelaLoader.halfCycle);
    expect(_scaleOf(tester), closeTo(1, 0.001));
  });

  testWidgets('stays still with reduced motion', (tester) async {
    await tester.pumpWidget(_wrap(const PanelaLoader(), disableAnimations: true));
    await tester.pump(const Duration(milliseconds: 350));

    expect(_scaleOf(tester), 1);
    expect(_opacityOf(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('shows optional label and announces loading', (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(_wrap(const PanelaLoader(label: 'Carregando grupo...')));
    expect(find.text('Carregando grupo...'), findsOneWidget);
    expect(find.bySemanticsLabel('Carregando grupo...'), findsOneWidget);

    await tester.pumpWidget(_wrap(const PanelaLoader()));
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);

    semantics.dispose();
  });

  testWidgets('AuthGate shows the brand splash while bootstrapping, then fades to Login', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: MaterialApp(theme: AppTheme.light(), home: const AuthGate()),
    ));

    // Primeiro frame: a leitura da sessão ainda não resolveu.
    expect(find.byType(PanelaSplashScreen), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(PanelaSplashScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
