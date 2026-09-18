import '../../../core/network/api_client.dart';
import 'friend_models.dart';

/// Chama os endpoints `/api/friends/*` do backend C#, todos autenticados via
/// [ApiClient] (token JWT salvo em `TokenStorage`).
class FriendRepository {
  FriendRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<List<Friend>> fetchFriends() async {
    final data = await _client.get('/api/friends/list') as List<dynamic>;
    return data.map((e) => Friend.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<FriendRequestInfo>> fetchPendingRequests() async {
    final data = await _client.get('/api/friends/pending-requests') as List<dynamic>;
    return data.map((e) => FriendRequestInfo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> acceptRequest(String requestId) {
    return _client.put('/api/friends/requests/$requestId/accept');
  }

  Future<void> rejectRequest(String requestId) {
    return _client.put('/api/friends/requests/$requestId/reject');
  }

  /// `POST /api/friends/send-request` — a API devolve `BadRequest` (com
  /// `message` de negócio) se o e-mail não existir, já forem amigos ou já
  /// houver uma solicitação pendente entre os dois; [ApiClient] converte
  /// isso num `ApiException` com a mensagem pronta pra mostrar.
  Future<void> sendRequest(String receiverEmail) {
    return _client.post('/api/friends/send-request', {'receiverEmail': receiverEmail});
  }
}
