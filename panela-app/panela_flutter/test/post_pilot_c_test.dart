// Correções pós-piloto (lote C) — itens da avaliação heurística
// (`imagens/testes_realizados_pela_ia/AVALIACAO_HEURISTICA.md`):
//
// - HE03: validador/normalizador de chave Pix (`core/utils/pix_key.dart`);
// - HE01: excluir despesa na Panela aberta (`GroupDetailViewModel.deleteExpense`);
// - HE12: "grupo" → "panela" nas mensagens de notificação;
// - HE04/HE21: lista única de categorias e inferência pela descrição;
// - M1 (pendência do lote B): refresh silencioso da aba Panelas.

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/core/utils/pix_key.dart';
import 'package:panela_flutter/core/utils/spend_categories.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/groups_list_viewmodel.dart';
import 'package:panela_flutter/features/notifications/presentation/widgets/notification_format.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';

Group _group(String id, {bool finalizado = false}) => Group(
      id: id,
      nome: 'Aniversário da Bruna',
      descricao: '',
      creatorId: 'u1',
      finalizado: finalizado,
      criadoEm: DateTime(2026, 10, 1),
    );

GroupExpense _expense(String id, double amount) => GroupExpense(
      id: id,
      descricao: id == 'e-deco' ? 'Decoração' : 'Bolo e salgados',
      amount: amount,
      date: DateTime(2026, 10, 10),
      payerId: 'u1',
      pagadorNome: 'Alex Souza',
      participantesCount: 3,
    );

/// Repositório em memória: excluir tira a despesa da lista que a próxima
/// carga devolve.
class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({this.finalizado = false, this.deleteFails = false});

  final bool finalizado;
  final bool deleteFails;
  final List<GroupExpense> expenses = [_expense('e-deco', 90), _expense('e-bolo', 180)];
  final List<String> deleted = [];
  int groupFetches = 0;
  bool listFails = false;

  @override
  Future<List<Group>> fetchGroups() async {
    groupFetches++;
    if (listFails) throw const ApiException('sem rede');
    return [_group('g1')];
  }

  @override
  Future<Group> fetchGroup(String groupId) async {
    groupFetches++;
    return _group(groupId, finalizado: finalizado);
  }

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async =>
      const [GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'alex@example.com', status: 1)];

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => List.of(expenses);

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => {};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => [];

  @override
  Future<void> deleteExpense(String expenseId) async {
    if (deleteFails || finalizado) throw const ApiException('Não foi possível remover a despesa');
    deleted.add(expenseId);
    expenses.removeWhere((e) => e.id == expenseId);
  }
}

class _FakePlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => PlanSnapshot.empty;
}

Future<GroupDetailViewModel> _detail(_FakeGroupRepository repo) async {
  final vm = GroupDetailViewModel(
    groupId: 'g1',
    currentUserId: 'u1',
    repository: repo,
    planRepository: _FakePlanRepository(),
  );
  while (vm.status == LoadStatus.loading) {
    await Future<void>.delayed(Duration.zero);
  }
  return vm;
}

