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
