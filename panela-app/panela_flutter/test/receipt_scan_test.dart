// "Ler cupom" na Nova despesa (1c): a foto do cupom vira uma sugestão de
// despesa (valor, descrição, categoria, data, itens) via
// `POST /api/ai/group/{id}/receipt`. Cobre, sem rede:
// - repositório: multipart com o campo `file` + token, parse do shape real,
//   erros com statusCode;
// - viewmodel: sucesso preenchendo os campos, 422/503/502/rede com as
//   mensagens amigáveis, sobrescrita com confirmação, cancelamento, foto
//   grande demais e a `data` do cupom no payload de `POST /api/expenses`;
// - cartão "Lido do cupom": aviso de conferência e itens recolhíveis.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/network/api_client.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/auth/data/auth_models.dart';
import 'package:panela_flutter/features/auth/data/token_storage.dart';
import 'package:panela_flutter/features/expenses/data/expense_models.dart';
import 'package:panela_flutter/features/expenses/data/expense_repository.dart';
import 'package:panela_flutter/features/expenses/data/receipt_models.dart';
import 'package:panela_flutter/features/expenses/data/receipt_repository.dart';
import 'package:panela_flutter/features/expenses/presentation/viewmodels/add_expense_viewmodel.dart';
import 'package:panela_flutter/features/expenses/presentation/widgets/receipt_card.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';

/// Shape real devolvido pela API para `test-assets/cupom_exemplo.png`.
const _okJson = {
  'descricao': 'Supermercado Bom Preço',
  'valor': 210.00,
  'data': '2026-10-12',
  'categoria': 'mercado',
  'itens': [
    {'descricao': 'Carvão 5kg', 'valor': 24.90},
    {'descricao': 'Picanha 1,2kg', 'valor': 95.88},
  ],
  'confianca': 'alta',
  'fonte': 'ia',
};

class _FakeGroupRepository extends GroupRepository {
  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
        GroupMember(userId: 'u1', nome: 'Você', email: 'voce@example.com', status: 1),
        GroupMember(userId: 'u2', nome: 'Marina', email: 'marina@example.com', status: 1),
      ];
}

class _FakePlanRepository extends PlanRepository {
  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => const PlanSnapshot(itens: [], progresso: PlanProgress.empty);
}

class _FakeExpenseRepository extends ExpenseRepository {
  DateTime? lastData;
  double? lastValor;
  String? lastDescricao;
  int calls = 0;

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
    lastData = data;
    lastValor = valor;
    lastDescricao = descricao;
    return 'exp-$calls';
  }
}

class _FakeReceiptRepository extends ReceiptRepository {
  _FakeReceiptRepository({this.result, this.error, this.hold = false});

  ReceiptReading? result;
  Object? error;

  /// Segura a resposta até o `cancel` completar (para testar "Cancelar").
  final bool hold;
  int calls = 0;
  Uint8List? lastBytes;

  @override
  Future<ReceiptReading> readReceipt({
    required String groupId,
    required Uint8List bytes,
    String filename = 'cupom.jpg',
    Future<void>? cancel,
  }) async {
    calls++;
    lastBytes = bytes;
    if (hold) {
      await cancel;
      throw const ReceiptCancelled();
    }
    if (error != null) throw error!;
    return result!;
  }
}

final _photo = Uint8List.fromList(List.filled(32, 7));

Future<(AddExpenseViewModel, _FakeExpenseRepository)> _build(_FakeReceiptRepository receipts) async {
  final expenses = _FakeExpenseRepository();
  final vm = AddExpenseViewModel(
    groupId: 'g1',
    currentUserId: 'u1',
    currentUserName: 'Você',
    groupRepository: _FakeGroupRepository(),
    planRepository: _FakePlanRepository(),
    expenseRepository: expenses,
    receiptRepository: receipts,
    clock: () => DateTime(2026, 10, 13, 15),
  );
  await Future<void>.delayed(Duration.zero);
  return (vm, expenses);
}

