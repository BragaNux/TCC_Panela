// Consentimento próprio para a IA (LGPD, art. 33, VIII; revisão do TCC,
// 05/11): o app pergunta antes do primeiro envio, grava o aceite e deixa
// retirar no Perfil.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/legal/ai_consent.dart';

class _FakeConsent extends AiConsentRepository {
  _FakeConsent({this.accepted, this.fails = false});

  DateTime? accepted;
  final bool fails;
  int gives = 0;
  int revokes = 0;

  @override
  Future<DateTime?> fetch() async {
    if (fails) throw Exception('sem rede');
    return accepted;
  }

  @override
  Future<DateTime?> give() async {
    gives++;
    return accepted = DateTime(2026, 11, 5);
  }

  @override
  Future<void> revoke() async {
    revokes++;
    accepted = null;
  }
}

Future<bool?> _runEnsure(WidgetTester tester) async {
  bool? result;
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await AiConsent.ensure(context),
            child: const Text('usar IA'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('usar IA'));
  await tester.pumpAndSettle();
  return result;
}

void main() {
  setUp(AiConsent.reset);

  testWidgets('sem consentimento, pergunta antes e grava ao permitir', (tester) async {
    final repo = _FakeConsent();
    AiConsent.repository = repo;
    await _runEnsure(tester);
    expect(find.text('Antes de usar a IA'), findsOneWidget);
    expect(find.textContaining('Estados Unidos'), findsOneWidget, reason: 'diz para onde vão os dados');
    expect(find.textContaining('art. 33'), findsOneWidget);
    await tester.tap(find.text('Permitir e continuar'));
    await tester.pumpAndSettle();
    expect(repo.gives, 1);
    expect(await AiConsent.isGranted(), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Agora não" não grava e não deixa seguir', (tester) async {
    final repo = _FakeConsent();
    AiConsent.repository = repo;
    bool? result;
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await AiConsent.ensure(context),
              child: const Text('usar IA'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('usar IA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(repo.gives, 0);
    expect(await AiConsent.isGranted(), isFalse);
  });

  testWidgets('quem já permitiu não vê a folha de novo', (tester) async {
    AiConsent.repository = _FakeConsent(accepted: DateTime(2026, 11, 1));
    await _runEnsure(tester);
    expect(find.text('Antes de usar a IA'), findsNothing);
  });

  test('sem rede, a categoria automática não chama a IA', () async {
    AiConsent.repository = _FakeConsent(fails: true);
    expect(await AiConsent.isGranted(), isFalse);
  });

  test('retirar a permissão desliga a IA', () async {
    final repo = _FakeConsent(accepted: DateTime(2026, 11, 1));
    AiConsent.repository = repo;
    expect(await AiConsent.isGranted(), isTrue);
    await AiConsent.revoke();
    expect(repo.revokes, 1);
    expect(await AiConsent.isGranted(), isFalse);
  });
}
