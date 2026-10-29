// Cobre a lógica da tela Início (1a) sem bater na rede: a agregação das
// "Panelas abertas" (só não finalizadas, 3 mais recentes, membros ativos,
// total/saldo/fatias), o estado vazio, a resolução de `groupId` a partir de
// `groupId`/`grupoNome` (por id; por nome: única, ambígua, inexistente) e o payload do acerto "marcar
// como pago" (`POST /api/expenses` como transferência de valor fixo).

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/core/utils/pix_brcode.dart';
import 'package:panela_flutter/features/dashboard/data/dashboard_models.dart';
import 'package:panela_flutter/features/dashboard/data/dashboard_repository.dart';
import 'package:panela_flutter/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:panela_flutter/features/dashboard/presentation/widgets/dashboard_format.dart';
import 'package:panela_flutter/features/expenses/data/expense_models.dart';
import 'package:panela_flutter/features/expenses/data/expense_repository.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';

const _me = 'u-me';
const _marina = 'u-marina';
const _leo = 'u-leo';

class _FakeDashboardRepository extends DashboardRepository {
  _FakeDashboardRepository({required this.summaries, this.unread = 0, this.unreadFails = false, this.summaryFails = false});

  /// Uma resposta por chamada (a última se repete) — pra simular "a pendência
  /// sumiu depois do acerto".
  final List<BalanceSummary> summaries;
  final int unread;
  final bool unreadFails;
  bool summaryFails;
  int summaryCalls = 0;

  @override
  Future<BalanceSummary> fetchSummary() async {
    if (summaryFails) throw const ApiException('Sem rede');
    final index = summaryCalls.clamp(0, summaries.length - 1);
    summaryCalls++;
    return summaries[index];
  }

  @override
  Future<int> fetchUnreadCount() async {
    if (unreadFails) throw const ApiException('boom');
    return unread;
  }
}

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({
    required this.groups,
    this.members = const {},
    this.expenses = const {},
    this.balances = const {},
    this.failFor = const {},
  });

  final List<Group> groups;
  final Map<String, List<GroupMember>> members;
  final Map<String, List<GroupExpense>> expenses;
  final Map<String, Map<String, double>> balances;
  final Set<String> failFor;
  final List<String> fetchedDetailsFor = [];
  final List<String> deletedExpenses = [];

  @override
  Future<void> deleteExpense(String expenseId) async => deletedExpenses.add(expenseId);

  @override
  Future<List<Group>> fetchGroups() async => groups;

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async {
    fetchedDetailsFor.add(groupId);
    if (failFor.contains(groupId)) throw const ApiException('500');
    return members[groupId] ?? const [];
  }

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async {
    if (failFor.contains(groupId)) throw const ApiException('500');
    return expenses[groupId] ?? const [];
  }

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async {
    if (failFor.contains(groupId)) throw const ApiException('500');
    return balances[groupId] ?? const {};
  }
}

class _FakeExpenseRepository extends ExpenseRepository {
  String? lastGroupId;
  String? lastDescricao;
  double? lastValor;
  String? lastPagadorNome;
  List<ExpenseSplitInput>? lastSplits;
  int calls = 0;
  bool fail = false;

  @override
  Future<String?> createExpense({
    required String groupId,
    required String descricao,
    required double valor,
    required String pagadorNome,
    DateTime? data,
    List<ExpenseSplitInput>? splits,
    String? itemPlanejadoId,
    String? categoria,
  }) async {
    calls++;
    if (fail) throw const ApiException('Não é possível adicionar despesas em grupo finalizado');
    lastGroupId = groupId;
    lastDescricao = descricao;
    lastValor = valor;
    lastPagadorNome = pagadorNome;
    lastSplits = splits;
    return 'exp-acerto-$calls';
  }
}

Group _group(String id, String nome, {bool finalizado = false, required int day}) => Group(
      id: id,
      nome: nome,
      descricao: '',
      creatorId: _me,
      finalizado: finalizado,
      criadoEm: DateTime(2026, 9, day),
    );

GroupMember _member(String userId, {int status = 1}) =>
    GroupMember(userId: userId, nome: userId, email: '$userId@x.com', status: status);

GroupExpense _expense(String id, String payerId, double amount) => GroupExpense(
      id: id,
      descricao: id,
      amount: amount,
      date: DateTime(2026, 9, 1),
      payerId: payerId,
      pagadorNome: payerId,
      participantesCount: 2,
    );

const _pendenciaDevo = Pendencia(
  userId: _marina,
  nome: 'Marina Alcântara',
  chavePix: 'marina@email.com',
  valor: 320,
  direcao: PendenciaDirecao.pagar,
  grupoNome: 'Churrasco',
);

