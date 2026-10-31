// Cobre o planejamento prévio (RF03) sem bater na rede: o parse do shape
// real de `GET /api/groups/{id}/plan` (fixture copiada da API), os
// derivados de progresso/estouro (`PlanSnapshot`/`PlanItem`), o bloqueio de
// escrita em panela finalizada, e o fluxo "sugerir com IA → editar/desmarcar
// → aceitar em lote" do `PlanViewModel`.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:panela_flutter/core/widgets/date_parts_field.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';
import 'package:panela_flutter/features/planning/presentation/viewmodels/plan_viewmodel.dart';
import 'package:panela_flutter/features/planning/presentation/widgets/plan_format.dart';

// Resposta real de `GET /api/groups/7e6cc98a-.../plan` no backend dev
// (2026-09-18) — se o contrato mudar, este teste é o primeiro a quebrar.
const _planJson = '''
{"plano":{"dataPrevista":"2026-10-10T18:00:00Z","local":"Chácara do Vini","orcamentoTotal":1200.00,"atualizadoEm":"2026-09-18T05:42:05.359282Z"},
 "itens":[{"id":"29e4d5a6-4f06-499d-9f89-e7494a0d5538","descricao":"Bebidas (editado)","categoria":"bebida","valorPrevisto":300.00,"responsavelUserId":"78efc00d-5a18-48df-bee7-b5fee244a120","responsavelNome":"Gabriel Braga","valorRealizado":0,"despesasVinculadas":0,"ordem":1}],
 "progresso":{"planejadoTotal":1200.00,"somaItens":300.00,"realizadoVinculado":0,"realizadoTotal":1290.00,"porCategoria":[{"categoria":"bebida","previsto":300.00,"realizado":0}]}}
''';

class _FakeGroupRepository extends GroupRepository {
  _FakeGroupRepository({required this.finalizado});
  final bool finalizado;

  @override
  Future<Group> fetchGroup(String groupId) async => Group(
        id: groupId,
        nome: 'Churrasco de formatura',
        descricao: 'Formatura da turma, sábado no sítio',
        creatorId: 'u1',
        finalizado: finalizado,
        criadoEm: DateTime(2026, 9, 17),
      );

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
        GroupMember(userId: 'u1', nome: 'Gabriel Braga', email: 'g@example.com', status: 1),
        GroupMember(userId: 'u2', nome: 'Marina Alcantara', email: 'm@example.com', status: 1),
        GroupMember(userId: 'u3', nome: 'Pendente', email: 'p@example.com', status: 0),
      ];

  String? lastUpdateNome;
  String? lastUpdateDescricao;

  @override
  Future<Group> updateGroup(String groupId, {required String nome, required String descricao}) async {
    lastUpdateNome = nome;
    lastUpdateDescricao = descricao;
    return Group(
      id: groupId,
      nome: nome,
      descricao: descricao,
      creatorId: 'u1',
      finalizado: finalizado,
      criadoEm: DateTime(2026, 9, 17),
    );
  }
}

class _FakePlanRepository extends PlanRepository {
  _FakePlanRepository({PlanSnapshot? initial, this.suggestion})
      : snapshot = initial ?? PlanSnapshot.empty;

  PlanSnapshot snapshot;
  PlanSuggestionResult? suggestion;

  int fetchCalls = 0;
  int createItemCalls = 0;
  List<PlanItemInput>? lastBulk;
  String? lastDescricaoEvento;
  String? lastContexto;

  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async {
    fetchCalls++;
    return snapshot;
  }

  @override
  Future<PlanItem> createItem(String groupId, PlanItemInput input) async {
    createItemCalls++;
    final item = PlanItem(
      id: 'new-$createItemCalls',
      descricao: input.descricao,
      categoria: input.categoria,
      valorPrevisto: input.valorPrevisto,
      responsavelUserId: input.responsavelUserId,
      valorRealizado: 0,
      despesasVinculadas: 0,
      ordem: snapshot.itens.length,
    );
    snapshot = PlanSnapshot(plano: snapshot.plano, itens: [...snapshot.itens, item], progresso: snapshot.progresso);
    return item;
  }

