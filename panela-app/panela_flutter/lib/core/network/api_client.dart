import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../features/auth/data/token_storage.dart';
import '../config/api_config.dart';

/// Erro de negócio/rede vindo de uma chamada autenticada. Mensagem já pronta
/// pra mostrar pro usuário (a API devolve `{ "message": "..." }` em erros de
/// negócio 400/401/404; qualquer outra coisa vira mensagem genérica).
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Cliente HTTP autenticado compartilhado por todas as features que
/// precisam de dado protegido por login — anexa automaticamente
/// `Authorization: Bearer <token>` a partir do que estiver salvo em
/// [TokenStorage] (a mesma sessão que o `AuthGate` usa pra decidir
/// `LoginScreen` vs `RootShell`).
///
/// `AuthRepository` continua chamando a API sem token (login/registro não
/// precisam de sessão prévia) — este cliente é só para os endpoints que
/// exigem `[Authorize]` no backend.
class ApiClient {
  ApiClient({http.Client? client, TokenStorage? tokenStorage})
      : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _client;
  final TokenStorage _tokenStorage;

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) => _send('POST', path, body);

  Future<dynamic> put(String path, [Map<String, dynamic>? body]) => _send('PUT', path, body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  /// GET de arquivo (ex.: o PDF do relatório): devolve os bytes crus. Erro
  /// vira [ApiException] com a mensagem do backend, como nos outros métodos.
  Future<Uint8List> getBytes(String path) async {
    final session = await _tokenStorage.read();
    final headers = {if (session != null) 'Authorization': 'Bearer ${session.token}'};
    http.Response response;
    try {
      response = await _client.get(_uri(path), headers: headers);
    } catch (_) {
      throw const ApiException('Não foi possível conectar ao servidor. Verifique sua conexão.');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return response.bodyBytes;
    String? message;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) message = decoded['message'] as String?;
    } catch (_) {}
    throw ApiException(message ?? 'Erro inesperado (${response.statusCode})', statusCode: response.statusCode);
  }

  Future<dynamic> _send(String method, String path, [Map<String, dynamic>? body]) async {
    final session = await _tokenStorage.read();
    final headers = {
      'Content-Type': 'application/json',
      if (session != null) 'Authorization': 'Bearer ${session.token}',
    };
    final encodedBody = body == null ? null : jsonEncode(body);

    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client.get(_uri(path), headers: headers);
        case 'POST':
          response = await _client.post(_uri(path), headers: headers, body: encodedBody);
        case 'PUT':
          response = await _client.put(_uri(path), headers: headers, body: encodedBody);
        case 'DELETE':
          response = await _client.delete(_uri(path), headers: headers);
        default:
          throw UnsupportedError('Método HTTP não suportado: $method');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Não foi possível conectar ao servidor. Verifique sua conexão.');
    }

    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    // Erros de negócio normalmente vêm como `{ "message": "..." }`, mas alguns
    // endpoints devolvem `BadRequest("texto puro")` (ex: escrita no
    // planejamento de uma panela finalizada, `PlanController`) — nesse caso
    // o corpo é `text/plain` e o `jsonDecode` acima falha. Aproveita o texto
    // cru como mensagem em vez de cair no "Erro inesperado" genérico.
    String? message;
    if (decoded is Map<String, dynamic>) {
      message = decoded['message'] as String?;
    } else if (decoded is String) {
      message = decoded;
    } else if (decoded == null) {
      final raw = response.body.trim();
      final isPlainText = raw.isNotEmpty && raw.length <= 300 && !raw.startsWith('<') && !raw.startsWith('{');
      if (isPlainText) message = raw;
    }
    throw ApiException(
      message ?? 'Erro inesperado (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }
}