const _pendenciaSemPix = Pendencia(
  userId: _leo,
  nome: 'Leonardo',
  chavePix: null,
  valor: 90,
  direcao: PendenciaDirecao.pagar,
  grupoNome: 'Churrasco',
);

const _pendenciaRecebo = Pendencia(
  userId: _marina,
  nome: 'Marina Alcântara',
  chavePix: null,
  valor: 50,
  direcao: PendenciaDirecao.receber,
  grupoNome: 'Viagem',
);

const _summaryDevo = BalanceSummary(
  saldoLiquido: -360,
  totalDevo: 410,
  totalReceber: 50,
  pendencias: [_pendenciaDevo, _pendenciaSemPix, _pendenciaRecebo],
);

Future<DashboardViewModel> _build({
  List<BalanceSummary>? summaries,
  List<Group>? groups,
  _FakeGroupRepository? groupRepository,
  _FakeDashboardRepository? dashboardRepository,
  _FakeExpenseRepository? expenseRepository,
}) async {
  final vm = DashboardViewModel(
    currentUserId: _me,
    repository: dashboardRepository ?? _FakeDashboardRepository(summaries: summaries ?? [_summaryDevo]),
    groupRepository: groupRepository ?? _FakeGroupRepository(groups: groups ?? [_group('g1', 'Churrasco', day: 1)]),
    expenseRepository: expenseRepository ?? _FakeExpenseRepository(),
    autoLoad: false,
  );
  await vm.load();
  return vm;
}

