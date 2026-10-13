import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../groups/data/group_models.dart';
import '../../../groups/data/group_repository.dart';
import '../../data/plan_models.dart';
import '../../data/plan_repository.dart';

/// Uma sugestão da IA na lista "aceitar/editar" da `PlanScreen`: começa
/// marcada, com o valor sugerido; o usuário pode desmarcar ou trocar o valor
/// antes de "Adicionar N itens".
class SuggestionDraft {
  SuggestionDraft({
    required this.descricao,
    required this.categoria,
    required this.valorPrevisto,
    required this.justificativa,
    this.selected = true,
  });

  final String descricao;
  final String categoria;
  double valorPrevisto;
  final String justificativa;
  bool selected;

  PlanItemInput toInput() => PlanItemInput(descricao: descricao, categoria: categoria, valorPrevisto: valorPrevisto);
}

/// Estado + lógica da `PlanScreen` (RF03). Carrega grupo + membros ativos +
/// planejamento em paralelo e expõe as ações de escrita (cabeçalho, itens,
/// sugestão/aceite em lote). Toda escrita recarrega o `GET .../plan` depois,
/// porque só ele traz o `progresso` recalculado (os endpoints de item
/// devolvem só o item).
class PlanViewModel extends ChangeNotifier {
  PlanViewModel({
    required this.groupId,
    required this.currentUserId,
    this.autoSuggest = false,
    PlanRepository? planRepository,
    GroupRepository? groupRepository,
  })  : _planRepository = planRepository ?? PlanRepository(),
        _groupRepository = groupRepository ?? GroupRepository() {
    load();
  }

  final String groupId;
  final String currentUserId;

  /// Dispara `suggest()` assim que a tela carrega. Desde o piloto de
  /// usabilidade (A2) nenhuma tela passa `true` — o card "Planejar com IA"
  /// só abre a tela e a pessoa pede a sugestão lá dentro. Mantido para uso
  /// futuro (ex.: atalho explícito "sugerir agora").
  final bool autoSuggest;

  final PlanRepository _planRepository;
  final GroupRepository _groupRepository;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  Group? group;
  List<GroupMember> members = [];
  PlanSnapshot plan = PlanSnapshot.empty;

  /// Alguma escrita teve sucesso desde que a tela abriu — quem abriu a
  /// `PlanScreen` (1b) usa isso pra recarregar ao voltar (`pop(changed)`).
  bool changed = false;

  bool saving = false;

  bool suggesting = false;
  String? suggestError;
  List<SuggestionDraft>? suggestions;
  bool suggestionIsFallback = false;