  @override
  Future<List<PlanItem>> createItemsBulk(String groupId, List<PlanItemInput> itens) async {
    lastBulk = itens;
    final created = [
      for (var i = 0; i < itens.length; i++)
        PlanItem(
          id: 'bulk-$i',
          descricao: itens[i].descricao,
          categoria: itens[i].categoria,
          valorPrevisto: itens[i].valorPrevisto,
          valorRealizado: 0,
          despesasVinculadas: 0,
          ordem: snapshot.itens.length + i,
        ),
    ];
    snapshot = PlanSnapshot(plano: snapshot.plano, itens: [...snapshot.itens, ...created], progresso: snapshot.progresso);
    return created;
  }

  int updatePlanCalls = 0;
  DateTime? lastPlanDate;
  String? lastPlanLocal;
  double? lastPlanBudget;
  DateTime? lastPlanDataFim;
  final updatedItems = <String>[];
  final deletedItems = <String>[];

  @override
  Future<PlanSnapshot> updatePlan(String groupId, {DateTime? dataPrevista, DateTime? dataFim, String? local, double? orcamentoTotal}) async {
    updatePlanCalls++;
    lastPlanDate = dataPrevista;
    lastPlanDataFim = dataFim;
    lastPlanLocal = local;
    lastPlanBudget = orcamentoTotal;
    return snapshot;
  }

  @override
  Future<PlanItem> updateItem(String groupId, String itemId, PlanItemInput input) async {
    updatedItems.add(itemId);
    return snapshot.itens.firstWhere((i) => i.id == itemId);
  }

  @override
  Future<void> deleteItem(String groupId, String itemId) async {
    deletedItems.add(itemId);
  }

  @override
  Future<PlanSuggestionResult> suggestItems(
    String groupId, {
    required String descricaoEvento,
    int? numeroPessoas,
    String? contextoAdicional,
  }) async {
    lastDescricaoEvento = descricaoEvento;
    lastContexto = contextoAdicional;
    return suggestion ?? const PlanSuggestionResult(itens: [], fonte: 'fallback');
  }
}

const _fallbackSuggestion = PlanSuggestionResult(
  fonte: 'fallback',
  itens: [
    PlanSuggestion(descricao: 'Comida e ingredientes principais', categoria: 'comida', valorPrevisto: 90, justificativa: 'x'),
    PlanSuggestion(descricao: 'Bebidas', categoria: 'bebida', valorPrevisto: 50, justificativa: 'x'),
    PlanSuggestion(descricao: 'Descartáveis, gelo e itens de mercado', categoria: 'mercado', valorPrevisto: 16, justificativa: 'x'),
    PlanSuggestion(descricao: 'Transporte e combustível', categoria: 'transporte', valorPrevisto: 30, justificativa: 'x'),
    PlanSuggestion(descricao: 'Reserva para imprevistos', categoria: 'outros', valorPrevisto: 10, justificativa: 'x'),
  ],
);

Future<PlanViewModel> _buildViewModel({
  bool finalizado = false,
  _FakePlanRepository? planRepository,
  bool autoSuggest = false,
  String currentUserId = 'u1',
}) async {
  final vm = PlanViewModel(
    groupId: 'g1',
    currentUserId: currentUserId,
    autoSuggest: autoSuggest,
    groupRepository: _FakeGroupRepository(finalizado: finalizado),
    planRepository: planRepository ?? _FakePlanRepository(),
  );
  // load() já roda no construtor; espera resolver (e o autoSuggest, se houver).
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
  return vm;
}

