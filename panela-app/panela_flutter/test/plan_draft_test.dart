// Rascunho do planejamento guardado no aparelho (teste de usabilidade,
// 02/11: um participante preencheu o planejamento, saiu da tela e foi pra
// próxima tarefa achando que tinha salvo; nada chegou ao servidor).
//
// Cobre: o rascunho sobrevive a fechar a tela (e a um viewmodel novo, como
// depois de o Android matar o app), é retomado ao reabrir, some ao salvar ou
// descartar, e sair da 1a etapa com algo só digitado agora pergunta antes.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/planning/data/plan_draft_store.dart';
import 'package:panela_flutter/features/planning/data/plan_models.dart';
import 'package:panela_flutter/features/planning/data/plan_repository.dart';
import 'package:panela_flutter/features/planning/presentation/screens/plan_wizard_screen.dart';
import 'package:panela_flutter/features/planning/presentation/viewmodels/plan_viewmodel.dart';

class _FakeGroupRepository extends GroupRepository {
  @override
  Future<Group> fetchGroup(String groupId) async => Group(
    id: groupId,
    nome: 'Viagem de fim de semana',
    descricao: '',
    creatorId: 'u1',
    finalizado: false,
    criadoEm: DateTime(2026, 11, 2),
  );

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async => const [
    GroupMember(userId: 'u1', nome: 'Alex Souza', email: 'a@example.com', status: 1),
    GroupMember(userId: 'u2', nome: 'Caio Rocha', email: 'c@example.com', status: 1),
  ];
}

/// Servidor em memória: o `PUT .../plan` e o lote de reservas mudam o que o
/// próximo `GET` devolve.
class _FakePlanRepository extends PlanRepository {
  PlanSnapshot snapshot = PlanSnapshot.empty;
  int updatePlanCalls = 0;

  @override
  Future<PlanSnapshot> fetchPlan(String groupId) async => snapshot;

  @override
  Future<PlanSnapshot> updatePlan(
    String groupId, {
    DateTime? dataPrevista,
    DateTime? dataFim,
    String? local,
    double? orcamentoTotal,
  }) async {
    updatePlanCalls++;
    snapshot = PlanSnapshot(
      plano: PlanInfo(
        dataPrevista: dataPrevista,
        dataFim: dataFim,
        local: local,
        orcamentoTotal: orcamentoTotal,
        atualizadoEm: DateTime(2026, 11, 2),
      ),
      itens: snapshot.itens,
      progresso: snapshot.progresso,
    );
    return snapshot;
  }

  @override
  Future<List<PlanItem>> createItemsBulk(String groupId, List<PlanItemInput> itens) async {
    final created = [
      for (var i = 0; i < itens.length; i++)
        PlanItem(
          id: 'srv-$i',
          descricao: itens[i].descricao,
          categoria: itens[i].categoria,
          valorPrevisto: itens[i].valorPrevisto,
          valorRealizado: 0,
          despesasVinculadas: 0,
          ordem: i,
        ),
    ];
    snapshot = PlanSnapshot(
      plano: snapshot.plano,
      itens: [...snapshot.itens, ...created],
      progresso: snapshot.progresso,
    );
    return created;
  }
}

PlanViewModel _vm(_FakePlanRepository plans) =>
    PlanViewModel(groupId: 'g1', currentUserId: 'u1', planRepository: plans, groupRepository: _FakeGroupRepository());