void main() {
  group('ReceiptReading.fromJson', () {
    test('lê o shape real da API', () {
      final r = ReceiptReading.fromJson(_okJson);
      expect(r.descricao, 'Supermercado Bom Preço');
      expect(r.valor, 210.0);
      expect(r.data, DateTime(2026, 10, 12));
      expect(r.categoria, 'mercado');
      expect(r.itens.length, 2);
      expect(r.itens.first.valor, 24.90);
      expect(r.confianca, ReceiptConfidence.alta);
      expect(r.needsReview, isFalse);
    });

    test('data nula/inválida vira null; confiança desconhecida vira baixa', () {
      final r = ReceiptReading.fromJson({..._okJson, 'data': null, 'confianca': '???', 'itens': null});
      expect(r.data, isNull);
      expect(r.itens, isEmpty);
      expect(r.confianca, ReceiptConfidence.baixa);
      expect(r.needsReview, isTrue);
      expect(parseReceiptDate('2026-02-31'), isNull);
      expect(parseReceiptConfidence('media'), ReceiptConfidence.media);
    });
  });

  group('ReceiptRepository', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await TokenStorage().save(AuthResult(
        token: 'tok-123',
        user: AppUser(id: 'u1', nome: 'Você', email: 'voce@example.com', createdAt: DateTime(2026, 1, 1)),
      ));
    });

    test('envia multipart com o campo file e o token, e lê a resposta', () async {
      late http.Request seen;
      final repo = ReceiptRepository(
        clientFactory: () => MockClient((request) async {
          seen = request;
          return http.Response.bytes(utf8.encode(jsonEncode(_okJson)), 200,
              headers: {'content-type': 'application/json; charset=utf-8'});
        }),
      );

      final r = await repo.readReceipt(groupId: 'g1', bytes: _photo, filename: 'cupom.png');

      expect(seen.method, 'POST');
      expect(seen.url.path, '/api/ai/group/g1/receipt');
      expect(seen.headers['Authorization'], 'Bearer tok-123');
      expect(seen.headers['content-type'], startsWith('multipart/form-data'));
      final body = latin1.decode(seen.bodyBytes);
      expect(body, contains('name="file"'));
      expect(body, contains('filename="cupom.png"'));
      expect(r.descricao, 'Supermercado Bom Preço');
      expect(r.valor, 210.0);
    });

    test('erro vira ApiException com statusCode e a mensagem do backend', () async {
      final repo = ReceiptRepository(
        clientFactory: () => MockClient((_) async => http.Response(
              jsonEncode({'message': 'Não consegui ler um valor nesse cupom.'}),
              422,
              headers: {'content-type': 'application/json'},
            )),
      );

      await expectLater(
        repo.readReceipt(groupId: 'g1', bytes: _photo),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having((e) => e.message, 'message', 'Não consegui ler um valor nesse cupom.')),
      );
    });

    test('falha de rede vira ApiException sem statusCode', () async {
      final repo = ReceiptRepository(clientFactory: () => MockClient((_) async => throw Exception('offline')));
      await expectLater(
        repo.readReceipt(groupId: 'g1', bytes: _photo),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', isNull)),
      );
    });
  });

  group('AddExpenseViewModel: ler cupom', () {
    test('sucesso com o formulário vazio preenche valor, descrição e categoria', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, _) = await _build(receipts);

      final reading = await vm.scanReceipt(_photo);

      expect(reading, isNotNull);
      expect(vm.receiptStatus, ReceiptScanStatus.done);
      expect(vm.receiptPhoto, _photo);
      expect(vm.receiptNeedsOverwriteConfirmation, isFalse);
      // Ler não aplica sozinho: só depois de applyReceipt.
      expect(vm.totalValue, 0);

      vm.applyReceipt();

      expect(vm.totalValue, 210.0);
      expect(vm.descricao, 'Supermercado Bom Preço');
      expect(vm.activeCategory, 'mercado');
      expect(vm.canSubmit, isTrue);
    });

    test('422 mostra a mensagem do backend e não mexe nos campos', () async {
      final receipts = _FakeReceiptRepository(
        error: const ApiException('Não consegui ler um valor nesse cupom. Tente outra foto.', statusCode: 422),
      );
      final (vm, _) = await _build(receipts);
      vm.setDescricao('Gelo');

      final reading = await vm.scanReceipt(_photo);

      expect(reading, isNull);
      expect(vm.receiptStatus, ReceiptScanStatus.error);
      expect(vm.receiptError, 'Não consegui ler um valor nesse cupom. Tente outra foto.');
      expect(vm.descricao, 'Gelo');
      expect(vm.expenseDate, isNull);
    });

    test('503 vira "indisponível"; 502 e rede viram "tente de novo"', () async {
      final receipts = _FakeReceiptRepository(error: const ApiException('sem chave', statusCode: 503));
      final (vm, _) = await _build(receipts);

      await vm.scanReceipt(_photo);
      expect(vm.receiptError, 'Leitura de cupom indisponível no momento.');

      receipts.error = const ApiException('falhou', statusCode: 502);
      await vm.scanReceipt(_photo);
      expect(vm.receiptError, 'Não deu pra ler agora. Tente de novo.');

      receipts.error = const ApiException('Não foi possível conectar ao servidor.');
      await vm.scanReceipt(_photo);
      expect(vm.receiptError, 'Não deu pra ler agora. Tente de novo.');
    });

    test('com algo digitado pede confirmação; "manter" só preenche o que está vazio', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, _) = await _build(receipts);
      vm.setDescricao('Compras do sítio');
      vm.chooseCategory('comida');

      await vm.scanReceipt(_photo);
      expect(vm.receiptNeedsOverwriteConfirmation, isTrue);

      vm.applyReceipt(overwrite: false);
      expect(vm.descricao, 'Compras do sítio');
      expect(vm.activeCategory, 'comida');
      expect(vm.totalValue, 210.0); // estava vazio
    });

    test('confirmando a sobrescrita, troca valor, descrição e categoria', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, _) = await _build(receipts);
      vm.setTotalValue(50);
      vm.setDescricao('Gelo');

      await vm.scanReceipt(_photo);
      expect(vm.receiptNeedsOverwriteConfirmation, isTrue);
      vm.applyReceipt(overwrite: true);

      expect(vm.totalValue, 210.0);
      expect(vm.descricao, 'Supermercado Bom Preço');
      expect(vm.activeCategory, 'mercado');
    });

    test('ler outro cupom sem mexer nos campos não pergunta de novo', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, _) = await _build(receipts);
      await vm.scanReceipt(_photo);
      vm.applyReceipt();

      await vm.scanReceipt(_photo);
      expect(vm.receiptNeedsOverwriteConfirmation, isFalse);

      vm.setDescricao('Mercado do sábado');
      expect(vm.receiptNeedsOverwriteConfirmation, isTrue);
    });

    test('payload de POST /api/expenses leva a data do cupom (meio-dia local)', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, expenses) = await _build(receipts);
      await vm.scanReceipt(_photo);
      vm.applyReceipt();

      final ok = await vm.submit();

      expect(ok, isTrue);
      expect(expenses.lastValor, 210.0);
      expect(expenses.lastDescricao, 'Supermercado Bom Preço');
      expect(expenses.lastData, DateTime(2026, 10, 12, 12).toUtc());
      expect(expenses.lastData!.isUtc, isTrue);
      expect(expenses.lastData!.toLocal().day, 12);
    });

    test('sem cupom (ou cupom removido) a data não vai no payload', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, expenses) = await _build(receipts);
      await vm.scanReceipt(_photo);
      vm.applyReceipt();
      vm.clearReceipt();

      await vm.submit();

      expect(expenses.lastData, isNull);
      expect(expenses.lastValor, 210.0); // os campos ficam
    });

    test('data do cupom no futuro não é usada', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson({..._okJson, 'data': '2027-01-05'}));
      final (vm, _) = await _build(receipts);
      await vm.scanReceipt(_photo);

      expect(vm.receiptDateUsable, isFalse);
      expect(vm.expenseDate, isNull);
    });

    test('cancelar no meio volta ao formulário como estava', () async {
      final receipts = _FakeReceiptRepository(hold: true);
      final (vm, _) = await _build(receipts);

      final pending = vm.scanReceipt(_photo);
      expect(vm.receiptStatus, ReceiptScanStatus.reading);

      vm.cancelReceipt();
      expect(await pending, isNull);
      expect(vm.receiptStatus, ReceiptScanStatus.idle);
      expect(vm.receiptPhoto, isNull);
      expect(vm.receiptError, isNull);
    });

    test('foto acima de 5 MB nem é enviada', () async {
      final receipts = _FakeReceiptRepository(result: ReceiptReading.fromJson(_okJson));
      final (vm, _) = await _build(receipts);

      await vm.scanReceipt(Uint8List(ReceiptRepository.maxBytes + 1));

      expect(receipts.calls, 0);
      expect(vm.receiptStatus, ReceiptScanStatus.error);
      expect(vm.receiptError, contains('5 MB'));
    });
  });

  group('ReceiptCard', () {
    Future<void> pumpCard(WidgetTester tester, ReceiptReading reading) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReceiptCard(
              status: ReceiptScanStatus.done,
              photo: null,
              reading: reading,
              error: null,
              dateUsed: true,
              onCancel: () {},
              onDismiss: () {},
              onRetry: () {},
              onPhotoTap: () {},
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('confiança alta: sem aviso; itens recolhidos até tocar', (tester) async {
      await pumpCard(tester, ReceiptReading.fromJson(_okJson));

      expect(find.text('Lido do cupom'), findsOneWidget);
      expect(find.text('Compra em 12/10/2026 · 2 itens'), findsOneWidget);
      expect(find.text('Confiança alta'), findsOneWidget);
      expect(find.text('Confira os valores antes de salvar.'), findsNothing);
      expect(find.text('Carvão 5kg'), findsNothing);

      await tester.tap(find.text('Ver os 2 itens'));
      await tester.pumpAndSettle();
      expect(find.text('Carvão 5kg'), findsOneWidget);
      expect(find.text('Total pago'), findsOneWidget);
    });

    testWidgets('confiança média mostra "Confira os valores antes de salvar"', (tester) async {
      await pumpCard(tester, ReceiptReading.fromJson({..._okJson, 'confianca': 'media'}));
      expect(find.text('Confiança média'), findsOneWidget);
      expect(find.text('Confira os valores antes de salvar.'), findsOneWidget);
    });
  });

  test('nenhum texto do fluxo usa travessão', () {
    final texts = [
      AddExpenseViewModel.receiptRetryMessage,
      AddExpenseViewModel.receiptErrorMessage(const ApiException('x', statusCode: 503)),
    ];
    for (final t in texts) {
      expect(t.contains('—'), isFalse);
    }
  });
}
