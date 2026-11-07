// Guia do primeiro evento (07/11): destaque por cima das telas de verdade.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/onboarding/guide/first_event_tour.dart';
import 'package:panela_flutter/features/onboarding/guide/guide.dart';
import 'package:panela_flutter/features/onboarding/presentation/tutorial_screen.dart';

const _tour = GuideTour(
  chapters: [GuideChapter(label: 'Teste', pausedHint: 'Volte para a tela inicial.')],
  steps: [
    GuideStep(chapter: 0, target: 'a', advance: GuideAdvance.tap, title: 'Toque em Abrir', text: 'Passo um.'),
    GuideStep(chapter: 0, target: 'b', title: 'Escreva aqui', text: 'Passo dois.'),
    GuideStep(chapter: 0, title: 'Tudo certo', text: 'Fim do guia.'),
  ],
);

class _Home extends StatelessWidget {
  const _Home({required this.onOutside});

  final VoidCallback onOutside;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GuideTarget(
            id: 'a',
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('Segunda')),
                    body: const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: GuideTarget(id: 'b', child: TextField()),
                    ),
                  ),
                ),
              ),
              child: const Text('Abrir'),
            ),
          ),
          const SizedBox(height: 200),
          TextButton(onPressed: onOutside, child: const Text('Fora')),
        ],
      ),
    );
  }
}

Future<void> _pumpApp(WidgetTester tester, {VoidCallback? onOutside}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      navigatorObservers: [GuideRouteObserver()],
      builder: (context, child) => GuideHost(child: child!),
      home: _Home(onOutside: onOutside ?? () {}),
    ),
  );
}

/// Encerra o guia antes de a árvore ser desmontada (senão o guia, ainda
/// ativo, perde o alvo e arma o timer do aviso de pausa).
Future<void> _finish(WidgetTester tester) async {
  GuideController.instance.stop();
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => GuideController.instance.debugReset());
  tearDown(() => GuideController.instance.stop());

  testWidgets('destaca o alvo, avança quando a tela seguinte aparece e termina no Concluir', (tester) async {
    await _pumpApp(tester);
    GuideController.instance.start(_tour);
    await tester.pumpAndSettle();

    expect(find.text('Toque em Abrir'), findsOneWidget);
    expect(find.text('TESTE  ·  1 DE 3'), findsOneWidget);
    expect(find.text('Toque no destaque'), findsOneWidget);
    expect(GuideController.instance.targetRect, isNotNull);

    // O toque dentro do recorte chega no botão de verdade.
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Segunda'), findsOneWidget);
    expect(find.text('Escreva aqui'), findsOneWidget);

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Tudo certo'), findsOneWidget);
    expect(GuideController.instance.targetRect, isNull);

    await tester.tap(find.text('Concluir'));
    await tester.pumpAndSettle();
    expect(GuideController.instance.active, isFalse);
    expect(find.text('Tudo certo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fora do recorte o toque não passa para a tela', (tester) async {
    var outside = 0;
    await _pumpApp(tester, onOutside: () => outside++);
    GuideController.instance.start(_tour);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fora'), warnIfMissed: false);
    await tester.pump();
    expect(outside, 0);

    GuideController.instance.stop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fora'));
    expect(outside, 1);
  });

  testWidgets('voltar uma tela volta ao último passo visível do capítulo', (tester) async {
    await _pumpApp(tester);
    GuideController.instance.start(_tour);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Escreva aqui'), findsOneWidget);

    // A seta da tela fica fora do recorte (bloqueada); o voltar do Android
    // continua funcionando.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // O salto de volta só vale depois de o alvo ficar um instante à vista.
    expect(GuideController.instance.index, 1);
    await tester.pump(GuideController.jumpConfirmDelay + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Toque em Abrir'), findsOneWidget);
    expect(GuideController.instance.index, 0);
    await _finish(tester);
  });

  testWidgets('sem o alvo à vista, pausa e oferece sair', (tester) async {
    await _pumpApp(tester);
    GuideController.instance.start(
      const GuideTour(
        chapters: [GuideChapter(label: 'Teste', pausedHint: 'Abra a panela.')],
        steps: [GuideStep(chapter: 0, target: 'nao-existe', title: 'Some', text: 'x')],
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Some'), findsNothing);
    expect(find.textContaining('Guia pausado'), findsNothing);

    await tester.pump(GuideController.pausedHintDelay + const Duration(milliseconds: 50));
    expect(find.text('Guia pausado. Abra a panela.'), findsOneWidget);

    await tester.tap(find.text('Sair'));
    await tester.pump();
    expect(GuideController.instance.active, isFalse);
  });

  testWidgets('Sair do guia encerra em qualquer passo', (tester) async {
    await _pumpApp(tester);
    GuideController.instance.start(_tour);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair do guia'));
    await tester.pumpAndSettle();
    expect(GuideController.instance.active, isFalse);
  });

  test('todo alvo do guia do primeiro evento existe nas telas', () {
    final ids = <String>{};
    final pattern = RegExp(r"GuideTarget\(\s*(?://[^\n]*\n\s*)*id: '([^']+)'");
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      for (final m in pattern.allMatches(f.readAsStringSync())) {
        ids.add(m.group(1)!);
      }
    }
    // Ids com a etapa no fim (`'create.continue.$step'`) valem para qualquer número.
    final prefixes = ids.where((id) => id.contains(r'$')).map((id) => id.substring(0, id.indexOf(r'$'))).toList();
    bool exists(String target) =>
        ids.contains(target) ||
        prefixes.any((p) => target.startsWith(p) && int.tryParse(target.substring(p.length)) != null);

    final missing = [
      for (final s in firstEventTour.steps)
        if (s.target != null && !exists(s.target!)) s.target!,
    ];
    expect(missing, isEmpty);
    expect(firstEventTour.steps.last.target, isNull, reason: 'o guia termina num balão central com Concluir');
  });

  test('textos do guia sem travessão', () {
    for (final s in firstEventTour.steps) {
      expect('${s.title} ${s.text}'.contains('—'), isFalse, reason: s.title);
    }
  });

  testWidgets('a folha de ajuda devolve o caminho escolhido', (tester) async {
    HelpChoice? choice;
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  choice = await showTutorialOffer(context);
                  done = true;
                },
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo ao Panela!'), findsOneWidget);
    expect(find.text('Agora não'), findsOneWidget);
    await tester.tap(find.text('Criar com o guia'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    expect(choice, HelpChoice.guide);
  });
}
