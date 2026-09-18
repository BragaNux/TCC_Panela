import '../../../core/network/api_client.dart';
import 'notification_models.dart';

/// Chama `/api/notifications/*` do backend C# via [ApiClient]. Aceitar o
/// convite de panela fica em `GroupRepository.acceptInvite` (é endpoint de
/// `/api/groups`, reuso da feature `groups`).
class NotificationRepository {
  NotificationRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// `GET /api/notifications?limit=N` — já vem em ordem decrescente de
  /// `createdAt` (`NotificationService.ListAsync`); o backend limita a 200.
  Future<List<AppNotification>> fetchNotifications({int limit = 50}) async {
    final data = await _client.get('/api/notifications?limit=$limit') as List<dynamic>;
    return data.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `GET /api/notifications/unread-count` → `{ count }`.
  Future<int> fetchUnreadCount() async {
    final data = await _client.get('/api/notifications/unread-count') as Map<String, dynamic>;
    return (data['count'] as num? ?? 0).toInt();
  }

  /// `POST /api/notifications/mark-read` com `{ "ids": [...] }`; `ids`
  /// nulo = **todas** as do usuário (`MarkReadDto(Guid[]? Ids)`). Devolve
  /// `{ ok: true }` — ignorado.
  Future<void> markRead({List<String>? ids}) {
    return _client.post('/api/notifications/mark-read', {'ids': ids});
  }
}
