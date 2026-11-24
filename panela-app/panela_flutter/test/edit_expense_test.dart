// Editar despesa (pedido da banca: CRUD completo). A "Nova despesa" (1c)
// abre em modo edição com o id da despesa. Cobre, sem rede:
// - repositório: `GET /api/expenses/{id}` (parse dos splits) e
//   `PUT /api/expenses/{id}` (corpo e erro 400 com `{ message }`);
// - viewmodel: preencher os campos e reconstruir a divisão a partir dos
//   splits em cada modo, salvar com o corpo certo, erro do backend, acerto
//   bloqueado;
// - tela: título "Editar despesa", "Salvar alterações", mensagem de erro do
//   backend e acerto sem formulário;
// - detalhe da despesa: "Editar" só com a panela aberta e fora de acerto;
// - notificação `expense_updated`.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/widgets/date_parts_field.dart';
import 'package:panela_flutter/features/auth/data/auth_models.dart';
import 'package:panela_flutter/features/auth/data/token_storage.dart';
import 'package:panela_flutter/features/expenses/data/expense_models.dart';
import 'package:panela_flutter/features/expenses/data/expense_repository.dart';
import 'package:panela_flutter/features/expenses/presentation/screens/add_expense_screen.dart';
import 'package:panela_flutter/features/expenses/presentation/viewmodels/add_expense_viewmodel.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/group_detail_viewmodel.dart';
import 'package:panela_flutter/features/notifications/data/notification_models.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';
import 'package:panela_flutter/features/legal/ai_consent.dart';

const _members = [
  GroupMember(userId: 'u1', nome: 'Você', email: 'voce@example.com', status: 1),
  GroupMember(userId: 'u2', nome: 'Marina Costa', email: 'marina@example.com', status: 1),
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
];

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository(this._members);
  final List<GroupMember> _members;

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => _members;
}

class _FakePlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => PlanSnapshot(itens: _planItems, progresso: PlanProgress.empty);
}

class _UpdateCall {
  _UpdateCall(this.expenseId, this.descricao, this.valor, this.data, this.splits, this.itemPlanejadoId, this.categoria);
  final String expenseId;
  final String descricao;
  final double valor;
  final DateTime? data;
  final List<ExpenseSplitInput> splits;
  final String? itemPlanejadoId;
  final String? categoria;
}

class _FakeExpenseRepository extends ExpenseRepository {
  _FakeExpenseRepository(this.detail, {this.updateError});

  final ExpenseDetail detail;

  /// Mensagem de um 400 do backend no PUT; `null` = salva.
  final String? updateError;
  final updates = <_UpdateCall>[];
  int creates = 0;

  @override
  Future<ExpenseDetail> fetchExpense(String expenseId) async => detail;

  @override
  Future<void> updateExpense({
    required String expenseId,
    required String descricao,
    required double valor,
    DateTime? data,
    required List<ExpenseSplitInput> splits,
    String? itemPlanejadoId,
    String? categoria,
  }) async {
    updates.add(_UpdateCall(expenseId, descricao, valor, data, splits, itemPlanejadoId, categoria));
    final error = updateError;
    if (error != null) throw ApiException(error, statusCode: 400);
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
    creates++;
    return 'novo';
  }

  @override
  Future<ExpenseCategoryGuess> guessCategory({required String groupId, required String descricao}) async =>
      const ExpenseCategoryGuess();
}

ExpenseDetail _detail({
  double amount = 90,
  List<ExpenseSplitInput>? splits,
  String payerId = 'u1',
  String pagadorNome = 'Você',
  String descricao = 'Carne do churrasco',
  bool ehAcerto = false,
}) =>
    ExpenseDetail(
      id: 'e1',
      groupId: 'g1',
      descricao: descricao,
      amount: amount,
      date: DateTime(2026, 11, 20, 19, 30),
      payerId: payerId,
      pagadorNome: pagadorNome,
      itemPlanejadoId: 'item-carne',
      categoria: 'comida',
      ehAcerto: ehAcerto,
      splits: splits ??
          const [
            ExpenseSplitInput(userId: 'u1', mode: 'Equal', shareValue: 30),
            ExpenseSplitInput(userId: 'u2', mode: 'Equal', shareValue: 30),
            ExpenseSplitInput(userId: 'u3', mode: 'Equal', shareValue: 30),
          ],
    );

