// Tutorial da primeira entrada e "Primeiros passos" da panela (teste de
// usabilidade, 03/11: erros de ordem e de etapa esquecida no planejamento e na
// chave Pix; P6 pediu um tutorial).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_summary_tab.dart';
import 'package:panela_flutter/features/onboarding/data/onboarding_store.dart';
import 'package:panela_flutter/features/onboarding/presentation/tutorial_screen.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';

class _Repo extends GroupRepository {
  _Repo({required this.withExpense, required this.myPix});

  final bool withExpense;
  final String? myPix;

  @override
  Future<Group> fetchGroup(String groupId) async => Group(
    id: groupId,
    nome: 'Viagem',
    descricao: '',
    creatorId: 'u1',
    finalizado: false,
    criadoEm: DateTime(2026, 11, 3),
  );

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => [
    GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'a@example.com', status: 1, chavePix: myPix),
    const GroupMember(userId: 'u2', nome: 'Caio Rocha', email: 'c@example.com', status: 1),
  ];

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => withExpense
      ? [
          GroupExpense(
            id: 'e1',
            descricao: 'Gasolina',
            amount: 100,
            date: DateTime(2026, 11, 3),
            payerId: 'u1',
            pagadorNome: 'Alex Souza',
            participantesCount: 2,
            minhaParte: 50,
          ),
        ]
      : [];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => withExpense ? {'u1': 50.0, 'u2': -50.0} : {};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async =>
      withExpense ? const [SimplifiedTransaction(devedorId: 'u2', credorId: 'u1', valor: 50)] : const [];
}

class _Plans extends PlanRepository {
  _Plans({required this.budget});

  final double? budget;

  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => budget == null
      ? PlanSnapshot.empty
      : PlanSnapshot(
          plano: PlanInfo(orcamentoTotal: budget, atualizadoEm: DateTime(2026, 11, 3)),
          itens: const [],
          progresso: PlanProgress.empty,
        );
}

Future<GroupDetailViewModel> _vm(WidgetTester tester, {bool expense = true, double? budget, String? pix}) async {
  final vm = GroupDetailViewModel(
    groupId: 'g1',
    currentUserId: 'u1',
    repository: _Repo(withExpense: expense, myPix: pix),
    planRepository: _Plans(budget: budget),
  );
  await tester.runAsync(() async {
    for (var i = 0; i < 20 && vm.group == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  });
  return vm;
}

Future<void> _pump(WidgetTester tester, GroupDetailViewModel vm, {required List<String> taps}) async {
  tester.view.physicalSize = const Size(360, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: GroupSummaryTab(
          viewModel: vm,
          onOpenPlan: () => taps.add('plan'),
          onInvite: () => taps.add('invite'),
          onNewExpense: () => taps.add('expense'),
          onSetPix: () => taps.add('pix'),
        ),
      ),
    ),
  );
  // O cartão lê o "ocultar" do aparelho antes de aparecer.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('marca o que já foi feito e o botão leva à próxima etapa (planejar)', (tester) async {
    final vm = await _vm(tester);
    final taps = <String>[];
    await _pump(tester, vm, taps: taps);

    expect(find.text('Primeiros passos'), findsOneWidget);
    expect(find.text('2 de 4'), findsOneWidget, reason: 'convite e despesa feitos; orçamento e Pix pendentes');
    expect(find.text('Planejar agora'), findsOneWidget);
    expect(
      find.textContaining('Salvar planejamento'),
      findsOneWidget,
      reason: 'a dica da etapa avisa que precisa salvar',
    );

    await tester.tap(find.text('Planejar agora'));
    expect(taps, ['plan']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('com orçamento salvo, a próxima etapa é o Pix', (tester) async {
    final vm = await _vm(tester, budget: 600);
    final taps = <String>[];
    await _pump(tester, vm, taps: taps);
    expect(find.text('3 de 4'), findsOneWidget);
    await tester.tap(find.text('Cadastrar Pix'));
    expect(taps, ['pix']);
  });

  testWidgets('reserva sem orçamento não conta como planejado (caso do P2)', (tester) async {
    final vm = await _vm(tester, expense: false);
    await _pump(tester, vm, taps: []);
    expect(find.text('1 de 4'), findsOneWidget);
  });

  testWidgets('tudo feito: o cartão some', (tester) async {
    final vm = await _vm(tester, budget: 600, pix: 'alex@email.com');
    await _pump(tester, vm, taps: []);
    expect(find.text('Primeiros passos'), findsNothing);
  });

  testWidgets('ocultar some e fica guardado no aparelho', (tester) async {
    final vm = await _vm(tester);
    await _pump(tester, vm, taps: []);
    await tester.tap(find.text('Ocultar os primeiros passos'));
    await tester.pump();
    expect(find.text('Primeiros passos'), findsNothing);
    final hidden = await tester.runAsync(() => const OnboardingStore().firstStepsHidden('u1', 'g1'));
    expect(hidden, isTrue);
  });

  testWidgets('visão geral passa pelas 8 etapas e termina em Começar ou no guia', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const TutorialScreen()));
    expect(find.text('Uma panela pra cada evento'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Pague e receba sem planilha'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Encerre a panela'), findsOneWidget);
    expect(find.text('Começar'), findsOneWidget);
    expect(find.text('Criar meu primeiro evento com o guia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('a oferta do tutorial fica marcada por conta', () async {
    const store = OnboardingStore();
    expect(await store.tutorialOffered('u1'), isFalse);
    await store.markTutorialOffered('u1');
    expect(await store.tutorialOffered('u1'), isTrue);
    expect(await store.tutorialOffered('u2'), isFalse);
  });
}
