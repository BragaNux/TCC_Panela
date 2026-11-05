// Fumaça de layout das telas mexidas no lote A pós-piloto, num celular
// estreito (360 de largura): renderiza os widgets novos/alterados com dados
// falsos e falha se algum lançar exceção de layout (overflow, largura
// infinita) — o emulador não está disponível nesta etapa.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/expenses/presentation/widgets/expense_header.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/discard_draft_dialog.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_ai_summary_card.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_header.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/group_people_tab.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';
import 'package:panela_flutter/features/planning/presentation/viewmodels/plan_viewmodel.dart';
import 'package:panela_flutter/features/planning/presentation/widgets/plan_ai_block.dart';
import 'package:panela_flutter/features/planning/presentation/widgets/plan_items_card.dart';
import 'package:panela_flutter/features/legal/ai_consent.dart';

class _FakeGroupRepository extends GroupRepository {
  @override
  Future<Group> fetchGroup(String groupId) async => Group(
        id: groupId,
        nome: 'Viagem de fim de semana',
        descricao: '',
        creatorId: 'u1',
        finalizado: false,
        criadoEm: DateTime(2026, 10, 13),
      );

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
        GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'alex@example.com', status: 1),
        GroupMember(userId: 'u4', nome: 'Bruna Lima', email: 'bruna@example.com', status: 1, chavePix: 'b@x'),
        GroupMember(userId: 'u5', nome: 'Ana Silva', email: 'ana@example.com', status: 1),
        GroupMember(userId: 'u2', nome: 'Caio Mendes', email: 'caio.mendes.com.um.email.longo@example.com', status: 0),
        GroupMember(userId: 'u3', nome: 'Duda Reis', email: 'duda@example.com', status: 0),
      ];

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => [];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => {'u1': -60, 'u4': 60};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => [];

  @override
  Future<String> fetchAiSummary(String groupId) async =>
      'Alex deve R\$ 60 para a Bruna; o resto do grupo já está quite.';
}

class _FakePlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => PlanSnapshot(
        plano: PlanInfo(orcamentoTotal: 600, atualizadoEm: DateTime(2026, 10, 13)),
        itens: const [
          PlanItem(
            id: 'i1',
            descricao: 'Combustível',
            categoria: 'transporte',
            valorPrevisto: 200,
            valorRealizado: 0,
            despesasVinculadas: 0,
            ordem: 0,
          ),
        ],
        progresso: const PlanProgress(
          planejadoTotal: 600,
          somaItens: 200,
          realizadoVinculado: 0,
          realizadoTotal: 0,
          porCategoria: [],
        ),
      );
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)));
}

void main() {
  // A IA exige consentimento próprio desde 05/11 (LGPD, art. 33).
  setUp(() => AiConsent.debugSetGranted(true));
  tearDown(() => AiConsent.debugSetGranted(null));
  testWidgets('header + Pessoas com convites pendentes', (tester) async {
    final vm = GroupDetailViewModel(
      groupId: 'g1',
      currentUserId: 'u1',
      repository: _FakeGroupRepository(),
      planRepository: _FakePlanRepository(),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    await _pump(
      tester,
      Column(
        children: [
          GroupHeader(viewModel: vm, tabIndex: 2, onTabChanged: (_) {}, onBack: () {}),
          Expanded(child: GroupPeopleTab(viewModel: vm)),
        ],
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('3 pessoas · 2 convites pendentes'), findsOneWidget);
    expect(find.text('CONVITE PENDENTE'), findsNWidgets(2));
    expect(find.text('Caio Mendes'), findsOneWidget);
  });

  testWidgets('Entender as contas com IA: gerar abre a folha com o texto', (tester) async {
    final vm = GroupDetailViewModel(
      groupId: 'g1',
      currentUserId: 'u1',
      repository: _FakeGroupRepository(),
      planRepository: _FakePlanRepository(),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    await _pump(tester, ListenableBuilder(listenable: vm, builder: (_, _) => GroupAiSummaryCard(viewModel: vm)));
    expect(find.text('Entender as contas com IA'), findsOneWidget);
    expect(find.text('Gerar resumo'), findsOneWidget);

    await tester.tap(find.text('Gerar resumo'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    // O resumo abre numa folha (não mais dentro do cartão), com as ações.
    expect(tester.takeException(), isNull);
    expect(find.text('Resumo da panela'), findsOneWidget);
    expect(find.textContaining('Alex deve R\$ 60'), findsOneWidget);
    expect(find.text('Gerar de novo'), findsOneWidget);
    expect(find.text('Copiar'), findsOneWidget);
    // Fechando a folha, o cartão oferece "Ver resumo".
    await tester.tap(find.byTooltip('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Ver resumo'), findsOneWidget);
  });

  testWidgets('Nova despesa: "600" no herói fica 600 e mostra "Pago por você"', (tester) async {
    final controller = TextEditingController();
    String? last;
    await _pump(
      tester,
      ExpenseHeader(
        groupName: 'Aniversário da Bruna',
        payerName: 'Alex Souza',
        totalController: controller,
        onTotalChanged: (t) => last = t,
        onClose: () {},
      ),
    );

    await tester.enterText(find.byType(TextField), '600');
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(controller.text, '600');
    expect(last, '600');
    expect(find.text('Pago por você', findRichText: true), findsOneWidget);
    expect(find.text('Ler cupom'), findsOneWidget);
  });

  testWidgets('Planejamento: "ainda não reservado", "Reservar valor" e aviso sem descrição', (tester) async {
    final vm = PlanViewModel(
      groupId: 'g1',
      currentUserId: 'u1',
      groupRepository: _FakeGroupRepository(),
      planRepository: _FakePlanRepository(),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));

    await _pump(
      tester,
      ListView(
        children: [
          PlanItemsCard(viewModel: vm, onAddItem: () {}, onEditItem: (_) {}),
          PlanAiBlock(viewModel: vm, onSuggest: () {}, onAccept: () {}, onEditDescription: () {}),
        ],
      ),
    );

    expect(tester.takeException(), isNull);
    expect(vm.suggestions, isNull);
    expect(find.text('do orçamento ainda sem reserva'), findsOneWidget);
    expect(find.text('Reservar valor'), findsOneWidget);
    expect(find.text('Descrever a panela'), findsOneWidget);
  });

  testWidgets('diálogo de descarte devolve true só em "Descartar"', (tester) async {
    bool? result;
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await confirmDiscardDraft(context, title: 'Descartar a panela?'),
          child: const Text('abrir'),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar a panela?'), findsOneWidget);
    await tester.tap(find.text('Continuar editando'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
  });
}
