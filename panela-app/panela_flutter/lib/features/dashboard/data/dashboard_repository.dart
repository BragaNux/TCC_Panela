import '../../../core/network/api_client.dart';
import 'dashboard_models.dart';

/// Endpoints exclusivos da tela Início (1a), via [ApiClient]. As panelas
/// abertas vêm de `GroupRepository` (reuso da feature `groups`) e o acerto
/// "marcar como pago" de `ExpenseRepository` (feature `expenses`).
class DashboardRepository {
  DashboardRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// `GET /api/reports/me/summary` — saldo consolidado do usuário logado
  /// (só panelas ativas e não finalizadas).
  Future<BalanceSummary> fetchSummary() async {
    final data = await _client.get('/api/reports/me/summary') as Map<String, dynamic>;
    return BalanceSummary.fromJson(data);
  }

  /// `GET /api/notifications/unread-count` → `{ count }`.
  Future<int> fetchUnreadCount() async {
    final data = await _client.get('/api/notifications/unread-count') as Map<String, dynamic>;
    return (data['count'] as num? ?? 0).toInt();
  }
}