void main() {
  group('panelas abertas', () {
    test('só não finalizadas, as 3 mais recentes primeiro, com agregados por panela', () async {
      final repo = _FakeGroupRepository(
        groups: [
          _group('old', 'Antiga', day: 1),
          _group('done', 'Encerrada', finalizado: true, day: 20),
          _group('a', 'A', day: 10),
          _group('b', 'B', day: 12),
          _group('c', 'C', day: 11),
        ],
        members: {
          'b': [_member(_me), _member(_marina), _member(_leo, status: 0)],
        },
        expenses: {
          'b': [_expense('e1', _me, 100), _expense('e2', _marina, 40), _expense('e3', _me, 60)],
        },
        balances: {
          'b': {_me: 30, _marina: -30},
          'c': {_me: -100},
        },
      );
      final vm = await _build(groupRepository: repo);

      expect(vm.status, LoadStatus.loaded);
      expect(vm.openGroups.map((g) => g.group.id), ['b', 'c', 'a']);
      expect(repo.fetchedDetailsFor, isNot(contains('done')));
      expect(repo.fetchedDetailsFor, isNot(contains('old')));

      final b = vm.openGroups[0];
      expect(b.activeMemberCount, 2, reason: 'convidado pendente (status 0) não conta como pessoa');
      expect(b.expenseCount, 3);
      expect(b.total, 200);
      expect(b.saldoUsuario, 30);
      expect(b.paidShares, [160, 40]);

      final c = vm.openGroups[1];
      expect(c.saldoUsuario, -100);
      expect(c.paidShares, isEmpty);
      expect(c.total, 0);
    });

    test('falha em uma panela vira cartão zerado, não derruba a tela', () async {
      final repo = _FakeGroupRepository(
        groups: [_group('a', 'A', day: 1), _group('b', 'B', day: 2)],
        balances: {'a': {_me: 12}},
        failFor: {'b'},
      );
      final vm = await _build(groupRepository: repo);

      expect(vm.status, LoadStatus.loaded);
      expect(vm.openGroups.length, 2);
      expect(vm.openGroups.firstWhere((g) => g.group.id == 'b').total, 0);
      expect(vm.openGroups.firstWhere((g) => g.group.id == 'a').saldoUsuario, 12);
    });
  });

  group('estado vazio e frases', () {
    test('sem pendências: "Tudo em dia", contador "nada pendente", sem panelas', () async {
      final vm = await _build(summaries: [BalanceSummary.empty], groups: []);

      expect(vm.hasPendencias, isFalse);
      expect(vm.pendenciasCountLabel, 'Nada pendente');
      expect(vm.saldoPhrase, 'Tudo em dia');
      expect(vm.openGroups, isEmpty);
    });

    test('frase e contador seguem o sinal do saldo', () async {
      final devo = await _build();
      expect(devo.saldoPhrase, 'Você deve mais do que tem a receber');
      expect(devo.pendenciasCountLabel, '3 pendências');

      final recebo = await _build(
        summaries: [
          const BalanceSummary(saldoLiquido: 50, totalDevo: 0, totalReceber: 50, pendencias: [_pendenciaRecebo]),
        ],
      );
      expect(recebo.saldoPhrase, 'Você tem mais a receber do que deve');
      expect(recebo.pendenciasCountLabel, '1 pendência');
    });

    test('sino: contador não lido; falha no contador não derruba a tela', () async {
      final ok = await _build(dashboardRepository: _FakeDashboardRepository(summaries: [_summaryDevo], unread: 7));
      expect(ok.unreadCount, 7);
      expect(ok.hasUnread, isTrue);

      final broken = await _build(
        dashboardRepository: _FakeDashboardRepository(summaries: [_summaryDevo], unreadFails: true),
      );
      expect(broken.status, LoadStatus.loaded);
      expect(broken.hasUnread, isFalse);
    });

    test('erro no resumo: estado de erro com a mensagem da API', () async {
      final vm = await _build(dashboardRepository: _FakeDashboardRepository(summaries: [], summaryFails: true));
      expect(vm.status, LoadStatus.error);
      expect(vm.errorMessage, 'Sem rede');
    });

    test('refresh silencioso que falha mantém o dado já carregado', () async {
      final repo = _FakeDashboardRepository(summaries: [_summaryDevo]);
      final vm = await _build(dashboardRepository: repo);
      expect(vm.status, LoadStatus.loaded);

      repo.summaryFails = true;
      await vm.refresh();

      expect(vm.status, LoadStatus.loaded);
      expect(vm.pendencias.length, 3);
      expect(vm.errorMessage, 'Sem rede');
    });
  });

  group('resolveGroupFor', () {
    const comId = Pendencia(
      userId: _marina,
      nome: 'Marina Alcântara',
      valor: 10,
      direcao: PendenciaDirecao.pagar,
      grupoNome: 'Churrasco',
      groupId: 'g2',
    );

    test('com groupId: acha por id e ignora o nome (mesmo com homônimas abertas)', () async {
      final vm = await _build(groups: [
        _group('g1', 'Churrasco', day: 1),
        _group('g2', 'Outro nome', day: 2),
        _group('g3', 'Churrasco', day: 3),
      ]);
      final r = vm.resolveGroupFor(comId);
      expect(r.status, GroupResolutionStatus.found);
      expect(r.group?.id, 'g2');
    });

    test('com groupId que não está na lista → notFound, sem cair no nome', () async {
      final vm = await _build(groups: [_group('g1', 'Churrasco', day: 1)]);
      expect(vm.resolveGroupFor(comId).status, GroupResolutionStatus.notFound);
    });

    test('nome único entre as panelas abertas → found', () async {
      final vm = await _build(groups: [
        _group('g1', 'Churrasco', day: 1),
        _group('g2', 'Churrasco', finalizado: true, day: 2),
      ]);
      final r = vm.resolveGroupFor(_pendenciaDevo);
      expect(r.status, GroupResolutionStatus.found);
      expect(r.group?.id, 'g1', reason: 'a finalizada com o mesmo nome não entra na disputa');
    });

    test('duas abertas com o mesmo nome → ambiguous', () async {
      final vm = await _build(groups: [
        _group('g1', 'Churrasco', day: 1),
        _group('g2', 'Churrasco', day: 2),
      ]);
      expect(vm.resolveGroupFor(_pendenciaDevo).status, GroupResolutionStatus.ambiguous);
    });

    test('nenhuma aberta com o nome → notFound', () async {
      final vm = await _build(groups: [_group('g9', 'Outra', day: 1)]);
      expect(vm.resolveGroupFor(_pendenciaDevo).status, GroupResolutionStatus.notFound);
    });

    test('Pendencia.fromJson lê groupId quando vem e tolera ausência', () {
      final base = {
        'userId': _marina,
        'nome': 'Marina',
        'chavePix': null,
        'valor': 5,
        'direcao': 'pagar',
        'grupoNome': 'Churrasco',
      };
      expect(Pendencia.fromJson({...base, 'groupId': 'g1'}).groupId, 'g1');
      expect(Pendencia.fromJson(base).groupId, isNull);
    });
  });

  group('pixCodeFor / markCopied', () {
    test('gera BR Code válido com a chave, o nome sem acento e o valor', () async {
      final vm = await _build();
      final code = vm.pixCodeFor(_pendenciaDevo)!;

      expect(isValidPixBrCode(code), isTrue);
      expect(code, contains('marina@email.com'));
      expect(code, contains('5916Marina Alcantara'));
      expect(code, contains('5406320.00'));
    });

    test('sem chave Pix ou quando te devem → null', () async {
      final vm = await _build();
      expect(vm.pixCodeFor(_pendenciaSemPix), isNull);
      expect(vm.pixCodeFor(_pendenciaRecebo), isNull);
    });

    test('markCopied lembra por contraparte e esquece quando a pendência some', () async {
      final repo = _FakeDashboardRepository(summaries: [_summaryDevo, BalanceSummary.empty]);
      final vm = await _build(dashboardRepository: repo);

      vm.markCopied(_pendenciaDevo);
      expect(vm.copiedFor, contains(_pendenciaDevo.key));

      await vm.refresh();
      expect(vm.copiedFor, isEmpty);
    });
  });

  group('markAsPaid', () {
    test('grava a transferência na panela resolvida e recarrega o resumo', () async {
      final expenses = _FakeExpenseRepository();
      final dashboard = _FakeDashboardRepository(summaries: [
        _summaryDevo,
        const BalanceSummary(saldoLiquido: -40, totalDevo: 90, totalReceber: 50, pendencias: [_pendenciaSemPix, _pendenciaRecebo]),
      ]);
      final vm = await _build(dashboardRepository: dashboard, expenseRepository: expenses);
      vm.markCopied(_pendenciaDevo);

      final error = await vm.markAsPaid(_pendenciaDevo, pagadorNome: 'Gabriel Braga');

      expect(error, isNull);
      expect(expenses.calls, 1);
      expect(expenses.lastGroupId, 'g1');
      expect(expenses.lastDescricao, 'Acerto Pix → Marina Alcântara');
      expect(expenses.lastValor, 320);
      expect(expenses.lastPagadorNome, 'Gabriel Braga');
      expect(expenses.lastSplits, hasLength(1));
      expect(expenses.lastSplits!.single.userId, _marina);
      expect(expenses.lastSplits!.single.mode, 'FixedAmount');
      expect(expenses.lastSplits!.single.shareValue, 320);

      expect(dashboard.summaryCalls, 2, reason: 'recarrega depois de gravar');
      expect(vm.pendencias.map((p) => p.key), isNot(contains(_pendenciaDevo.key)));
      expect(vm.pendencias.map((p) => p.key), contains(_pendenciaRecebo.key), reason: 'a mesma pessoa em outra panela continua');
      expect(vm.summary.saldoLiquido, -40);
      expect(vm.copiedFor, isNot(contains(_pendenciaDevo.key)));
      expect(vm.settlingKey, isNull);
    });

    test('panela ambígua: devolve mensagem e não chama a API', () async {
      final expenses = _FakeExpenseRepository();
      final vm = await _build(
        groups: [_group('g1', 'Churrasco', day: 1), _group('g2', 'Churrasco', day: 2)],
        expenseRepository: expenses,
      );

      final error = await vm.markAsPaid(_pendenciaDevo, pagadorNome: 'Eu');

      expect(error, contains('mais de uma panela'));
      expect(expenses.calls, 0);
    });

    test('pendência "receber" não pode ser marcada como paga', () async {
      final expenses = _FakeExpenseRepository();
      final vm = await _build(expenseRepository: expenses);

      final error = await vm.markAsPaid(_pendenciaRecebo, pagadorNome: 'Eu');

      expect(error, isNotNull);
      expect(expenses.calls, 0);
    });

    test('erro da API vira mensagem e mantém a pendência na tela', () async {
      final expenses = _FakeExpenseRepository()..fail = true;
      final vm = await _build(expenseRepository: expenses);

      final error = await vm.markAsPaid(_pendenciaDevo, pagadorNome: 'Eu');

      expect(error, 'Não é possível adicionar despesas em grupo finalizado');
      expect(vm.actionError, error);
      expect(vm.pendencias.map((p) => p.key), contains(_pendenciaDevo.key));
      expect(vm.settlingKey, isNull);
    });
  });

  group('lote C (HE02)', () {
    test('"Já paguei" guarda o id do acerto e "Desfazer" apaga essa despesa', () async {
      final groups = _FakeGroupRepository(groups: [_group('g1', 'Churrasco', day: 1)]);
      final dashboard = _FakeDashboardRepository(summaries: [_summaryDevo]);
      final vm = await _build(groupRepository: groups, dashboardRepository: dashboard);

      expect(await vm.markAsPaid(_pendenciaDevo, pagadorNome: 'Eu'), isNull);
      expect(vm.lastSettlementExpenseId, 'exp-acerto-1');

      final callsBefore = dashboard.summaryCalls;
      expect(await vm.undoLastSettlement(), isNull);
      expect(groups.deletedExpenses, ['exp-acerto-1']);
      expect(dashboard.summaryCalls, callsBefore + 1, reason: 'recarrega depois de desfazer');
      expect(vm.lastSettlementExpenseId, isNull);
      expect(await vm.undoLastSettlement(), isNotNull, reason: 'não desfaz duas vezes');
    });

    test('card do Início conta convites pendentes à parte', () {
      expect(formatGroupMeta(pessoas: 1, despesas: 0), '1 pessoa · 0 despesas');
      expect(formatGroupMeta(pessoas: 1, despesas: 0, pendentes: 2), '1 pessoa · 0 despesas · 2 convites pendentes');
      expect(formatGroupMeta(pessoas: 3, despesas: 1, pendentes: 1), '3 pessoas · 1 despesa · 1 convite pendente');
    });
  });
}
