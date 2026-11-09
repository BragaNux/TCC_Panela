// Aba Plano da panela (autor, 09/11): antes o planejamento só abria tocando no
// cartão Orçamento. Ela só busca os dados quando aparece e acompanha a panela.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_header.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_plan_tab.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';
import 'package:panela_flutter/features/planning/presentation/viewmodels/plan_viewmodel.dart';

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({this.finalizado = false});

  final bool finalizado;

  @override
  Future<Group> fetchGroup(String groupId) async => Group(
    id: groupId,
    nome: 'Churrasco',
    descricao: '',
    creatorId: 'u1',
    finalizado: finalizado,
    criadoEm: DateTime(2026, 11, 1),
  );

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
    GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'alex@example.com', status: 1),
  ];

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => [];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => const {};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => const [];
}

final _planned = PlanSnapshot(
  plano: PlanInfo(local: 'Sítio', orcamentoTotal: 500, atualizadoEm: DateTime(2026, 11, 1)),
  itens: const [
    PlanItem(
      id: 'i1',
      descricao: 'Carne',
      categoria: 'comida',
      valorPrevisto: 300,
      valorRealizado: 120,
      despesasVinculadas: 1,
      ordem: 0,
    ),
  ],
  progresso: const PlanProgress(planejadoTotal: 500, realizadoTotal: 120, somaItens: 300, realizadoVinculado: 120, porCategoria: []),
);

/// Como a API de verdade: cada busca da panela traz um objeto novo.
class _FreshPlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async =>
      PlanSnapshot(plano: _planned.plano, itens: _planned.itens, progresso: _planned.progresso);
}

class _FakePlanRepository extends PlanRepository {
  _FakePlanRepository(this.snapshot);

  PlanSnapshot snapshot;
  int fetches = 0;
  bool fail = false;

  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async {
    fetches++;
    if (fail) throw Exception('sem rede');
    return snapshot;
  }
}

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await tester.pump(const Duration(seconds: 2));
}

class _Harness {
  _Harness(PlanSnapshot snapshot, {bool finalizado = false})
    : planRepo = _FakePlanRepository(snapshot),
      groupRepo = _FakeGroupRepository(finalizado: finalizado);

  final _FakePlanRepository planRepo;
  final _FakeGroupRepository groupRepo;
  late final GroupDetailViewModel group = GroupDetailViewModel(
    groupId: 'g1',
    currentUserId: 'u1',
    repository: groupRepo,
    planRepository: _FreshPlanRepository(),
  );
  int created = 0;

  Widget tab({required bool active}) => MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: GroupPlanTab(
        viewModel: group,
        active: active,
        createPlanViewModel: () {
          created++;
          return PlanViewModel(groupId: 'g1', currentUserId: 'u1', planRepository: planRepo, groupRepository: groupRepo);
        },
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('só busca os dados quando a aba aparece', (tester) async {
    final h = _Harness(_planned);
    await tester.pumpWidget(h.tab(active: false));
    await _settle(tester);
    expect(h.created, 0);
    expect(h.planRepo.fetches, 0);

    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);
    expect(h.created, 1);
    expect(h.planRepo.fetches, 1);
  });

  testWidgets('com planejamento, mostra orçamento e reservas e deixa editar', (tester) async {
    tester.view.physicalSize = const Size(600, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = _Harness(_planned);
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Orçamento'), findsOneWidget);
    expect(find.text('Carne'), findsOneWidget);
    expect(find.text('Editar planejamento'), findsOneWidget);
    expect(find.text('Começar planejamento'), findsNothing);
  });

  testWidgets('sem planejamento, convida a começar', (tester) async {
    final h = _Harness(PlanSnapshot.empty);
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);

    expect(find.text('Começar planejamento'), findsOneWidget);
    expect(find.text('Editar planejamento'), findsNothing);
  });

  testWidgets('panela encerrada fica só para consulta', (tester) async {
    tester.view.physicalSize = const Size(600, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final h = _Harness(_planned, finalizado: true);
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);

    expect(find.text('Panela encerrada: o planejamento fica só pra consulta.'), findsOneWidget);
    expect(find.text('Editar planejamento'), findsNothing);
  });

  testWidgets('recarrega ao voltar à aba, sem esqueleto, e guarda os dados se falhar', (tester) async {
    final h = _Harness(_planned);
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);
    await tester.pumpWidget(h.tab(active: false));
    await tester.pump();
    expect(h.planRepo.fetches, 1);

    h.planRepo.fail = true;
    await tester.pumpWidget(h.tab(active: true));
    await tester.pump();
    expect(find.text('Carne'), findsOneWidget, reason: 'continua à vista enquanto recarrega');
    await _settle(tester);

    expect(h.planRepo.fetches, 2);
    expect(h.created, 1);
    expect(find.text('Carne'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('recarrega quando a panela muda, como ao lançar uma despesa', (tester) async {
    final h = _Harness(_planned);
    h.group;
    await _settle(tester);
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);
    expect(h.planRepo.fetches, 1);

    // Sem mudança na panela, redesenhar não busca de novo.
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);
    expect(h.planRepo.fetches, 1);

    await tester.runAsync(() => h.group.refresh());
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);
    expect(h.planRepo.fetches, 2);
  });

  testWidgets('falha na primeira carga mostra como tentar de novo', (tester) async {
    final h = _Harness(_planned);
    h.planRepo.fail = true;
    await tester.pumpWidget(h.tab(active: true));
    await _settle(tester);
    expect(find.text('Tentar de novo'), findsOneWidget);

    h.planRepo.fail = false;
    await tester.tap(find.text('Tentar de novo'));
    await _settle(tester);
    expect(find.text('Carne'), findsOneWidget);
  });

  testWidgets('as quatro abas cabem num celular estreito e com fonte grande', (tester) async {
    final h = _Harness(PlanSnapshot.empty);
    h.group;
    await _settle(tester);

    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tapped = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(size: Size(320, 800), textScaler: TextScaler.linear(1.5)),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: GroupHeader(viewModel: h.group, tabIndex: 2, onTabChanged: tapped.add, onBack: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(tester.takeException(), isNull);
    for (final label in ['Resumo', 'Despesas', 'Plano', 'Pessoas']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Plano'));
    expect(tapped, [2]);
  });
}
