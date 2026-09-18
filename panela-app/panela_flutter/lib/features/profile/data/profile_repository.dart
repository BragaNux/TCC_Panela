import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/auth_models.dart';
import '../../auth/data/token_storage.dart';
import 'profile_models.dart';

/// Chama os endpoints de perfil (`/api/auth/*` autenticados e
/// `/api/reports/me/profile-summary`) usados pela tela Perfil (1f).
///
/// A maioria passa por [ApiClient] (JSON autenticado); o upload de foto é a
/// exceção — `POST /api/auth/profile/photo` espera `multipart/form-data`,
/// que `ApiClient` não suporta, então usa `http` puro + [TokenStorage]
/// diretamente, no mesmo espírito de `AuthRepository`.
class ProfileRepository {
  ProfileRepository({ApiClient? client, http.Client? httpClient, TokenStorage? tokenStorage})
      : _client = client ?? ApiClient(),
        _httpClient = httpClient ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final ApiClient _client;
  final http.Client _httpClient;
  final TokenStorage _tokenStorage;

  Future<ProfileSummary> fetchSummary() async {
    final data = await _client.get('/api/reports/me/profile-summary') as Map<String, dynamic>;
    return ProfileSummary.fromJson(data);
  }

  /// `PUT /api/auth/profile` — `UpdateProfileDto` exige `nome` sempre (o
  /// backend sobrescreve o nome com o que vier aqui, mesmo que não tenha
  /// mudado), `chavePix` é opcional. Devolve token + usuário novos
  /// (`AuthResponseDto`) — quem chama deve repassar pra
  /// `AuthViewModel.updateSession`.
  Future<AuthResult> updateProfile({required String nome, String? chavePix}) async {
    final data = await _client.put('/api/auth/profile', {
      'nome': nome,
      'chavePix': chavePix,
    }) as Map<String, dynamic>;
    return AuthResult.fromJson(data);
  }

  /// `PUT /api/auth/password` — `UpdatePasswordDto` (`SenhaAtual`/`NovaSenha`).
  /// Só confirma sucesso, não devolve usuário/token novos.
  Future<void> updatePassword({required String senhaAtual, required String novaSenha}) {
    return _client.put('/api/auth/password', {
      'senhaAtual': senhaAtual,
      'novaSenha': novaSenha,
    });
  }

  /// `POST /api/auth/profile/photo` (multipart, campo `file`) — salva em
  /// `wwwroot/avatars/{userId}.jpg`, URL sempre previsível
  /// (`{baseUrl}/avatars/{userId}.jpg`), então não precisamos do valor de
  /// retorno além de confirmar sucesso.
  Future<void> uploadPhoto({required Uint8List bytes, required String filename}) async {
    final session = await _tokenStorage.read();
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/auth/profile/photo');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename))
      ..headers.addAll({
        if (session != null) 'Authorization': 'Bearer ${session.token}',
      });

    http.StreamedResponse streamed;
    try {
      streamed = await _httpClient.send(request);
    } catch (_) {
      throw const ApiException('Não foi possível conectar ao servidor. Verifique sua conexão.');
    }

    final response = await http.Response.fromStream(streamed);
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    String? message;
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) message = decoded['message'] as String?;
      } catch (_) {
        // corpo não era JSON — mantém a mensagem genérica abaixo.
      }
    }
    throw ApiException(message ?? 'Erro inesperado (${response.statusCode})', statusCode: response.statusCode);
  }
}
