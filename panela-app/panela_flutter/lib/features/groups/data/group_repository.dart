import 'dart:typed_data';

import '../../../core/network/api_client.dart';
import 'group_models.dart';

/// Chama os endpoints `/api/groups`, `/api/expenses/group/*` e
/// `/api/reports/group/*` do backend C#, todos autenticados via
/// [ApiClient] (token JWT salvo em `TokenStorage`).
class GroupRepository {
  GroupRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Group>> fetchGroups() async {
    final data = await _client.get('/api/groups') as List<dynamic>;
    return data.map((e) => Group.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `POST /api/groups` — espelha `CriarGrupoDto` (`nome`, `descricao`,
  /// `membrosUserIds`). O criador vira membro ativo automaticamente; cada id
  /// em [membrosUserIds] recebe um convite (`GroupService.ConvidarMembroAsync`,
  /// status `Pending` até a pessoa aceitar) — a aba "Pessoas" mostra esses
  /// convites como "Convite pendente" (`GET .../members` devolve os
  /// pendentes depois dos ativos). Devolve o `GrupoDto` da panela criada.
  Future<Group> createGroup({
    required String nome,
    required String descricao,
    List<String>? membrosUserIds,
  }) async {
    final data = await _client.post('/api/groups', {
      'nome': nome,
      'descricao': descricao,
      'membrosUserIds': membrosUserIds,
    }) as Map<String, dynamic>;
    return Group.fromJson(data);
  }

  /// `POST /api/groups/{id}/invite/accept` — vira o `Member` pendente do
  /// usuário logado em ativo (`GroupService.AceitarConviteAsync`). Devolve
  /// `{ message }`; `404 { message: "Convite não encontrado" }` quando não
  /// há convite pendente (já aceito/recusado) — vira `ApiException`.
  Future<void> acceptInvite(String groupId) {
    return _client.post('/api/groups/$groupId/invite/accept');
  }

  /// `PUT /api/groups/{id}` — espelha `AtualizarGrupoDto` (`nome`
  /// obrigatório, `descricao`). Usado pela `PlanScreen` pra preencher a
  /// descrição que a IA de sugestão usa como contexto.
  Future<Group> updateGroup(String groupId, {required String nome, required String descricao}) async {
    final data = await _client.put('/api/groups/$groupId', {
      'nome': nome,
      'descricao': descricao,
    }) as Map<String, dynamic>;
    return Group.fromJson(data);
  }

  Future<Group> fetchGroup(String groupId) async {
    final data = await _client.get('/api/groups/$groupId') as Map<String, dynamic>;
    return Group.fromJson(data);
  }

  /// Ativos (`status 1`) primeiro, depois os convites pendentes (`status 0`)
  /// — `GroupService.ListarMembrosAsync`. Quem precisa só dos ativos filtra
  /// com `GroupMember.isActive`.
  Future<List<GroupMember>> fetchMembers(String groupId) async {
    final data = await _client.get('/api/groups/$groupId/members') as List<dynamic>;
    return data.map((e) => GroupMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<GroupExpense>> fetchExpenses(String groupId) async {
    final data = await _client.get('/api/expenses/group/$groupId') as List<dynamic>;
    return data.map((e) => GroupExpense.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `POST /api/groups/{id}/members` com `{ userId }`: convida alguém pra
  /// panela (fica "Convite pendente" até aceitar; a pessoa recebe push).
  /// 400 se a panela está encerrada.
  Future<void> inviteMember(String groupId, String userId) {
    return _client.post('/api/groups/$groupId/members', {'userId': userId});
  }

  /// `PUT /api/groups/{id}/finalize`: encerra a panela. Só quem criou
  /// (403 pros outros) e só com ao menos uma despesa (400). Todos os membros
  /// recebem o resumo de fechamento (Novidades + push).
  Future<Group> finalizeGroup(String groupId) async {
    final data = await _client.put('/api/groups/$groupId/finalize') as Map<String, dynamic>;
    return Group.fromJson(data);
  }

  /// `GET /api/reports/group/{id}/pdf`: o relatório da panela (parcial se
  /// aberta, final se encerrada). Só membros (403).
  Future<Uint8List> downloadReport(String groupId) => _client.getBytes('/api/reports/group/$groupId/pdf');

  /// `DELETE /api/expenses/{id}` — 204; 400 ("Não foi possível remover a
  /// despesa") se a despesa não existe ou a panela está finalizada. Não há
  /// endpoint de edição: corrigir = excluir e lançar de novo.
  Future<void> deleteExpense(String expenseId) async {
    await _client.delete('/api/expenses/$expenseId');
  }

  /// `GET /api/reports/group/{id}/balances` devolve `Dictionary<Guid,
  /// decimal>` cru (sem nome) — chave é o `userId` como string.
  Future<Map<String, double>> fetchBalances(String groupId) async {
    final data = await _client.get('/api/reports/group/$groupId/balances') as Map<String, dynamic>;
    return data.map((key, value) => MapEntry(key, (value as num).toDouble()));
  }

  /// `GET /api/ai/group/{groupId}/summary` → `{ "summary": "texto" }` (RF07).
  /// O backend gera 1–2 frases com o modelo de IA configurado; sem chave de
  /// API devolve um resumo determinístico (quem recebe / quem paga) — nos
  /// dois casos é texto pronto pra exibir.
  Future<String> fetchAiSummary(String groupId) async {
    final data = await _client.get('/api/ai/group/$groupId/summary') as Map<String, dynamic>;
    return (data['summary'] as String? ?? '').trim();
  }

  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async {
    final data =
        await _client.get('/api/reports/group/$groupId/simplified-transactions') as List<dynamic>;
    return data.map((e) => SimplifiedTransaction.fromJson(e as Map<String, dynamic>)).toList();
  }
}