void main() {
  group('PlanSnapshot (shape real da API + derivados)', () {
    test('parse do GET /plan bate campo a campo', () {
      final snapshot = PlanSnapshot.fromJson(jsonDecode(_planJson) as Map<String, dynamic>);

      expect(snapshot.plano?.local, 'Chácara do Vini');
      expect(snapshot.plano?.orcamentoTotal, 1200.0);
      expect(snapshot.plano?.dataPrevista, DateTime.utc(2026, 10, 10, 18));
      expect(snapshot.itens.single.descricao, 'Bebidas (editado)');
      expect(snapshot.itens.single.responsavelNome, 'Gabriel Braga');
      expect(snapshot.progresso.planejadoTotal, 1200.0);
      expect(snapshot.progresso.realizadoTotal, 1290.0);
      expect(snapshot.progresso.porCategoria.single.categoria, 'bebida');
      expect(snapshot.hasContent, isTrue);
    });

    test('estourou quando o realizado passa do planejado; fração corta em 1', () {
      final snapshot = PlanSnapshot.fromJson(jsonDecode(_planJson) as Map<String, dynamic>);
      expect(snapshot.estourou, isTrue); // 1290 > 1200
      expect(snapshot.fraction, 1.0);

      const dentro = PlanSnapshot(
        itens: [],
        progresso: PlanProgress(planejadoTotal: 1000, somaItens: 0, realizadoVinculado: 0, realizadoTotal: 250, porCategoria: []),
      );
      expect(dentro.estourou, isFalse);
      expect(dentro.fraction, 0.25);
    });

    test('sem nada planejado não existe estouro nem conteúdo', () {
      expect(PlanSnapshot.empty.hasContent, isFalse);
      expect(PlanSnapshot.empty.estourou, isFalse);
      expect(PlanSnapshot.empty.categoriaMaisEstourada, isNull);
    });

    test('categoria mais estourada é a de maior diferença positiva', () {
      const snapshot = PlanSnapshot(
        itens: [],
        progresso: PlanProgress(
          planejadoTotal: 0,
          somaItens: 0,
          realizadoVinculado: 0,
          realizadoTotal: 0,
          porCategoria: [
            PlanCategoryProgress(categoria: 'comida', previsto: 400, realizado: 450), // +50
            PlanCategoryProgress(categoria: 'bebida', previsto: 300, realizado: 420), // +120
            PlanCategoryProgress(categoria: 'mercado', previsto: 100, realizado: 80), // dentro
          ],
        ),
      );
      expect(snapshot.categoriaMaisEstourada, 'bebida');
      expect(planCategoryFor('bebida').label, 'Bebida');
      expect(planCategoryFor('inexistente').key, 'outros');
    });

    test('PlanItem: estouro por item e fração da barra', () {
      const ok = PlanItem(id: 'a', descricao: 'Carne', categoria: 'comida', valorPrevisto: 400, valorRealizado: 350, despesasVinculadas: 1, ordem: 0);
      const over = PlanItem(id: 'b', descricao: 'Gelo', categoria: 'mercado', valorPrevisto: 50, valorRealizado: 65, despesasVinculadas: 2, ordem: 1);
      const semPrevisto = PlanItem(id: 'c', descricao: 'Extra', categoria: 'outros', valorPrevisto: 0, valorRealizado: 10, despesasVinculadas: 1, ordem: 2);

      expect(ok.estourou, isFalse);
      expect(ok.fraction, closeTo(0.875, 0.0001));
      expect(over.estourou, isTrue);
      expect(over.fraction, 1.0);
      expect(semPrevisto.fraction, 1.0);
    });
  });

  group('DateParts / TimeParts (data e hora do evento por partes)', () {
    test('data completa e existente; 31/02, mês 13 e ano curto não valem', () {
      expect(const DateParts('10', '10', '2026').date, DateTime(2026, 10, 10));
      expect(const DateParts('1', '2', '2026').date, DateTime(2026, 2, 1));
      expect(const DateParts('31', '02', '2026').date, isNull);
      expect(const DateParts('10', '13', '2026').date, isNull);
      expect(const DateParts('10', '10', '26').date, isNull);
      expect(const DateParts.empty().isEmpty, isTrue);
      expect(DateParts.of(DateTime(2026, 3, 7)).day, '07');
    });

    test('hora: minuto vazio vale 00; 25h não vale; meia-noite é "sem hora"', () {
      expect(const TimeParts('18', '30').time, const TimeOfDay(hour: 18, minute: 30));
      expect(const TimeParts('9', '').time, const TimeOfDay(hour: 9, minute: 0));
      expect(const TimeParts('25', '00').time, isNull);
      expect(TimeParts.of(DateTime(2026, 10, 10)).isEmpty, isTrue);
      expect(TimeParts.of(DateTime(2026, 10, 10, 18, 5)).minute, '05');
    });
  });

  group('PlanViewModel', () {
    test('carrega grupo, só membros ativos e o plano; sem sugestões por padrão', () async {
      final repo = _FakePlanRepository(initial: PlanSnapshot.fromJson(jsonDecode(_planJson) as Map<String, dynamic>));
      final vm = await _buildViewModel(planRepository: repo);

      expect(vm.group?.nome, 'Churrasco de formatura');
      expect(vm.members.map((m) => m.userId), ['u1', 'u2']);
      expect(vm.items.length, 1);
      expect(vm.planejadoTotal, 1200);
      expect(vm.realizadoTotal, 1290);
      expect(vm.estourou, isTrue);
      expect(vm.readOnly, isFalse);
      expect(vm.suggestions, isNull);
      expect(vm.changed, isFalse);
      // Responsável é outra pessoa → nome que a API devolve junto do item.
      expect(vm.responsavelLabel(vm.items.single), 'Gabriel Braga');
    });

    test('responsável igual ao usuário logado vira "Você"', () async {
      final repo = _FakePlanRepository(initial: PlanSnapshot.fromJson(jsonDecode(_planJson) as Map<String, dynamic>));
      final vm = await _buildViewModel(planRepository: repo, currentUserId: '78efc00d-5a18-48df-bee7-b5fee244a120');

      expect(vm.responsavelLabel(vm.items.single), 'Você');
    });

    test('panela finalizada bloqueia escrita sem chamar a API', () async {
      final repo = _FakePlanRepository();
      final vm = await _buildViewModel(finalizado: true, planRepository: repo);

      expect(vm.readOnly, isTrue);
      expect(vm.readOnlyReason, isNotNull);

      final error = await vm.addItem(const PlanItemInput(descricao: 'Carne', categoria: 'comida', valorPrevisto: 100));
      expect(error, vm.readOnlyReason);
      expect(repo.createItemCalls, 0);
      expect(vm.changed, isFalse);

      await vm.suggest();
      expect(vm.suggestions, isNull);
    });

    test('addItem recarrega o plano e marca changed', () async {
      final repo = _FakePlanRepository();
      final vm = await _buildViewModel(planRepository: repo);
      final fetchesBefore = repo.fetchCalls;

      final error = await vm.addItem(
        const PlanItemInput(descricao: 'Carne', categoria: 'comida', valorPrevisto: 400, responsavelUserId: 'u2'),
      );

      expect(error, isNull);
      expect(repo.createItemCalls, 1);
      expect(repo.fetchCalls, fetchesBefore + 1);
      expect(vm.items.single.descricao, 'Carne');
      expect(vm.responsavelLabel(vm.items.single), 'Marina Alcantara');
      expect(vm.changed, isTrue);
    });

    test('suggest() usa nome/descrição da panela e marca todas as sugestões', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo);

      await vm.suggest();

      expect(repo.lastDescricaoEvento, 'Churrasco de formatura');
      expect(repo.lastContexto, 'Formatura da turma, sábado no sítio');
      expect(vm.suggestions!.length, 5);
      expect(vm.suggestions!.every((s) => s.selected), isTrue);
      expect(vm.suggestionIsFallback, isTrue);
      expect(vm.selectedSuggestionCount, 5);
      expect(vm.selectedSuggestionTotal, 196);
    });

    test('aceitar sugestões manda só as marcadas, com o valor editado, em lote', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo);
      await vm.suggest();

      vm.toggleSuggestion(3); // desmarca "Transporte"
      vm.setSuggestionValue(0, 250); // edita "Comida"
      expect(vm.selectedSuggestionCount, 4);

      final error = await vm.acceptSuggestions();

      expect(error, isNull);
      final bulk = repo.lastBulk!;
      expect(bulk.length, 4);
      expect(bulk.map((i) => i.descricao), isNot(contains('Transporte e combustível')));
      expect(bulk.first.descricao, 'Comida e ingredientes principais');
      expect(bulk.first.valorPrevisto, 250);
      expect(bulk.first.categoria, 'comida');
      expect(bulk.every((i) => i.responsavelUserId == null), isTrue);
      // Lista de sugestões some e o plano recarregado já tem os 4 itens.
      expect(vm.suggestions, isNull);
      expect(vm.items.length, 4);
      expect(vm.changed, isTrue);
    });

    test('aceitar sem nenhuma marcada não chama a API', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo);
      await vm.suggest();
      for (var i = 0; i < 5; i++) {
        vm.toggleSuggestion(i);
      }

      final error = await vm.acceptSuggestions();

      expect(error, isNotNull);
      expect(repo.lastBulk, isNull);
      expect(vm.suggestions, isNotNull);
    });

    test('autoSuggest dispara a sugestão logo depois de carregar', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo, autoSuggest: true);

      expect(vm.suggestions, isNotNull);
      expect(vm.suggestions!.length, 5);
    });
  });

  // ---- Correções pós-piloto (lote A) ----------------------------------------

  group('pós-piloto', () {
    test('sem autoSuggest a sugestão não roda sozinha (A2)', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo);

      expect(vm.suggestions, isNull);
      expect(repo.lastDescricaoEvento, isNull);
    });

    test('unreservedAmount = teto - soma dos envelopes (M7)', () async {
      final snapshot = PlanSnapshot.fromJson(jsonDecode(_planJson) as Map<String, dynamic>);
      final vm = await _buildViewModel(planRepository: _FakePlanRepository(initial: snapshot));

      // orcamentoTotal 1200, somaItens 300.
      expect(vm.unreservedAmount, closeTo(900, 0.001));
    });

    test('unreservedAmount é null sem teto', () async {
      final vm = await _buildViewModel();
      expect(vm.unreservedAmount, isNull);
    });

    test('saveGroupDescription grava mantendo o nome e marca changed', () async {
      final groupRepo = _FakeGroupRepository(finalizado: false);
      final vm = PlanViewModel(
        groupId: 'g1',
        currentUserId: 'u1',
        groupRepository: groupRepo,
        planRepository: _FakePlanRepository(),
      );
      await Future<void>.delayed(Duration.zero);

      expect(vm.groupHasDescription, isTrue);
      final error = await vm.saveGroupDescription('  Aniversário, 3 pessoas  ');

      expect(error, isNull);
      expect(groupRepo.lastUpdateNome, 'Churrasco de formatura');
      expect(groupRepo.lastUpdateDescricao, 'Aniversário, 3 pessoas');
      expect(vm.group!.descricao, 'Aniversário, 3 pessoas');
      expect(vm.changed, isTrue);
    });
  });

  group('passo a passo (rascunho só grava no Salvar)', () {
    PlanSnapshot saved() => PlanSnapshot.fromJson(jsonDecode(_planJson) as Map<String, dynamic>);

    test('no rascunho, evento e reservas mudam só na tela', () async {
      final repo = _FakePlanRepository(initial: saved());
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      await vm.savePlan(dataPrevista: DateTime(2026, 11, 14), local: 'Gramado', orcamentoTotal: 600);
      await vm.addItem(const PlanItemInput(descricao: 'Pousada', categoria: 'hospedagem', valorPrevisto: 300));
      await vm.removeItem('29e4d5a6-4f06-499d-9f89-e7494a0d5538');

      expect(repo.createItemCalls, 0);
      expect(repo.updatePlanCalls, 0);
      expect(repo.deletedItems, isEmpty);
      expect(vm.items.map((i) => i.descricao), ['Pousada']);
      expect(vm.info!.local, 'Gramado');
      expect(vm.progress.somaItens, 300);
      expect(vm.unreservedAmount, 300);
      expect(vm.hasDraftChanges, isTrue);
    });

    test('Salvar manda só as diferenças e sai do rascunho', () async {
      final repo = _FakePlanRepository(initial: saved());
      final vm = await _buildViewModel(planRepository: repo);
      const existente = '29e4d5a6-4f06-499d-9f89-e7494a0d5538';

      vm.startEditing();
      await vm.savePlan(dataPrevista: DateTime(2026, 11, 14, 9), local: 'Gramado', orcamentoTotal: 600);
      await vm.editItem(existente,
          const PlanItemInput(descricao: 'Bebidas', categoria: 'bebida', valorPrevisto: 250));
      await vm.addItem(const PlanItemInput(descricao: 'Pousada', categoria: 'hospedagem', valorPrevisto: 300));
      final error = await vm.commitDraft();

      expect(error, isNull);
      expect(repo.updatePlanCalls, 1);
      expect(repo.lastPlanLocal, 'Gramado');
      expect(repo.lastPlanBudget, 600);
      expect(repo.updatedItems, [existente]);
      expect(repo.deletedItems, isEmpty);
      expect(repo.lastBulk!.map((i) => i.descricao), ['Pousada']);
      expect(vm.editing, isFalse);
      expect(vm.changed, isTrue);
    });

    test('data de término vai pro Salvar e pro contexto da IA', () async {
      final repo = _FakePlanRepository(initial: saved());
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      await vm.savePlan(dataPrevista: DateTime(2026, 11, 14), dataFim: DateTime(2026, 11, 16), local: 'Gramado');
      expect(vm.hasDraftChanges, isTrue);
      expect(vm.suggestionContext(), contains('14/11/2026 a 16/11/2026 (3 dias)'));
      await vm.commitDraft();

      expect(repo.updatePlanCalls, 1);
      expect(repo.lastPlanDataFim, DateTime(2026, 11, 16));
    });

    test('um dia só com hora do fim vai pra IA como horário', () async {
      final repo = _FakePlanRepository(initial: saved());
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      await vm.savePlan(dataPrevista: DateTime(2026, 11, 7, 19), dataFim: DateTime(2026, 11, 7, 23));
      expect(vm.suggestionContext(), contains('07/11/2026, das 19:00 às 23:00 (um dia só)'));
    });

    test('sem mudança, Salvar não escreve nada', () async {
      final repo = _FakePlanRepository(initial: saved());
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      expect(vm.hasDraftChanges, isFalse);
      await vm.commitDraft();

      expect(repo.updatePlanCalls, 0);
      expect(repo.updatedItems, isEmpty);
      expect(repo.lastBulk, isNull);
    });

    test('sugestões aceitas no rascunho entram na lista sem chamar a API', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      await vm.suggest();
      vm.toggleSuggestion(4);
      final error = await vm.acceptSuggestions();

      expect(error, isNull);
      expect(repo.lastBulk, isNull);
      expect(vm.items.length, 4);
      expect(vm.suggestions, isNull);
    });

    test('a IA recebe data, local, teto e o que já foi reservado', () async {
      final repo = _FakePlanRepository(suggestion: _fallbackSuggestion);
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      await vm.savePlan(dataPrevista: DateTime(2026, 11, 14), local: 'Gramado', orcamentoTotal: 600);
      await vm.addItem(const PlanItemInput(descricao: 'Pousada', categoria: 'hospedagem', valorPrevisto: 300));
      await vm.suggest();

      expect(repo.lastContexto, contains('Formatura da turma, sábado no sítio'));
      expect(repo.lastContexto, contains('Data do evento: 14/11/2026 (um dia só).'));
      expect(repo.lastContexto, contains('Local: Gramado.'));
      expect(repo.lastContexto, contains('Orçamento total: R\$ 600,00.'));
      expect(repo.lastContexto, contains('Pousada (R\$ 300,00)'));
    });

    test('descartar volta ao que está gravado', () async {
      final repo = _FakePlanRepository(initial: saved());
      final vm = await _buildViewModel(planRepository: repo);

      vm.startEditing();
      await vm.removeItem('29e4d5a6-4f06-499d-9f89-e7494a0d5538');
      vm.discardDraft();

      expect(vm.items.length, 1);
      expect(vm.editing, isFalse);
    });
  });
}