Future<void> _loaded(PlanViewModel vm) async {
  for (var i = 0; i < 20 && vm.group == null; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

const _combustivel = PlanItemInput(descricao: 'Combustível', categoria: 'transporte', valorPrevisto: 200);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('rascunho guardado volta num viewmodel novo (app reaberto) e some ao salvar', () async {
    final plans = _FakePlanRepository();
    final first = _vm(plans);
    await _loaded(first);
    first.startEditing();
    await first.savePlan(dataPrevista: DateTime(2026, 11, 14), orcamentoTotal: 600);
    await first.addItem(_combustivel);
    await first.persistDraft(step: 1, form: const {'budget': '600,00'}, dirty: true);
    first.discardDraft();
    expect(plans.updatePlanCalls, 0, reason: 'nada vai pro servidor antes de salvar');

    final second = _vm(plans);
    await _loaded(second);
    expect(second.hasStoredDraft, isTrue);
    second.startEditing();
    final resumed = await second.resumeStoredDraft();
    expect(resumed?['step'], 1);
    expect(second.info?.orcamentoTotal, 600);
    expect(second.info?.dataPrevista, DateTime(2026, 11, 14));
    expect(second.items.single.descricao, 'Combustível');
    expect(second.items.single.valorPrevisto, 200);

    expect(await second.commitDraft(), isNull);
    expect(plans.snapshot.plano?.orcamentoTotal, 600);
    expect(plans.snapshot.itens.single.valorPrevisto, 200);
    expect(second.hasStoredDraft, isFalse);
    expect(await const PlanDraftStore().exists('u1', 'g1'), isFalse);
  });

  test('sem mudança nenhuma não guarda rascunho; descartar apaga', () async {
    final plans = _FakePlanRepository();
    final vm = _vm(plans);
    await _loaded(vm);
    vm.startEditing();
    await vm.persistDraft(step: 0, form: const {}, dirty: false);
    expect(await const PlanDraftStore().exists('u1', 'g1'), isFalse);

    await vm.persistDraft(step: 0, form: const {'budget': '600,00'}, dirty: true);
    expect(await const PlanDraftStore().exists('u1', 'g1'), isTrue);
    await vm.forgetStoredDraft();
    expect(vm.hasStoredDraft, isFalse);
    expect(await const PlanDraftStore().exists('u1', 'g1'), isFalse);
  });

  test('rascunho de uma pessoa não aparece pra outra no mesmo aparelho', () async {
    await const PlanDraftStore().save('u1', 'g1', const {'step': 0});
    expect(await const PlanDraftStore().exists('u2', 'g1'), isFalse);
    expect(await const PlanDraftStore().exists('u1', 'g2'), isFalse);
  });

  testWidgets('orçamento só digitado na 1a etapa: o X pergunta, e "terminar depois" guarda e retoma', (tester) async {
    final plans = _FakePlanRepository();
    final vm = _vm(plans);
    await tester.runAsync(() => _loaded(vm));

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(onPressed: () => PlanWizardScreen.open(context, vm), child: const Text('abrir')),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, '0,00'), '60000');
    await tester.pump();

    // Antes desta mudança o X fechava sem perguntar: o digitado na 1a etapa
    // só ia pro rascunho no "Continuar".
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(find.text('Sair sem salvar?'), findsOneWidget);
    await tester.tap(find.text('Sair e terminar depois'));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
    expect(vm.hasStoredDraft, isTrue);
    expect(plans.updatePlanCalls, 0);

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('60.000'), findsOneWidget);
    expect(find.text('Você continuou de onde parou. Falta salvar na última etapa.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets("data de início no passado mostra o aviso (P9 pôs 2011)", (tester) async {
    final plans = _FakePlanRepository();
    final vm = _vm(plans);
    await tester.runAsync(() => _loaded(vm));
    await tester.runAsync(
      () => const PlanDraftStore().save("u1", "g1", const {
        "step": 0,
        "form": {
          "descricao": "",
          "local": "",
          "budget": "",
          "date": ["14", "11", "2011"],
          "time": ["", ""],
          "endDate": ["", "", ""],
          "endTime": ["", ""],
        },
        "itens": [],
      }),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(onPressed: () => PlanWizardScreen.open(context, vm), child: const Text("abrir")),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text("abrir"));
    await tester.pumpAndSettle();
    expect(find.text("Essa data já passou. Confira o ano."), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
