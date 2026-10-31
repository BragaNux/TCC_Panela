import '../../../core/network/api_client.dart';
import 'person_models.dart';

/// Busca e perfil de pessoas (`/api/users/lookup` e `/api/users/{id}/card`).
class PeopleRepository {
  PeopleRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  /// Pessoa com esse e-mail. `404` (ninguém usa o Panela com ele) vira
  /// `ApiException` com a mensagem pronta.
  Future<PersonCard> lookup(String email) async {
    final data =
        await _client.get('/api/users/lookup?email=${Uri.encodeQueryComponent(email.trim())}') as Map<String, dynamic>;
    return PersonCard.fromJson(data);
  }

  Future<PersonCard> fetchCard(String userId) async {
    final data = await _client.get('/api/users/$userId/card') as Map<String, dynamic>;
    return PersonCard.fromJson(data);
  }
}