void main() {
  group('HE03 — chave Pix', () {
    test('vazio: pode salvar (remove a chave), sem tipo', () {
      final c = checkPixKey('   ');
      expect(c.isEmpty, isTrue);
      expect(c.isValid, isTrue);
      expect(c.detectedLabel, isNull);
    });

    test('e-mail válido vira minúsculo; incompleto bloqueia', () {
      final ok = checkPixKey('  Alex@Email.com ');
      expect(ok.type, PixKeyType.email);
      expect(ok.normalized, 'alex@email.com');
      expect(ok.detectedLabel, 'Detectado: e-mail · alex@email.com');

      final bad = checkPixKey('alex@email');
      expect(bad.isValid, isFalse);
      expect(bad.type, PixKeyType.email);
      expect(bad.error, contains('E-mail incompleto'));
    });

    test('CPF: com ou sem máscara; dígito verificador errado bloqueia', () {
      for (final input in ['529.982.247-25', '52998224725']) {
        final c = checkPixKey(input);
        expect(c.type, PixKeyType.cpf, reason: input);
        expect(c.normalized, '52998224725');
      }
      expect(checkPixKey('52998224725').detectedLabel, 'Detectado: CPF · 529.982.247-25');

      final bad = checkPixKey('529.982.247-26');
      expect(bad.isValid, isFalse);
      expect(bad.type, PixKeyType.cpf);
      expect(bad.error, contains('CPF inválido'));
      expect(checkPixKey('111.111.111-11').isValid, isFalse, reason: 'repetidos passam no cálculo mas não existem');
    });

    test('CNPJ: com ou sem máscara; inválido bloqueia', () {
      final c = checkPixKey('11.222.333/0001-81');
      expect(c.type, PixKeyType.cnpj);
      expect(c.normalized, '11222333000181');
      expect(c.detectedLabel, 'Detectado: CNPJ · 11.222.333/0001-81');
      expect(checkPixKey('11222333000180').isValid, isFalse);
    });

    test('telefone: com/sem +55 e máscara normaliza para +55DDNNNNNNNNN', () {
      for (final input in ['+55 54 99999-8888', '(54) 99999-8888', '5554999998888', '54999998888']) {
        final c = checkPixKey(input);
        expect(c.type, PixKeyType.phone, reason: input);
        expect(c.normalized, '+5554999998888', reason: input);
      }
      expect(checkPixKey('(54) 3333-4444').normalized, '+555433334444', reason: 'fixo, 8 dígitos');
      expect(checkPixKey('+55 54 99999-8888').detectedLabel, 'Detectado: telefone · +55 (54) 99999-8888');

      final bad = checkPixKey('(54) 8999-88');
      expect(bad.isValid, isFalse);
      expect(bad.type, PixKeyType.phone);
      expect(checkPixKey('+55 (04) 99999-8888').isValid, isFalse, reason: 'DDD com zero');
    });

    test('chave aleatória (UUID) com ou sem hífens', () {
      final c = checkPixKey('123E4567E89B12D3A456426614174000');
      expect(c.type, PixKeyType.random);
      expect(c.normalized, '123e4567-e89b-12d3-a456-426614174000');
    });

    test('displayPixKey: chave salva em forma legível; antiga inválida passa como veio', () {
      expect(displayPixKey('+5554999998888'), '+55 (54) 99999-8888');
      expect(displayPixKey('52998224725'), '529.982.247-25');
      expect(displayPixKey('chave velha'), 'chave velha');
    });

    test('texto qualquer bloqueia com motivo', () {
      final c = checkPixKey('abc');
      expect(c.isValid, isFalse);
      expect(c.type, isNull);
      expect(c.error, contains('Não parece uma chave Pix'));
      expect(checkPixKey('12345').isValid, isFalse);
    });
  });

  group('HE01 — excluir despesa', () {
    test('DELETE + recarga silenciosa: despesa some e o total é recalculado', () async {
      final repo = _FakeGroupRepository();
      final vm = await _detail(repo);
      expect(vm.totalNaPanela, 270);
      expect(vm.canDeleteExpenses, isTrue);

      final statuses = <LoadStatus>[];
      vm.addListener(() => statuses.add(vm.status));
      final error = await vm.deleteExpense(vm.expenses.firstWhere((e) => e.id == 'e-deco'));

      expect(error, isNull);
      expect(repo.deleted, ['e-deco']);
      expect(vm.expenses.map((e) => e.id), ['e-bolo']);
      expect(vm.totalNaPanela, 180);
      expect(vm.deletingExpenseId, isNull);
      expect(statuses, isNot(contains(LoadStatus.loading)), reason: 'não volta pro spinner');
    });

    test('erro da API vira mensagem e a lista fica como estava', () async {
      final repo = _FakeGroupRepository(deleteFails: true);
      final vm = await _detail(repo);
      final error = await vm.deleteExpense(vm.expenses.first);
      expect(error, 'Não foi possível excluir a despesa. Tente de novo.');
      expect(vm.expenses, hasLength(2));
      expect(vm.deletingExpenseId, isNull);
    });

    test('panela finalizada: sem exclusão', () async {
      final repo = _FakeGroupRepository(finalizado: true);
      final vm = await _detail(repo);
      expect(vm.canDeleteExpenses, isFalse);
      final error = await vm.deleteExpense(vm.expenses.first);
      expect(error, contains('encerrada'));
    });
  });

  group('M1 — aba Panelas', () {
    test('refresh com dado na tela não volta pra loading e mantém a lista se falhar', () async {
      final repo = _FakeGroupRepository();
      final vm = GroupsListViewModel(repository: repo);
      while (vm.status == LoadStatus.loading) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(vm.groups, hasLength(1));

      final statuses = <LoadStatus>[];
      vm.addListener(() => statuses.add(vm.status));
      await vm.refresh();
      expect(statuses, isNot(contains(LoadStatus.loading)));

      repo.listFails = true;
      await vm.refresh();
      expect(vm.status, LoadStatus.loaded);
      expect(vm.groups, hasLength(1));
    });
  });

  group('HE12 — "grupo" vira "panela" nas notificações', () {
    test('casos do backend', () {
      expect(
        panelaWording("Bruna Lima convidou você para o grupo 'Aniversário'. Aceite ou recuse o convite."),
        "Bruna Lima convidou você para a panela 'Aniversário'. Aceite ou recuse o convite.",
      );
      expect(
        panelaWording("Caio aceitou o convite e entrou no grupo 'Viagem'."),
        "Caio aceitou o convite e entrou na panela 'Viagem'.",
      );
      expect(panelaWording("Grupo 'Praia' foi finalizado"), "Panela 'Praia' foi finalizada");
    });

    test('não mexe no nome da panela entre aspas nem em texto sem "grupo"', () {
      expect(
        panelaWording("Duda entrou no grupo 'Grupo de estudos'."),
        "Duda entrou na panela 'Grupo de estudos'.",
      );
      expect(panelaWording("Nova despesa em 'Churrasco': Gelo"), "Nova despesa em 'Churrasco': Gelo");
    });
  });

  group('HE04/HE21 — categorias', () {
    test('uma lista só, com "Outros" de fallback', () {
      expect(planCategories.map((c) => c.label),
          ['Comida', 'Bebida', 'Mercado', 'Transporte', 'Hospedagem', 'Ingresso', 'Outros']);
      expect(planCategoryFor('xyz').key, 'outros');
    });

    test('inferência pela descrição', () {
      expect(categoryKeyForDescription('Bolo de aniversário'), 'comida');
      expect(categoryKeyForDescription('Cerveja e gelo'), 'bebida');
      expect(categoryKeyForDescription('Supermercado'), 'mercado');
      expect(categoryKeyForDescription('Gasolina'), 'transporte');
      expect(categoryKeyForDescription('Pousada 2 diárias'), 'hospedagem');
      expect(categoryKeyForDescription('Ingressos do show'), 'ingresso');
      expect(categoryKeyForDescription('Decoração'), isNull);
      expect(categoryKeyForDescription(''), isNull);
    });
  });
}
