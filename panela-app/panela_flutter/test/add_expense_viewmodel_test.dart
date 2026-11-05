// Cobre a lógica de divisão da tela "Nova despesa" (1c) sem bater na rede:
// os 3 modos (Igual, Porcentagem, Valor fixo), a validação de "restante"
// (soma das cotas x valor total) e — o ponto mais importante — que
// `submit()` sempre manda `shareValue` já convertido pra reais, nunca a
// porcentagem crua (ver `ExpenseService.CriarAsync` no backend: `mode` é só
// um rótulo, `shareValue` é usado cru no cálculo de saldo).
//
// RF03: também cobre o vínculo opcional com um envelope do planejamento
// (`itemPlanejadoId` no payload, com e sem item escolhido).

import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/features/expenses/data/expense_models.dart';
import 'package:panela_flutter/features/expenses/data/expense_repository.dart';
import 'package:panela_flutter/features/expenses/presentation/viewmodels/add_expense_viewmodel.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';
import 'package:panela_flutter/features/legal/ai_consent.dart';

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository(this._members);
  final List<GroupMember> _members;

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => _members;
}

class _FakeExpenseRepository extends ExpenseRepository {
  List<ExpenseSplitInput>? lastSplits;
  double? lastValor;
  String? lastItemPlanejadoId;
  String? lastCategoria;
  int calls = 0;

  /// Resposta da IA de categoria; `null` = IA fora (lança).
  ExpenseCategoryGuess? guess;
  final guessedFor = <String>[];

  @override
  Future<ExpenseCategoryGuess> guessCategory({required String groupId, required String descricao}) async {
    guessedFor.add(descricao);
    final g = guess;
    if (g == null) throw ApiException('IA indisponível', statusCode: 503);
    return g;
  }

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
    lastValor = valor;
    lastSplits = splits;
    lastItemPlanejadoId = itemPlanejadoId;
    lastCategoria = categoria;
    return 'exp-$calls';
  }
}

class _FakePlanRepository extends PlanRepository {
  _FakePlanRepository(this._items, {this.failWith});
  final List<PlanItem> _items;
  final String? failWith;

  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async {
    if (failWith != null) throw ApiException(failWith!);
    return PlanSnapshot(itens: _items, progresso: PlanProgress.empty);
  }

  PlanItemInput? lastCreated;

  @override
  Future<PlanItem> createItem(String groupId, PlanItemInput input) async {
    lastCreated = input;
    return PlanItem(
      id: 'item-novo',
      descricao: input.descricao,
      categoria: input.categoria,
      valorPrevisto: input.valorPrevisto,
      valorRealizado: 0,
      despesasVinculadas: 0,
      ordem: 9,
    );
  }
}

const _members = [
  GroupMember(userId: 'u1', nome: 'Você', email: 'voce@example.com', status: 1),
  GroupMember(userId: 'u2', nome: 'Marina', email: 'marina@example.com', status: 1),
  GroupMember(userId: 'u3', nome: 'Gabriel', email: 'gabriel@example.com', status: 1),
];

const _planItems = [
  PlanItem(
    id: 'item-carne',
    descricao: 'Carne',
    categoria: 'comida',
    valorPrevisto: 400,
    valorRealizado: 0,
    despesasVinculadas: 0,
    ordem: 0,
  ),
  PlanItem(
    id: 'item-bebida',
    descricao: 'Bebidas',
    categoria: 'bebida',
    valorPrevisto: 300,
    valorRealizado: 120,
    despesasVinculadas: 1,
    ordem: 1,
  ),
];

Future<AddExpenseViewModel> _buildViewModel({
  List<GroupMember> members = _members,
  _FakeExpenseRepository? expenseRepository,
  List<PlanItem> planItems = const [],
  String? planFailWith,
}) async {
  final vm = AddExpenseViewModel(
    groupId: 'g1',
    currentUserId: 'u1',
    currentUserName: 'Você',
    groupRepository: _FakeGroupRepository(members),
    expenseRepository: expenseRepository ?? _FakeExpenseRepository(),
    planRepository: _FakePlanRepository(planItems, failWith: planFailWith),
  );
  // load() já roda no construtor; espera resolver.
  await Future<void>.delayed(Duration.zero);
  return vm;
}