AddExpenseViewModel _newViewModel(_FakeExpenseRepository repo, {List<GroupMember> members = _members}) =>
    AddExpenseViewModel(
      groupId: 'g1',
      currentUserId: 'u1',
      currentUserName: 'Você',
      expenseId: 'e1',
      expenseRepository: repo,
      groupRepository: _FakeGroupRepository(members),
      planRepository: _FakePlanRepository(),
      clock: () => DateTime(2026, 11, 24, 10),
    );

Future<AddExpenseViewModel> _buildViewModel(_FakeExpenseRepository repo, {List<GroupMember> members = _members}) async {
  final vm = _newViewModel(repo, members: members);
  await Future<void>.delayed(Duration.zero);
  return vm;
}

Map<String, int> _cents(List<ExpenseSplitInput> splits) =>
    {for (final s in splits) s.userId: (s.shareValue * 100).round()};

void main() {
  setUp(() => AiConsent.debugSetGranted(false));
  tearDown(() => AiConsent.debugSetGranted(null));

  group('ExpenseRepository', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await TokenStorage().save(AuthResult(
        token: 'tok-123',
        user: AppUser(id: 'u1', nome: 'Você', email: 'voce@example.com', createdAt: DateTime(2026, 1, 1)),
      ));
    });

    http.Response json(Object body, int status) => http.Response.bytes(utf8.encode(jsonEncode(body)), status,
        headers: {'content-type': 'application/json; charset=utf-8'});

    test('GET /api/expenses/{id} lê a despesa e os splits no formato do POST', () async {
      late http.Request seen;
      final repo = ExpenseRepository(
        client: ApiClient(
          client: MockClient((request) async {
            seen = request;
            return json({
              'id': 'e1',
              'groupId': 'g1',
              'descricao': 'Carne',
              'amount': 90,
              'date': '2026-11-20T22:30:00Z',
              'payerId': 'u1',
              'pagadorNome': 'Você',
              'itemPlanejadoId': 'item-carne',
              'categoria': 'comida',
              'ehAcerto': false,
              'splits': [
                {'userId': 'u1', 'mode': 'Percentage', 'shareValue': 45},
                {'userId': 'u2', 'mode': 2, 'shareValue': 45.0},
              ],
            }, 200);
          }),
        ),
      );

      final d = await repo.fetchExpense('e1');

      expect(seen.method, 'GET');
      expect(seen.url.path, '/api/expenses/e1');
      expect(seen.headers['Authorization'], 'Bearer tok-123');
      expect(d.amount, 90);
      expect(d.date.isUtc, isFalse, reason: 'a data vira hora local, como na lista');
      expect(d.itemPlanejadoId, 'item-carne');
      expect(d.ehAcerto, isFalse);
      expect(d.splits.map((s) => s.mode).toList(), ['Percentage', 'FixedAmount']);
      expect(d.splits.map((s) => s.shareValue).toList(), [45.0, 45.0]);
    });

    test('ehAcerto ausente cai na regra da descrição "Acerto Pix"', () {
      final d = ExpenseDetail.fromJson({
        'id': 'e2',
        'descricao': 'Acerto Pix → Bruna',
        'amount': 10,
        'date': '2026-11-20T12:00:00Z',
        'payerId': 'u1',
        'pagadorNome': 'Você',
      });
      expect(d.ehAcerto, isTrue);
      expect(d.splits, isEmpty);
    });

    test('PUT /api/expenses/{id} manda o corpo do contrato, com reserva e categoria nulas explícitas', () async {
      late http.Request seen;
      final repo = ExpenseRepository(
        client: ApiClient(
          client: MockClient((request) async {
            seen = request;
            return json({'id': 'e1'}, 200);
          }),
        ),
      );

      await repo.updateExpense(
        expenseId: 'e1',
        descricao: 'Gelo',
        valor: 12.5,
        splits: const [ExpenseSplitInput(userId: 'u1', mode: 'FixedAmount', shareValue: 12.5)],
      );

      expect(seen.method, 'PUT');
      expect(seen.url.path, '/api/expenses/e1');
      final body = jsonDecode(seen.body) as Map<String, dynamic>;
      expect(body.keys.toSet(), {'descricao', 'valor', 'data', 'splits', 'itemPlanejadoId', 'categoria'});
      expect(body['descricao'], 'Gelo');
      expect(body['valor'], 12.5);
      expect(body['data'], isNull, reason: 'data nula mantém a atual');
      expect(body['itemPlanejadoId'], isNull, reason: 'nulo no PUT desvincula a reserva');
      expect(body.containsKey('groupId'), isFalse);
      expect(body.containsKey('pagadorNome'), isFalse);
      expect(body['splits'], [
        {'userId': 'u1', 'mode': 'FixedAmount', 'shareValue': 12.5},
      ]);
    });

    test('400 com { message } vira ApiException com a mensagem do backend', () async {
      final repo = ExpenseRepository(
        client: ApiClient(
          client: MockClient(
            (_) async => json({'message': 'Não é possível editar despesas em grupo finalizado'}, 400),
          ),
        ),
      );

      expect(
        () => repo.updateExpense(expenseId: 'e1', descricao: 'Gelo', valor: 10, splits: const []),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'Não é possível editar despesas em grupo finalizado')
            .having((e) => e.statusCode, 'statusCode', 400)),
      );
    });
  });

  group('abrir em modo edição', () {
    test('preenche valor, descrição, categoria, reserva, data e pagador a partir do GET', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail()));

      expect(vm.status, LoadStatus.loaded);
      expect(vm.isEditing, isTrue);
      expect(vm.totalValue, 90);
      expect(vm.descricao, 'Carne do churrasco');
      expect(vm.activeCategory, 'comida');
      expect(vm.selectedItemId, 'item-carne');
      expect(vm.itemAutoPick, isNull);
      expect(vm.dateParts.date, DateTime(2026, 11, 20));
      expect(vm.payerIsYou, isTrue);
      expect(vm.hasUnsavedInput, isFalse, reason: 'nada mudou ainda');
      expect(vm.canSubmit, isFalse);
      expect(vm.disabledReason, 'Nenhuma alteração para salvar');
    });

    test('Equal com todo mundo e cotas iguais vira modo Igual', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail(
        amount: 100,
        splits: const [
          ExpenseSplitInput(userId: 'u1', mode: 'Equal', shareValue: 33.34),
          ExpenseSplitInput(userId: 'u2', mode: 'Equal', shareValue: 33.33),
          ExpenseSplitInput(userId: 'u3', mode: 'Equal', shareValue: 33.33),
        ],
      )));
      expect(vm.splitWithGroup, isTrue);
      expect(vm.mode, SplitMode.igual);
      expect(vm.closes, isTrue);
    });

    test('Percentage vira modo Porcentagem com cota / total, e 0% pra quem ficou fora', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail(
        amount: 200,
        splits: const [
          ExpenseSplitInput(userId: 'u1', mode: 'Percentage', shareValue: 150),
          ExpenseSplitInput(userId: 'u2', mode: 'Percentage', shareValue: 50),
        ],
      )));
      expect(vm.mode, SplitMode.porcentagem);
      expect(vm.percentShareFor('u1'), closeTo(75, 1e-9));
      expect(vm.percentShareFor('u2'), closeTo(25, 1e-9));
      expect(vm.percentShareFor('u3'), 0);
      expect(vm.closes, isTrue);
    });

    test('FixedAmount vira modo Valor fixo com a cota exata de cada um', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail(
        amount: 90,
        splits: const [
          ExpenseSplitInput(userId: 'u2', mode: 'FixedAmount', shareValue: 60),
          ExpenseSplitInput(userId: 'u3', mode: 'FixedAmount', shareValue: 30),
        ],
      )));
      expect(vm.mode, SplitMode.valorFixo);
      expect(vm.fixedShareFor('u1'), 0);
      expect(vm.fixedShareFor('u2'), 60);
      expect(vm.fixedShareFor('u3'), 30);
      expect(vm.closes, isTrue);
    });

    test('Equal só com parte da panela vira Valor fixo (Igual dividiria entre todos)', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail(
        amount: 90,
        splits: const [
          ExpenseSplitInput(userId: 'u1', mode: 'Equal', shareValue: 45),
          ExpenseSplitInput(userId: 'u2', mode: 'Equal', shareValue: 45),
        ],
      )));
      expect(vm.mode, SplitMode.valorFixo);
      expect(vm.fixedShareFor('u3'), 0);
      expect(vm.closes, isTrue);
    });

    test('uma cota só, de quem pagou, desliga "Dividir com a panela"', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail(
        amount: 40,
        splits: const [ExpenseSplitInput(userId: 'u1', mode: 'FixedAmount', shareValue: 40)],
      )));
      expect(vm.splitWithGroup, isFalse);
      expect(vm.restante.label, 'Só você');
    });

    test('despesa de outra pessoa: o pagador continua ela, também no "só quem pagou"', () async {
      final repo = _FakeExpenseRepository(_detail(
        payerId: 'u2',
        pagadorNome: 'Marina Costa',
        amount: 40,
        splits: const [ExpenseSplitInput(userId: 'u2', mode: 'FixedAmount', shareValue: 40)],
      ));
      final vm = await _buildViewModel(repo);
      expect(vm.payerIsYou, isFalse);
      expect(vm.payerName, 'Marina Costa');
      expect(vm.splitWithGroup, isFalse);
      expect(vm.restante.label, 'Só Marina');

      vm.setTotalValue(50);
      expect(await vm.submit(), isTrue);
      expect(_cents(repo.updates.single.splits), {'u2': 5000});
    });

    const withRafaGone = [
      ..._members,
      GroupMember(userId: 'u9', nome: 'Rafa', email: 'rafa@example.com', status: 2),
    ];

    test('quem saiu da panela fica fora da divisão, com aviso para revisar', () async {
      final repo = _FakeExpenseRepository(_detail(
        amount: 60,
        splits: const [
          ExpenseSplitInput(userId: 'u1', mode: 'FixedAmount', shareValue: 30),
          ExpenseSplitInput(userId: 'u9', mode: 'FixedAmount', shareValue: 30),
        ],
      ));
      final vm = await _buildViewModel(repo, members: withRafaGone);

      expect(vm.members.map((m) => m.userId), isNot(contains('u9')));
      expect(vm.removedParticipants, ['Rafa']);
      expect(vm.splitReviewMessage, 'Rafa saiu da panela e estava nesta divisão. Revise como dividir antes de salvar.');
      expect(vm.mode, SplitMode.valorFixo);
      expect(vm.closes, isFalse, reason: 'a cota do Rafa precisa ir para alguém');
      expect(vm.canSubmit, isFalse);

      vm.setFixedShare('u2', 30);
      expect(await vm.submit(), isTrue);
      expect(_cents(repo.updates.single.splits), {'u1': 3000, 'u2': 3000});
    });

    test('Igual com alguém que saiu reparte entre quem ficou e já deixa salvar', () async {
      final repo = _FakeExpenseRepository(_detail(
        amount: 100,
        splits: const [
          ExpenseSplitInput(userId: 'u1', mode: 'Equal', shareValue: 25),
          ExpenseSplitInput(userId: 'u2', mode: 'Equal', shareValue: 25),
          ExpenseSplitInput(userId: 'u3', mode: 'Equal', shareValue: 25),
          ExpenseSplitInput(userId: 'u9', mode: 'Equal', shareValue: 25),
        ],
      ));
      final vm = await _buildViewModel(repo, members: withRafaGone);

      expect(vm.mode, SplitMode.igual);
      expect(vm.closes, isTrue);
      expect(vm.splitReviewMessage, isNotNull);
      expect(vm.hasUnsavedInput, isFalse, reason: 'fechar sem salvar não pergunta à toa');
      expect(vm.canSubmit, isTrue, reason: 'salvar já tira quem saiu da divisão guardada');
      expect(await vm.submit(), isTrue);
      final sent = _cents(repo.updates.single.splits);
      expect(sent.keys, unorderedEquals(['u1', 'u2', 'u3']));
      expect(sent.values.reduce((a, b) => a + b), 10000, reason: 'a soma bate exatamente com o valor');
    });
  });

  group('salvar alterações', () {
    test('chama o PUT com o corpo certo (e não o POST)', () async {
      final repo = _FakeExpenseRepository(_detail());
      final vm = await _buildViewModel(repo);

      vm.setTotalValue(120);
      vm.setDescricao('Carne e carvão');
      vm.setDateParts(const DateParts('19', '11', '2026'));
      expect(vm.hasUnsavedInput, isTrue);
      expect(vm.canSubmit, isTrue);

      expect(await vm.submit(), isTrue);
      expect(repo.creates, 0);
      final call = repo.updates.single;
      expect(call.expenseId, 'e1');
      expect(call.descricao, 'Carne e carvão');
      expect(call.valor, 120);
      expect(call.itemPlanejadoId, 'item-carne');
      expect(call.categoria, 'comida');
      expect(_cents(call.splits), {'u1': 4000, 'u2': 4000, 'u3': 4000});
      expect(call.splits.every((s) => s.mode == 'Equal'), isTrue);
      // Dia novo com a hora da original (19:30 local), em UTC.
      expect(call.data, DateTime(2026, 11, 19, 19, 30).toUtc());
      expect(vm.hasUnsavedInput, isFalse, reason: 'salvo: fechar não pede confirmação');
    });

    test('sem mudar o dia, a data vai nula (o backend mantém a atual)', () async {
      final repo = _FakeExpenseRepository(_detail());
      final vm = await _buildViewModel(repo);
      vm.setDescricao('Carne');
      expect(await vm.submit(), isTrue);
      expect(repo.updates.single.data, isNull);
    });

    test('Porcentagem sem mexer nas cotas manda os mesmos reais de volta', () async {
      final repo = _FakeExpenseRepository(_detail(
        amount: 100,
        splits: const [
          ExpenseSplitInput(userId: 'u1', mode: 'Percentage', shareValue: 33.34),
          ExpenseSplitInput(userId: 'u2', mode: 'Percentage', shareValue: 33.33),
          ExpenseSplitInput(userId: 'u3', mode: 'Percentage', shareValue: 33.33),
        ],
      ));
      final vm = await _buildViewModel(repo);
      vm.setDescricao('Bebidas');
      expect(await vm.submit(), isTrue);
      expect(_cents(repo.updates.single.splits), {'u1': 3334, 'u2': 3333, 'u3': 3333});
      expect(repo.updates.single.splits.every((s) => s.mode == 'Percentage'), isTrue);
    });

    test('data no futuro não deixa salvar', () async {
      final vm = await _buildViewModel(_FakeExpenseRepository(_detail()));
      vm.setDateParts(const DateParts('30', '11', '2026'));
      expect(vm.dateError, 'A data não pode ser no futuro');
      expect(vm.canSubmit, isFalse);
    });

    test('erro 400 guarda a mensagem do backend', () async {
      final repo = _FakeExpenseRepository(_detail(), updateError: 'A soma da divisão não fecha com o valor da despesa');
      final vm = await _buildViewModel(repo);
      vm.setDescricao('Carne');
      expect(await vm.submit(), isFalse);
      expect(vm.submitError, 'A soma da divisão não fecha com o valor da despesa');
      expect(vm.hasUnsavedInput, isTrue, reason: 'não salvou: sair ainda pergunta');
    });

    test('acerto não pode ser editado', () async {
      final repo = _FakeExpenseRepository(_detail(descricao: 'Acerto Pix → Marina', ehAcerto: true));
      final vm = await _buildViewModel(repo);
      expect(vm.editBlocked, isTrue);
      expect(vm.status, LoadStatus.error);
      expect(vm.errorMessage, AddExpenseViewModel.acertoBlockedMessage);
      expect(vm.canSubmit, isFalse);
      expect(await vm.submit(), isFalse);
      expect(repo.updates, isEmpty);
    });
  });

  group('tela em modo edição', () {
    Future<void> pumpEdit(WidgetTester tester, _FakeExpenseRepository repo) async {
      tester.view.physicalSize = const Size(1600, 4000);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: AddExpenseScreen(
          groupId: 'g1',
          groupName: 'Churrasco',
          expenseId: 'e1',
          createViewModel: () => _newViewModel(repo),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('abre com título, campos preenchidos e "Salvar alterações"', (tester) async {
      await pumpEdit(tester, _FakeExpenseRepository(_detail()));

      expect(find.text('Editar despesa'), findsOneWidget);
      expect(find.text('Nova despesa'), findsNothing);
      expect(find.text('Salvar alterações'), findsOneWidget);
      expect(find.text('Ler cupom'), findsNothing);
      expect(find.text('Data da despesa'), findsOneWidget);
      expect(find.widgetWithText(TextField, '90,00'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Carne do churrasco'), findsOneWidget);
      expect(find.text('Nenhuma alteração para salvar'), findsOneWidget);
    });

    testWidgets('erro 400 ao salvar mostra a mensagem do backend', (tester) async {
      final repo = _FakeExpenseRepository(_detail(), updateError: 'Não é possível editar despesas em grupo finalizado');
      await pumpEdit(tester, repo);

      await tester.enterText(find.widgetWithText(TextField, 'Carne do churrasco'), 'Carne');
      await tester.pump();
      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();

      expect(repo.updates, hasLength(1));
      expect(find.text('Não é possível editar despesas em grupo finalizado'), findsOneWidget);
      expect(find.text('Editar despesa'), findsOneWidget, reason: 'continua na tela');
    });

    testWidgets('acerto mostra o aviso e não tem formulário nem botão de salvar', (tester) async {
      await pumpEdit(tester, _FakeExpenseRepository(_detail(descricao: 'Acerto Pix → Marina', ehAcerto: true)));

      expect(find.text(AddExpenseViewModel.acertoBlockedMessage), findsOneWidget);
      expect(find.text('Salvar alterações'), findsNothing);
      expect(find.text('Voltar'), findsOneWidget);
    });
  });

  group('ponto de entrada (detalhe da despesa)', () {
    GroupExpense expense(String descricao) => GroupExpense(
          id: 'e1',
          descricao: descricao,
          amount: 50,
          date: DateTime(2026, 11, 20),
          payerId: 'u1',
          pagadorNome: 'Você',
          participantesCount: 2,
        );

    test('Editar só com a panela aberta e fora de acerto Pix', () async {
      final open = GroupDetailViewModel(groupId: 'g1', currentUserId: 'u1', repository: _GroupDetailRepo(false));
      final closed = GroupDetailViewModel(groupId: 'g1', currentUserId: 'u1', repository: _GroupDetailRepo(true));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(open.canEditExpense(expense('Gelo')), isTrue);
      expect(open.canEditExpense(expense('Acerto Pix → Marina')), isFalse);
      expect(closed.canEditExpense(expense('Gelo')), isFalse);
    });
  });

  group('notificação expense_updated', () {
    AppNotification n(String type) => AppNotification(
          id: 'n1',
          type: type,
          message: "Despesa editada em 'Churrasco': Carne por Marina",
          isRead: false,
          createdAt: DateTime.utc(2026, 11, 24),
          groupId: 'g1',
          valor: 30,
        );

    test('tem tipo próprio, sem leitura de dinheiro', () {
      expect(n('expense_updated').kind, NotificationKind.expenseUpdated);
      expect(n('expense_updated').impacto, isNull);
      expect(n('tipo_que_nao_existe').kind, NotificationKind.unknown);
    });
  });
}

class _GroupDetailRepo extends GroupRepository {
  _GroupDetailRepo(this.finalizado);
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
  Future<List<GroupMember>> fetchMembers(String groupId) async => _members;

  @override
  Future<List<GroupExpense>> fetchExpenses(String groupId) async => [];

  @override
  Future<Map<String, double>> fetchBalances(String groupId) async => const {};

  @override
  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async => const [];
}