  bool _autoSuggestDone = false;

  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _groupRepository.fetchGroup(groupId),
        _groupRepository.fetchMembers(groupId),
        _planRepository.fetchPlan(groupId),
      ]);
      group = results[0] as Group;
      members = (results[1] as List<GroupMember>).where((m) => m.isActive).toList();
      plan = results[2] as PlanSnapshot;
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : 'Não foi possível carregar o planejamento.';
      status = LoadStatus.error;
    }
    notifyListeners();

    if (status == LoadStatus.loaded && autoSuggest && !_autoSuggestDone && !readOnly) {
      _autoSuggestDone = true;
      await suggest();
    }
  }

  // ---- Derivados -----------------------------------------------------------

  /// Panela finalizada: o backend rejeita qualquer escrita (400), então a
  /// tela desabilita os botões e mostra o motivo.
  bool get readOnly => group?.finalizado ?? false;

  String? get readOnlyReason =>
      readOnly ? 'Panela encerrada — o planejamento fica só pra consulta.' : null;

  List<PlanItem> get items => plan.itens;
  PlanInfo? get info => plan.plano;
  PlanProgress get progress => plan.progresso;

  double get planejadoTotal => plan.planejadoTotal;
  double get realizadoTotal => plan.realizadoTotal;
  bool get estourou => plan.estourou;
  bool get hasContent => plan.hasContent;

  /// Parte do teto (`orcamentoTotal`) que ainda não foi reservada em
  /// envelopes — `null` sem teto definido ou quando os envelopes já cobrem
  /// o teto todo (M7 do piloto: nada na tela falava em "reservar").
  double? get unreservedAmount {
    final teto = info?.orcamentoTotal;
    if (teto == null || teto <= 0) return null;
    final rest = teto - progress.somaItens;
    return rest > 0.009 ? rest : null;
  }

  /// A IA de sugestão usa o nome e a descrição da panela; sem descrição a
  /// sugestão tende a sair genérica (A2 do piloto) — a tela avisa.
  bool get groupHasDescription => (group?.descricao ?? '').trim().isNotEmpty;

  /// Nome de exibição do responsável: "Você" pro usuário logado, senão o
  /// nome que a API já devolve junto do item.
  String? responsavelLabel(PlanItem item) {
    if (item.responsavelUserId == null) return null;
    if (item.responsavelUserId == currentUserId) return 'Você';
    return item.responsavelNome ?? _memberName(item.responsavelUserId!);
  }

  String _memberName(String userId) {
    for (final m in members) {
      if (m.userId == userId) return m.nome;
    }
    return 'Desconhecido';
  }

  // ---- Escrita -----------------------------------------------------------

  /// Executa uma escrita e recarrega o plano. Devolve a mensagem de erro
  /// (pronta pra mostrar) ou `null` em caso de sucesso.
  Future<String?> _write(Future<void> Function() action) async {
    if (readOnly) return readOnlyReason;
    saving = true;
    notifyListeners();
    try {
      await action();
      plan = await _planRepository.fetchPlan(groupId);
      changed = true;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível salvar. Tente de novo.';
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<String?> savePlan({DateTime? dataPrevista, String? local, double? orcamentoTotal}) {
    return _write(() async {
      await _planRepository.updatePlan(
        groupId,
        dataPrevista: dataPrevista,
        local: local,
        orcamentoTotal: orcamentoTotal,
      );
    });
  }

  /// Grava a descrição da panela (`PUT /api/groups/{id}`, mantendo o nome) —
  /// é o contexto que a IA de sugestão usa. Devolve a mensagem de erro ou
  /// `null`. Marca [changed] pra 1b recarregar a panela ao voltar.
  Future<String?> saveGroupDescription(String descricao) async {
    final g = group;
    if (g == null) return 'Panela não carregada.';
    if (readOnly) return readOnlyReason;
    saving = true;
    notifyListeners();
    try {
      group = await _groupRepository.updateGroup(groupId, nome: g.nome, descricao: descricao.trim());
      changed = true;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível salvar a descrição. Tente de novo.';
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<String?> addItem(PlanItemInput input) {
    return _write(() => _planRepository.createItem(groupId, input));
  }

  Future<String?> editItem(String itemId, PlanItemInput input) {
    return _write(() => _planRepository.updateItem(groupId, itemId, input));
  }

  Future<String?> removeItem(String itemId) {
    return _write(() => _planRepository.deleteItem(groupId, itemId));
  }

  // ---- Sugestão por IA -----------------------------------------------------

  /// `descricaoEvento` = nome da panela e `contextoAdicional` = descrição da
  /// panela (decisão da spec: não pedimos texto extra ao usuário).
  Future<void> suggest() async {
    if (readOnly || suggesting) return;
    suggesting = true;
    suggestError = null;
    notifyListeners();

    try {
      final g = group;
      final result = await _planRepository.suggestItems(
        groupId,
        descricaoEvento: g?.nome ?? 'Evento',
        contextoAdicional: (g?.descricao ?? '').trim().isEmpty ? null : g!.descricao.trim(),
      );
      suggestions = [
        for (final s in result.itens)
          SuggestionDraft(
            descricao: s.descricao,
            categoria: s.categoria,
            valorPrevisto: s.valorPrevisto,
            justificativa: s.justificativa,
          ),
      ];
      suggestionIsFallback = result.isFallback;
    } on ApiException catch (e) {
      suggestError = e.message;
    } catch (_) {
      suggestError = 'Não foi possível gerar sugestões agora.';
    } finally {
      suggesting = false;
      notifyListeners();
    }
  }

  void toggleSuggestion(int index) {
    final list = suggestions;
    if (list == null || index < 0 || index >= list.length) return;
    list[index].selected = !list[index].selected;
    notifyListeners();
  }

  void setSuggestionValue(int index, double value) {
    final list = suggestions;
    if (list == null || index < 0 || index >= list.length) return;
    list[index].valorPrevisto = value;
    notifyListeners();
  }

  void clearSuggestions() {
    suggestions = null;
    suggestError = null;
    notifyListeners();
  }

  int get selectedSuggestionCount => suggestions?.where((s) => s.selected).length ?? 0;

  double get selectedSuggestionTotal {
    var total = 0.0;
    for (final s in suggestions ?? const <SuggestionDraft>[]) {
      if (s.selected) total += s.valorPrevisto;
    }
    return total;
  }

  /// `POST .../items/bulk` só com as sugestões marcadas (e com os valores
  /// editados). Limpa a lista de sugestões ao gravar com sucesso.
  Future<String?> acceptSuggestions() async {
    final selected = suggestions?.where((s) => s.selected).map((s) => s.toInput()).toList() ?? [];
    if (selected.isEmpty) return 'Marque ao menos um item.';
    final error = await _write(() => _planRepository.createItemsBulk(groupId, selected));
    if (error == null) {
      suggestions = null;
      suggestionIsFallback = false;
      notifyListeners();
    }
    return error;
  }
}