void main() {
  // A IA exige consentimento próprio desde 05/11 (LGPD, art. 33).
  setUp(() => AiConsent.debugSetGranted(true));
  tearDown(() => AiConsent.debugSetGranted(null));
  group('modo Igual', () {
    test('divide o total em centavos exatos entre 3 membros (R\$100 / 3)', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(100);
      vm.setDescricao('Churrasco');

      final shares = _members.map((m) => vm.equalShareFor(m.userId)).toList();
      expect(shares, [33.34, 33.33, 33.33]);
      expect(shares.reduce((a, b) => a + b), 100.0);
      expect(vm.canSubmit, isTrue);
    });

    test('fecha sempre, mesmo sem nenhum membro tocar em nada', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(42.5);
      vm.setDescricao('Gelo');

      expect(vm.closes, isTrue);
      expect(vm.restante.tone, RestanteTone.receber);
    });
  });

  group('modo Porcentagem', () {
    test('não fecha enquanto a soma das porcentagens não bate 100%', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(300);
      vm.setDescricao('Bebidas');
      vm.setMode(SplitMode.porcentagem);

      vm.setPercentShare('u1', 50);
      vm.setPercentShare('u2', 30);
      // u3 continua no default (100/3 ≈ 33.33%) — soma passa de 100%.
      expect(vm.closes, isFalse);
      expect(vm.canSubmit, isFalse);
      expect(vm.restante.tone, RestanteTone.pagar);

      vm.setPercentShare('u3', 20);
      expect(vm.closes, isTrue);
      expect(vm.canSubmit, isTrue);
    });

    test('submit() converte porcentagem para reais no shareValue', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      vm.setTotalValue(300);
      vm.setDescricao('Bebidas');
      vm.setMode(SplitMode.porcentagem);
      vm.setPercentShare('u1', 50);
      vm.setPercentShare('u2', 30);
      vm.setPercentShare('u3', 20);

      final ok = await vm.submit();

      expect(ok, isTrue);
      expect(fakeRepo.lastValor, 300);
      final splits = fakeRepo.lastSplits!;
      expect(splits.length, 3);
      expect(splits.firstWhere((s) => s.userId == 'u1').shareValue, 150.0);
      expect(splits.firstWhere((s) => s.userId == 'u2').shareValue, 90.0);
      expect(splits.firstWhere((s) => s.userId == 'u3').shareValue, 60.0);
      // A soma enviada bate exatamente com o total, nunca a % crua.
      final sum = splits.fold(0.0, (sum, s) => sum + s.shareValue);
      expect(sum, 300.0);
      for (final s in splits) {
        expect(s.mode, 'Percentage');
      }
    });
  });

  group('modo Valor fixo', () {
    test('restante mostra quanto falta atribuir', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(420);
      vm.setDescricao('Carne');
      vm.setMode(SplitMode.valorFixo);

      // Ninguém tocou ainda: default é a divisão igual (fecha).
      expect(vm.closes, isTrue);

      vm.setFixedShare('u1', 500);
      expect(vm.closes, isFalse);
      expect(vm.restante.tone, RestanteTone.pagar);
      expect(vm.restante.label, contains('R\$'));
    });

    test('submit() reconcilia centavos de arredondamento no total enviado', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      vm.setTotalValue(100);
      vm.setDescricao('Mercado');
      vm.setMode(SplitMode.valorFixo);
      vm.setFixedShare('u1', 33.33);
      vm.setFixedShare('u2', 33.33);
      vm.setFixedShare('u3', 33.34);

      await vm.submit();

      final sum = fakeRepo.lastSplits!.fold(0.0, (sum, s) => sum + s.shareValue);
      expect(sum, 100.0);
    });
  });

  test('canSubmit exige descrição preenchida', () async {
    final vm = await _buildViewModel();
    vm.setTotalValue(50);
    expect(vm.canSubmit, isFalse);
    vm.setDescricao('Gelo');
    expect(vm.canSubmit, isTrue);
  });

  group('envelope do planejamento (RF03)', () {
    test('Nova reserva criada daqui já fica marcada na despesa', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo, planItems: _planItems);
      vm.setTotalValue(180);
      vm.setDescricao('Pousada');

      final error = await vm.createPlanItem(
        const PlanItemInput(descricao: 'Pousada', categoria: 'hospedagem', valorPrevisto: 180),
      );
      expect(error, isNull);
      expect(vm.planItems.last.id, 'item-novo');
      expect(vm.selectedItemId, 'item-novo');
      expect(vm.activeCategory, 'hospedagem');

      await vm.submit();
      expect(fakeRepo.lastItemPlanejadoId, 'item-novo');
    });

    test('sem itens planejados a seção não existe e o payload vai sem itemPlanejadoId', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      expect(vm.hasPlanItems, isFalse);

      vm.setTotalValue(50);
      vm.setDescricao('Gelo');
      await vm.submit();

      expect(fakeRepo.calls, 1);
      expect(fakeRepo.lastItemPlanejadoId, isNull);
    });

    test('com envelope escolhido, submit() manda o itemPlanejadoId', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo, planItems: _planItems);
      expect(vm.hasPlanItems, isTrue);
      expect(vm.planItems.length, 2);

      vm.selectItem('item-carne');
      expect(vm.selectedItem?.descricao, 'Carne');

      vm.setTotalValue(380);
      vm.setDescricao('Carne');
      final ok = await vm.submit();

      expect(ok, isTrue);
      expect(fakeRepo.lastItemPlanejadoId, 'item-carne');
    });

    test('tocar o chip ativo desmarca (vínculo é opcional)', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo, planItems: _planItems);

      vm.selectItem('item-bebida');
      expect(vm.selectedItemId, 'item-bebida');
      vm.selectItem('item-bebida');
      expect(vm.selectedItemId, isNull);
      expect(vm.selectedItem, isNull);

      vm.setTotalValue(10);
      vm.setDescricao('Gelo');
      await vm.submit();
      expect(fakeRepo.lastItemPlanejadoId, isNull);
    });

    test('falha ao buscar o plano não bloqueia a tela (só esconde a seção)', () async {
      final vm = await _buildViewModel(planFailWith: 'Sem rede');
      expect(vm.errorMessage, isNull);
      expect(vm.members.length, 3);
      expect(vm.hasPlanItems, isFalse);
    });
  });

  // M3 do piloto: "fecha em R$ 0,00" era igual com valor zero e com a
  // divisão fechada.
  group('texto do restante', () {
    test('sem valor: neutro e vazio', () async {
      final vm = await _buildViewModel();
      expect(vm.restante.tone, RestanteTone.neutral);
      expect(vm.restante.label, isEmpty);
    });

    test('divisão fecha: "dividido certinho" em verde', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(90);
      expect(vm.restante.tone, RestanteTone.receber);
      expect(vm.restante.label, 'Dividido certinho');
    });

    test('falta atribuir: "faltam R\$ X" em pagar', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(90);
      vm.setMode(SplitMode.valorFixo);
      vm.setFixedShare('u1', 10);
      // u2/u3 continuam no default (30 + 30): 70 de 90.
      expect(vm.restante.tone, RestanteTone.pagar);
      expect(vm.restante.label, startsWith('Faltam'));
      expect(vm.restante.label, contains('20,00'));
    });

    test('passou do total: "passou R\$ X" em pagar', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(90);
      vm.setMode(SplitMode.valorFixo);
      vm.setFixedShare('u1', 50);
      expect(vm.restante.tone, RestanteTone.pagar);
      expect(vm.restante.label, startsWith('Passou'));
      expect(vm.restante.label, contains('20,00'));
    });

    test('porcentagem mostra a diferença em pontos percentuais', () async {
      final vm = await _buildViewModel();
      vm.setTotalValue(300);
      vm.setMode(SplitMode.porcentagem);
      vm.setPercentShare('u1', 50);
      vm.setPercentShare('u2', 30);
      vm.setPercentShare('u3', 10);
      expect(vm.restante.label, 'Faltam 10%');
      vm.setPercentShare('u3', 30);
      expect(vm.restante.label, 'Passou 10%');
    });
  });

  group('hasUnsavedInput (M6)', () {
    test('só fica true com valor ou descrição', () async {
      final vm = await _buildViewModel();
      expect(vm.hasUnsavedInput, isFalse);
      vm.setDescricao('  ');
      expect(vm.hasUnsavedInput, isFalse);
      vm.setDescricao('Decoração');
      expect(vm.hasUnsavedInput, isTrue);
      vm.setDescricao('');
      vm.setTotalValue(600);
      expect(vm.hasUnsavedInput, isTrue);
    });
  });

  group('lote C (HE04/HE11)', () {
    test('disabledReason explica por que Salvar está desabilitado, na ordem dos campos', () async {
      final vm = await _buildViewModel();
      expect(vm.disabledReason, 'Informe o valor');
      vm.setTotalValue(90);
      expect(vm.disabledReason, 'Escreva uma descrição');
      vm.setDescricao('Decoração');
      expect(vm.disabledReason, isNull);
      expect(vm.canSubmit, isTrue);
      vm.setMode(SplitMode.valorFixo);
      vm.setFixedShare('u1', 10);
      expect(vm.closes, isFalse);
      expect(vm.disabledReason, 'A divisão ainda não fecha');
    });

    test('categoria: escolhida > envelope vinculado > inferida da descrição', () async {
      final vm = await _buildViewModel(planItems: _planItems);
      expect(vm.activeCategory, isNull);
      vm.setDescricao('Uber pra volta');
      expect(vm.activeCategory, 'transporte');
      vm.selectItem('item-bebida');
      expect(vm.activeCategory, 'bebida', reason: 'o envelope sugere a categoria');
      vm.chooseCategory('hospedagem');
      expect(vm.activeCategory, 'hospedagem');
      vm.chooseCategory('hospedagem');
      expect(vm.activeCategory, 'bebida', reason: 'tocar de novo desmarca');
    });
  });

  // Ideia do Pierre: a reserva e a categoria vêm sozinhas da descrição.
  group('reserva e categoria automáticas', () {
    const fuelItems = [
      PlanItem(
        id: 'item-comb',
        descricao: 'Combustível da viagem',
        categoria: 'transporte',
        valorPrevisto: 200,
        valorRealizado: 0,
        despesasVinculadas: 0,
        ordem: 0,
      ),
      PlanItem(
        id: 'item-hotel',
        descricao: 'Pousada',
        categoria: 'hospedagem',
        valorPrevisto: 600,
        valorRealizado: 0,
        despesasVinculadas: 0,
        ordem: 1,
      ),
    ];

    test('palavra do nome da reserva marca a reserva, e a categoria vai no submit', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo, planItems: _planItems);
      vm.setTotalValue(80);
      vm.setDescricao('Bebida gelada');
      expect(vm.selectedItemId, 'item-bebida');
      expect(vm.itemAutoPick, AutoPick.description);

      await vm.submit();
      expect(fakeRepo.lastItemPlanejadoId, 'item-bebida');
      expect(fakeRepo.lastCategoria, 'bebida');
    });

    test('descrição que deixa de casar desmarca o que era automático', () async {
      final vm = await _buildViewModel(planItems: _planItems);
      vm.setDescricao('Carne');
      expect(vm.selectedItemId, 'item-carne');
      vm.setDescricao('Decoração');
      expect(vm.selectedItemId, isNull);
      expect(vm.itemAutoPick, isNull);
    });

    test('depois de tocar num chip a descrição não troca mais a reserva', () async {
      final vm = await _buildViewModel(planItems: _planItems);
      vm.selectItem('item-carne');
      vm.setDescricao('Bebidas');
      expect(vm.selectedItemId, 'item-carne');
      expect(vm.itemAutoPick, isNull);
    });

    test('sem casar pela palavra, a IA escolhe reserva e categoria', () async {
      final fakeRepo = _FakeExpenseRepository()
        ..guess = const ExpenseCategoryGuess(categoria: 'transporte', itemPlanejadoId: 'item-comb');
      final vm = await _buildViewModel(expenseRepository: fakeRepo, planItems: fuelItems);
      vm.setDescricao('Posto Shell');
      expect(vm.selectedItemId, isNull);
      await Future<void>.delayed(AddExpenseViewModel.aiDebounce + const Duration(milliseconds: 50));

      expect(fakeRepo.guessedFor, ['Posto Shell']);
      expect(vm.selectedItemId, 'item-comb');
      expect(vm.itemAutoPick, AutoPick.ai);
      expect(vm.activeCategory, 'transporte');
    });

    test('sem reservas, só a categoria da IA (com aviso) e "outros" é ignorado', () async {
      final fakeRepo = _FakeExpenseRepository()..guess = const ExpenseCategoryGuess(categoria: 'comida');
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      vm.setDescricao('Pedido no app');
      await Future<void>.delayed(AddExpenseViewModel.aiDebounce + const Duration(milliseconds: 50));
      expect(vm.activeCategory, 'comida');
      expect(vm.categoryFromAi, isTrue);

      // Mudou a descrição: o palpite antigo não vale mais.
      vm.setDescricao('Pedido no app 2');
      expect(vm.categoryFromAi, isFalse);
      fakeRepo.guess = const ExpenseCategoryGuess(categoria: 'outros');
      await Future<void>.delayed(AddExpenseViewModel.aiDebounce + const Duration(milliseconds: 50));
      expect(vm.activeCategory, isNull);
    });

    test('palavra-chave conhecida não chama a IA; IA fora não quebra nada', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      vm.setDescricao('Uber pra volta');
      await Future<void>.delayed(AddExpenseViewModel.aiDebounce + const Duration(milliseconds: 50));
      expect(fakeRepo.guessedFor, isEmpty);
      expect(vm.activeCategory, 'transporte');

      vm.setDescricao('Presente');
      await Future<void>.delayed(AddExpenseViewModel.aiDebounce + const Duration(milliseconds: 50));
      expect(fakeRepo.guessedFor, ['Presente']);
      expect(vm.activeCategory, isNull);
    });
  });

  group('cotas zeradas e despesa só sua', () {
    test('porcentagem 100/0/0: só quem ficou com valor vai no payload', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      vm.setTotalValue(331);
      vm.setDescricao('X');
      vm.setMode(SplitMode.porcentagem);
      vm.setPercentShare('u1', 100);
      vm.setPercentShare('u2', 0);
      vm.setPercentShare('u3', 0);
      await vm.submit();

      expect(fakeRepo.lastSplits!.map((s) => s.userId), ['u1']);
      expect(fakeRepo.lastSplits!.single.shareValue, 331);
    });

    test('"Dividir com a panela" desligado: valor inteiro pra você, sem precisar fechar a divisão', () async {
      final fakeRepo = _FakeExpenseRepository();
      final vm = await _buildViewModel(expenseRepository: fakeRepo);
      vm.setTotalValue(80);
      vm.setDescricao('Remédio');
      vm.setMode(SplitMode.valorFixo);
      vm.setFixedShare('u2', 10); // divisão que não fecha: não importa mais
      vm.setSplitWithGroup(false);

      expect(vm.canSubmit, isTrue);
      expect(vm.restante.label, 'Só você');
      await vm.submit();
      expect(fakeRepo.lastSplits!.map((s) => s.userId), ['u1']);
      expect(fakeRepo.lastSplits!.single.shareValue, 80);
    });
  });
}
