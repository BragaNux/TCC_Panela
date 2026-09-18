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
  /// status `Pending` até a pessoa aceitar) — por isso a aba "Pessoas" da
  /// panela recém-criada pode mostrar menos gente do que foi selecionada na
  /// tela 1h, isso é esperado. Devolve o `GrupoDto` da panela criada.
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

  Future<Group> fetchGroup(String groupId) async {
    final data = await _client.get('/api/groups/$groupId') as Map<String, dynamic>;
    return Group.fromJson(data);
  }

  Future<List<GroupMember>> fetchMembers(String groupId) async {
    final data = await _client.get('/api/groups/$groupId/members') as List<dynamic>;
    return data.map((e) => GroupMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<GroupExpense>> fetchExpenses(String groupId) async {
    final data = await _client.get('/api/expenses/group/$groupId') as List<dynamic>;
    return data.map((e) => GroupExpense.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `GET /api/reports/group/{id}/balances` devolve `Dictionary<Guid,
  /// decimal>` cru (sem nome) — chave é o `userId` como string.
  Future<Map<String, double>> fetchBalances(String groupId) async {
    final data = await _client.get('/api/reports/group/$groupId/balances') as Map<String, dynamic>;
    return data.map((key, value) => MapEntry(key, (value as num).toDouble()));
  }

  Future<List<SimplifiedTransaction>> fetchSimplifiedTransactions(String groupId) async {
    final data =
        await _client.get('/api/reports/group/$groupId/simplified-transactions') as List<dynamic>;
    return data.map((e) => SimplifiedTransaction.fromJson(e as Map<String, dynamic>)).toList();
  }
}
