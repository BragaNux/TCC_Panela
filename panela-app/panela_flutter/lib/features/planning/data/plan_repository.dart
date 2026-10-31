import '../../../core/network/api_client.dart';
import 'plan_models.dart';

/// Chama `/api/groups/{groupId}/plan*` e `POST /api/ai/group/{groupId}/plan/items`
/// (RF03), todos autenticados via [ApiClient].
///
/// Erros: 403 `{"message": "Você não é membro ativo desta panela"}`; escrita
/// em panela finalizada devolve 400 com **texto puro** (não JSON) — `ApiClient`
/// já usa o corpo cru como mensagem nesse caso; validação → 400
/// `{"message": "..."}`.
class PlanRepository {
  PlanRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  String _base(String groupId) => '/api/groups/$groupId/plan';

  /// `GET .../plan` — sempre 200 pra membro ativo, mesmo sem nada planejado
  /// (`plano: null`, `itens: []`).
  Future<PlanSnapshot> fetchPlan(String groupId) async {
    final data = await _client.get(_base(groupId)) as Map<String, dynamic>;
    return PlanSnapshot.fromJson(data);
  }

  /// `PUT .../plan` — upsert do cabeçalho (todos os campos opcionais; `null`
  /// limpa). Devolve o mesmo shape do `GET`.
  Future<PlanSnapshot> updatePlan(
    String groupId, {
    DateTime? dataPrevista,
    DateTime? dataFim,
    String? local,
    double? orcamentoTotal,
  }) async {
    final data = await _client.put(_base(groupId), {
      'dataPrevista': dataPrevista?.toUtc().toIso8601String(),
      'dataFim': dataFim?.toUtc().toIso8601String(),
      'local': local,
      'orcamentoTotal': orcamentoTotal,
    }) as Map<String, dynamic>;
    return PlanSnapshot.fromJson(data);
  }

  Future<PlanItem> createItem(String groupId, PlanItemInput input) async {
    final data = await _client.post('${_base(groupId)}/items', input.toJson()) as Map<String, dynamic>;
    return PlanItem.fromJson(data);
  }

  /// `PUT .../items/{itemId}` — substituição completa do item.
  Future<PlanItem> updateItem(String groupId, String itemId, PlanItemInput input) async {
    final data = await _client.put('${_base(groupId)}/items/$itemId', input.toJson()) as Map<String, dynamic>;
    return PlanItem.fromJson(data);
  }

  /// `DELETE .../items/{itemId}` → 204. Despesas vinculadas continuam
  /// existindo (FK `ON DELETE SET NULL`).
  Future<void> deleteItem(String groupId, String itemId) {
    return _client.delete('${_base(groupId)}/items/$itemId');
  }

  /// `POST .../items/bulk` — cria vários de uma vez (lote atômico no
  /// backend). Devolve os itens criados.
  Future<List<PlanItem>> createItemsBulk(String groupId, List<PlanItemInput> itens) async {
    final data = await _client.post('${_base(groupId)}/items/bulk', {
      'itens': itens.map((i) => i.toJson()).toList(),
    }) as Map<String, dynamic>;
    return (data['itens'] as List<dynamic>? ?? []).map((e) => PlanItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `POST /api/ai/group/{groupId}/plan/items` — só sugere, nada é gravado;
  /// o cliente aceita via [createItemsBulk]. `numeroPessoas` nulo deixa o
  /// backend contar os membros ativos da panela.
  Future<PlanSuggestionResult> suggestItems(
    String groupId, {
    required String descricaoEvento,
    int? numeroPessoas,
    String? contextoAdicional,
  }) async {
    final data = await _client.post('/api/ai/group/$groupId/plan/items', {
      'descricaoEvento': descricaoEvento,
      'numeroPessoas': numeroPessoas,
      'contextoAdicional': contextoAdicional,
    }) as Map<String, dynamic>;
    return PlanSuggestionResult.fromJson(data);
  }
}
