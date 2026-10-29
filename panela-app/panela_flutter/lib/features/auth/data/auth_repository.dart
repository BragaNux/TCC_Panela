import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../legal/legal_texts.dart';
import 'auth_models.dart';

/// Chama os endpoints `/api/auth/*` do backend C#. Lança [AuthException]
/// com a mensagem que a API devolve (`{ "message": "..." }`) em erros de
/// negócio (400/401); qualquer outra coisa (rede, 500) vira uma mensagem
/// genérica.
class AuthRepository {
  AuthRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<AuthResult> login({required String email, required String password}) async {
    final response = await _post('/api/auth/login', {
      'email': email,
      'password': password,
    });
    return AuthResult.fromJson(response);
  }

  Future<AuthResult> register({
    required String nome,
    required String email,
    required String password,
    String? chavePix,
    bool aceitouTermos = false,
  }) async {
    // LGPD: o servidor recusa o cadastro sem o aceite e grava a versão.
    final response = await _post('/api/auth/register', {
      'nome': nome,
      'email': email,
      'password': password,
      'chavePix': chavePix,
      'aceitouTermos': aceitouTermos,
      'versaoTermos': termosVersao,
    });
    return AuthResult.fromJson(response);
  }

  /// "Continuar com Google": troca o ID token do Google por uma sessão do
  /// Panela. Conta nova sem [aceitouTermos] volta com
  /// `AuthException(code: 'termos_necessarios')`.
  Future<AuthResult> loginWithGoogle({required String idToken, bool aceitouTermos = false}) async {
    final response = await _post('/api/auth/google', {
      'idToken': idToken,
      'aceitouTermos': aceitouTermos,
      'versaoTermos': aceitouTermos ? termosVersao : null,
    });
    return AuthResult.fromJson(response);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    http.Response response;
    try {
      response = await _client.post(
        _uri(path),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    } catch (_) {
      throw const AuthException('Não foi possível conectar ao servidor. Verifique sua conexão.');
    }

    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded['message'] as String?;
    throw AuthException(message ?? 'Erro inesperado (${response.statusCode})', code: decoded['code'] as String?);
  }
}
