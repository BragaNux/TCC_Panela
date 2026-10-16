// Fechamento da panela (encerrar + relatório): o que cada pessoa vê e o
// fluxo de encerrar com confirmação.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_closing.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';

class _FakeRepo extends GroupRepository {
  _FakeRepo({this.withExpenses = true, this.finalized = false});

  final bool withExpenses;
  bool finalized;
  int finalizeCalls = 0;

  Group _group() => Group(
        id: 'g1',
        nome: 'Aniversário da Bruna',
        descricao: '',
        creatorId: 'u1',
        finalizado: finalized,
        finalizadoEm: finalized ? DateTime.utc(2026, 10, 16, 15) : null,
        criadoEm: DateTime(2026, 10, 10),
      );

  @override
  Future<Group> fetchGroup(String groupId) async => _group();

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
        GroupMember(userId: 'u1', nome: 'Bruna Lima', email: 'b@x', status: 1),
        GroupMember(userId: 'u2', nome: 'Alex Souza', email: 'a@x', status: 1),
      ];

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => withExpenses
      ? [
          GroupExpense(
            id: 'e1',
            descricao: 'Bolo',
            amount: 100,
            date: DateTime(2026, 10, 12),
            payerId: 'u1',
            pagadorNome: 'Bruna Lima',
            participantesCount: 2,
            minhaParte: 50,
          ),
        ]
      : [];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => {'u1': 50, 'u2': -50};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => const [];

  @override
  Future<Group> finalizeGroup(String groupId) async {
    finalizeCalls++;
    finalized = true;
    return _group();
  }
}

class _FakePlanRepo extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => PlanSnapshot.empty;
}

// Dentro de testWidgets o relógio é falso: o carregamento roda no runAsync.
Future<GroupDetailViewModel> _vm(WidgetTester tester, _FakeRepo repo, {String me = 'u1'}) async {
  final vm = GroupDetailViewModel(groupId: 'g1', currentUserId: me, repository: repo, planRepository: _FakePlanRepo());
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  return vm;
}

Future<void> _pump(WidgetTester tester, GroupDetailViewModel vm) async {
  tester.view.physicalSize = const Size(360, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: ListenableBuilder(
        listenable: vm,
        builder: (_, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (vm.isFinalized) GroupClosedCard(viewModel: vm) else GroupCloseSection(viewModel: vm),
          ],
        ),
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  testWidgets('quem criou encerra com confirmação e vê o cartão de encerrada', (tester) async {
    final repo = _FakeRepo();
    final vm = await _vm(tester, repo);
    await _pump(tester, vm);

    expect(tester.takeException(), isNull);
    expect(find.text('Ver relatório'), findsOneWidget);
    await tester.tap(find.text('Encerrar panela'));
    await tester.pumpAndSettle();
    expect(find.text('Encerrar a panela?'), findsOneWidget);
    expect(find.text('Ninguém mais lança nem apaga despesas.'), findsOneWidget);

    // "Agora não" não encerra.
    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(repo.finalizeCalls, 0);

    await tester.tap(find.text('Encerrar panela'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Encerrar panela').last);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pumpAndSettle();

    expect(repo.finalizeCalls, 1);
    expect(find.text('Panela encerrada'), findsOneWidget);
    expect(find.text('Compartilhar relatório'), findsOneWidget);
    expect(find.text('Ver relatório'), findsOneWidget);
    expect(find.text('Você recebe'), findsOneWidget);
  });

  testWidgets('quem não criou não vê "Encerrar" e sabe quem encerra', (tester) async {
    final vm = await _vm(tester, _FakeRepo(), me: 'u2');
    await _pump(tester, vm);

    expect(find.text('Encerrar panela'), findsNothing);
    expect(find.textContaining('Bruna Lima encerra'), findsOneWidget);
    expect(find.text('Ver relatório'), findsOneWidget);
  });

  testWidgets('sem despesa o botão fica desabilitado e diz por quê', (tester) async {
    final vm = await _vm(tester, _FakeRepo(withExpenses: false));
    await _pump(tester, vm);

    expect(find.text('Lance ao menos uma despesa antes de encerrar.'), findsOneWidget);
    await tester.tap(find.text('Encerrar panela'));
    await tester.pumpAndSettle();
    expect(find.text('Encerrar a panela?'), findsNothing);
  });

  testWidgets('encerrada: data, total, sua parte e saldo de quem paga', (tester) async {
    final vm = await _vm(tester, _FakeRepo(finalized: true), me: 'u2');
    await _pump(tester, vm);

    expect(find.text('Panela encerrada'), findsOneWidget);
    expect(find.textContaining('16/10/2026'), findsOneWidget);
    expect(find.text('Você paga'), findsOneWidget);
  });
}
