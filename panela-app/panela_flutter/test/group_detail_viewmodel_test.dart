// Correções pós-piloto (lote A) na "Panela aberta" (1b), sem bater na rede:
// - A1: "Entender as contas com IA" (`GET /api/ai/group/{id}/summary`) —
//   só chama a IA quando pedido, sucesso/erro/"gerar de novo";
// - A3: convites pendentes (`status 0`) ficam fora de `members` (saldo e
//   divisão) mas aparecem em `pendingMembers` e no contador do header;
// - 11b: categoria inferida cai em "outros" quando nenhuma palavra casa.

import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/widgets/expense_format.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({required this.members, this.summaries = const []});

  final List<GroupMember> members;

  /// Respostas sucessivas de `fetchAiSummary`.
  final List<String> summaries;
  bool summaryFails = false;
  int summaryCalls = 0;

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
  Future<List<GroupMember>> fetchMembers(String groupId) async => members;

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => [];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => {};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => [];

  @override
  Future<String> fetchAiSummary(String groupId) async {
    summaryCalls++;
    if (summaryFails) throw ApiException('Erro inesperado (500)');
    return summaries[(summaryCalls - 1).clamp(0, summaries.length - 1)];
  }
}

class _FakePlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => PlanSnapshot.empty;
}

const _active = GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'alex@example.com', status: 1);
const _pending = [
  GroupMember(userId: 'u2', nome: 'Caio Mendes', email: 'caio@example.com', status: 0),
  GroupMember(userId: 'u3', nome: 'Duda Reis', email: 'duda@example.com', status: 0),
];

Future<GroupDetailViewModel> _build(_FakeGroupRepository repo) async {
  final vm = GroupDetailViewModel(
    groupId: 'g1',
    currentUserId: 'u1',
    repository: repo,
    planRepository: _FakePlanRepository(),
  );
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return vm;
}

void main() {
  group('convites pendentes (A3)', () {
    test('ficam fora de members mas aparecem em pendingMembers e no contador', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active, ..._pending]));

      expect(vm.status, LoadStatus.loaded);
      expect(vm.members.map((m) => m.userId), ['u1']);
      expect(vm.pendingMembers.map((m) => m.userId), ['u2', 'u3']);
      expect(vm.peopleCountLabel, '1 pessoa · 2 convites pendentes');
    });

    test('sem pendentes o contador só conta ativos', () async {
      final vm = await _build(_FakeGroupRepository(members: [
        _active,
        const GroupMember(userId: 'u4', nome: 'Bruna Lima', email: 'b@example.com', status: 1),
      ]));
      expect(vm.pendingMembers, isEmpty);
      expect(vm.peopleCountLabel, '2 pessoas');
    });

    test('um pendente usa o singular', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active, _pending.first]));
      expect(vm.peopleCountLabel, '1 pessoa · 1 convite pendente');
    });
  });

  group('Entender as contas com IA (A1)', () {
    test('não chama a IA sozinho ao abrir a panela', () async {
      final repo = _FakeGroupRepository(members: [_active], summaries: ['x']);
      final vm = await _build(repo);
      expect(repo.summaryCalls, 0);
      expect(vm.aiSummary, isNull);
    });

    test('sucesso guarda o texto; "gerar de novo" troca', () async {
      final repo = _FakeGroupRepository(
        members: [_active],
        summaries: ['Alex deve R\$ 60 para a Bruna.', 'Tudo certo, ninguém deve nada.'],
      );
      final vm = await _build(repo);

      final future = vm.generateAiSummary();
      expect(vm.aiSummaryLoading, isTrue);
      await future;

      expect(vm.aiSummaryLoading, isFalse);
      expect(vm.aiSummaryError, isNull);
      expect(vm.aiSummary, 'Alex deve R\$ 60 para a Bruna.');

      await vm.generateAiSummary();
      expect(vm.aiSummary, 'Tudo certo, ninguém deve nada.');
      expect(repo.summaryCalls, 2);
    });

    test('erro vira mensagem amigável e mantém o resumo anterior', () async {
      final repo = _FakeGroupRepository(members: [_active], summaries: ['Resumo antigo.']);
      final vm = await _build(repo);
      await vm.generateAiSummary();

      repo.summaryFails = true;
      await vm.generateAiSummary();

      expect(vm.aiSummaryLoading, isFalse);
      expect(vm.aiSummaryError, isNotNull);
      expect(vm.aiSummaryError, isNot(contains('500')));
      expect(vm.aiSummary, 'Resumo antigo.');
    });

    test('texto vazio da API conta como erro', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active], summaries: ['']));
      await vm.generateAiSummary();
      expect(vm.aiSummary, isNull);
      expect(vm.aiSummaryError, isNotNull);
    });
  });

  group('categoria inferida (11b)', () {
    test('sem palavra-chave cai em "outros", não em Mercado', () {
      expect(iconForExpense('Decoracao'), kOtherExpenseIcon);
      expect(iconForExpense('Decoracao'), isNot(LucideIcons.shoppingBasket));
    });

    test('palavras-chave conhecidas continuam funcionando', () {
      expect(iconForExpense('Churrasco'), LucideIcons.utensils);
      expect(iconForExpense('Bolo e salgados'), LucideIcons.utensils);
      expect(iconForExpense('Uber pra volta'), LucideIcons.car);
      expect(iconForExpense('Cerveja e gelo'), LucideIcons.cupSoda);
      expect(iconForExpense('Supermercado'), LucideIcons.shoppingBasket);
    });
  });

  // Bug do autor: R$ 331 com 100% pra ele e 0% pro outro aparecia como
  // "+R$ 165,50" a receber (aproximação por divisão igual).
  group('impacto pessoal com a cota real (minhaParte)', () {
    GroupExpense e({required String payer, double? minha, int n = 2}) => GroupExpense(
          id: 'e1',
          descricao: 'X',
          amount: 331,
          date: DateTime(2026, 10, 14),
          payerId: payer,
          pagadorNome: 'Alguém',
          participantesCount: n,
          minhaParte: minha,
        );

    test('paguei e fiquei com 100%: zero', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active]));
      expect(vm.impactoPessoal(e(payer: 'u1', minha: 331, n: 1)), 0);
    });

    test('paguei e minha parte é 100: recebo o resto', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active]));
      expect(vm.impactoPessoal(e(payer: 'u1', minha: 100)), 231);
    });

    test('outro pagou: devo só a minha parte; sem parte, nada', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active]));
      expect(vm.impactoPessoal(e(payer: 'u9', minha: 31)), -31);
      expect(vm.impactoPessoal(e(payer: 'u9', minha: 0)), 0);
    });

    test('API antiga (sem minhaParte): aproximação por divisão igual', () async {
      final vm = await _build(_FakeGroupRepository(members: [_active]));
      expect(vm.impactoPessoal(e(payer: 'u1')), 165.5);
    });
  });
}
