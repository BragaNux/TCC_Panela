// "Quanto você deve e pra quem" (T5 do teste de usabilidade, 02/11): dois de
// cinco participantes erraram. Um leu "SUA PARTE R$ 150" no cabeçalho como
// dívida; outro somou o efeito de cada despesa (R$ 100 pra Bruna e R$ 20 pro
// Caio). Agora o cabeçalho mostra o saldo final e o Resumo abre com "Seu
// acerto". Cenário igual ao do teste: Bruna pagou 300, Caio 60, Alex 90.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_header.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_summary_tab.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({required this.balances, required this.transactions});

  final Map<String, double> balances;
  final List<SimplifiedTransaction> transactions;

  @override
  Future<Group> fetchGroup(String groupId) async => Group(
    id: groupId,
    nome: 'Aniversário da Bruna',
    descricao: '',
    creatorId: 'u4',
    finalizado: false,
    criadoEm: DateTime(2026, 11, 1),
  );

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
    GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'alex@example.com', status: 1),
    GroupMember(userId: 'u4', nome: 'Bruna Lima', email: 'bruna@example.com', status: 1),
    GroupMember(userId: 'u2', nome: 'Caio Rocha', email: 'caio@example.com', status: 1),
  ];

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => [
    GroupExpense(
      id: 'e1',
      descricao: 'Bolo e salgados',
      amount: 300,
      date: DateTime(2026, 11, 1),
      payerId: 'u4',
      pagadorNome: 'Bruna Lima',
      participantesCount: 3,
      minhaParte: 100,
    ),
    GroupExpense(
      id: 'e2',
      descricao: 'Refrigerantes',
      amount: 60,
      date: DateTime(2026, 11, 1),
      payerId: 'u2',
      pagadorNome: 'Caio Rocha',
      participantesCount: 3,
      minhaParte: 20,
    ),
    GroupExpense(
      id: 'e3',
      descricao: 'Decoração',
      amount: 90,
      date: DateTime(2026, 11, 2),
      payerId: 'u1',
      pagadorNome: 'Alex Souza',
      participantesCount: 3,
      minhaParte: 30,
    ),
  ];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => balances;

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => transactions;
}

class _EmptyPlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => PlanSnapshot.empty;
}

Future<GroupDetailViewModel> _vm(
  WidgetTester tester, {
  required String me,
  required Map<String, double> balances,
  required List<SimplifiedTransaction> transactions,
}) async {
  final vm = GroupDetailViewModel(
    groupId: 'g1',
    currentUserId: me,
    repository: _FakeGroupRepository(balances: balances, transactions: transactions),
    planRepository: _EmptyPlanRepository(),
  );
  await tester.runAsync(() async {
    for (var i = 0; i < 20 && vm.group == null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  });
  return vm;
}

Future<void> _pump(WidgetTester tester, GroupDetailViewModel vm) async {
  tester.view.physicalSize = const Size(360, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Column(
          children: [
            GroupHeader(viewModel: vm, tabIndex: 0, onTabChanged: (_) {}, onBack: () {}),
            Expanded(
              child: GroupSummaryTab(viewModel: vm, onOpenPlan: () {}),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
}

const _balances = {'u4': 150.0, 'u2': -90.0, 'u1': -60.0};
const _transactions = [
  SimplifiedTransaction(devedorId: 'u2', credorId: 'u4', valor: 90),
  SimplifiedTransaction(devedorId: 'u1', credorId: 'u4', valor: 60),
];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('quem deve vê "VOCÊ DEVE R\$ 60" no topo e "Você deve para Bruna Lima" no Resumo', (tester) async {
    final vm = await _vm(tester, me: 'u1', balances: _balances, transactions: _transactions);
    expect(vm.positionLabel, 'VOCÊ DEVE');
    expect(vm.positionValue, 60);
    expect(vm.myDebts.single.credorId, 'u4');
    expect(vm.myCredits, isEmpty);

    await _pump(tester, vm);
    expect(find.text('VOCÊ DEVE'), findsOneWidget);
    expect(find.text('SUA PARTE'), findsNothing, reason: 'era lido como dívida (R\$ 150)');
    expect(find.text('Seu acerto'), findsOneWidget);
    expect(find.text('Você deve para Bruna Lima'), findsOneWidget);
    expect(find.text('Ver o Pix de Bruna'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quem recebe vê "VOCÊ RECEBE" e quem deve pra ela', (tester) async {
    final vm = await _vm(tester, me: 'u4', balances: _balances, transactions: _transactions);
    expect(vm.positionLabel, 'VOCÊ RECEBE');
    expect(vm.positionValue, 150);

    await _pump(tester, vm);
    expect(find.text('Caio Rocha deve para você'), findsOneWidget);
    expect(find.text('Alex Souza deve para você'), findsOneWidget);
    expect(find.textContaining('Ver o Pix'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saldo zerado diz que está quite', (tester) async {
    final vm = await _vm(tester, me: 'u1', balances: const {'u1': 0, 'u4': 0}, transactions: const []);
    expect(vm.positionLabel, 'VOCÊ ESTÁ QUITE');
    expect(vm.positionValue, 0);

    await _pump(tester, vm);
    expect(find.text('Você está quite nesta panela: não deve nada e ninguém te deve.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
