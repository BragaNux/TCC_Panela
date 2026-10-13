import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../auth/data/token_storage.dart';
import 'receipt_models.dart';

/// "Ler cupom": `POST /api/ai/group/{groupId}/receipt` (multipart, campo
/// `file`). O backend aceita JPEG/PNG/WebP de até [maxBytes] e detecta o
/// tipo pelos bytes, então o arquivo vai como `application/octet-stream`.
///
/// `ApiClient` só fala JSON, então o envio usa `http.MultipartRequest` +
/// [TokenStorage] direto, no mesmo espírito de `ProfileRepository.uploadPhoto`.
/// Erros saem como [ApiException] com o `statusCode` (o viewmodel traduz:
/// 422 usa a mensagem do backend, 503 "indisponível", 502/rede "tente de
/// novo"); falha de rede/tempo esgotado sai **sem** `statusCode`.
class ReceiptRepository {
  ReceiptRepository({http.Client Function()? clientFactory, TokenStorage? tokenStorage})
      : _clientFactory = clientFactory ?? http.Client.new,
        _tokenStorage = tokenStorage ?? TokenStorage();

  /// Limite do backend (`AiController.ReceiptMaxBytes`).
  static const maxBytes = 5000000;

  /// A leitura com IA leva alguns segundos; passou disso, desiste.
  static const timeout = Duration(seconds: 60);

  /// Um cliente por leitura: fechar o cliente é o que aborta a requisição em
  /// andamento quando a pessoa toca "Cancelar".
  final http.Client Function() _clientFactory;
  final TokenStorage _tokenStorage;

  /// [cancel] completando no meio do envio aborta a requisição (lança
  /// [ReceiptCancelled]).
  Future<ReceiptReading> readReceipt({
    required String groupId,
    required Uint8List bytes,
    String filename = 'cupom.jpg',
    Future<void>? cancel,
  }) async {
    final session = await _tokenStorage.read();
    final uri = Uri.parse('${ApiConfig.baseUrl}/api/ai/group/$groupId/receipt');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename))
      ..headers.addAll({
        if (session != null) 'Authorization': 'Bearer ${session.token}',
      });

    final client = _clientFactory();
    var cancelled = false;
    unawaited(cancel?.then((_) {
      cancelled = true;
      client.close();
    }));

    http.Response response;
    try {
      final streamed = await client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } catch (_) {
      if (cancelled) throw const ReceiptCancelled();
      throw const ApiException('Não foi possível conectar ao servidor. Verifique sua conexão.');
    } finally {
      client.close();
    }
    if (cancelled) throw const ReceiptCancelled();

    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return ReceiptReading.fromJson(decoded);
      throw ApiException('Resposta inesperada do servidor.', statusCode: response.statusCode);
    }

    final message = decoded is Map<String, dynamic> ? decoded['message'] as String? : null;
    throw ApiException(message ?? 'Erro inesperado (${response.statusCode})', statusCode: response.statusCode);
  }
}

/// A pessoa tocou "Cancelar" enquanto a leitura estava em andamento.
class ReceiptCancelled implements Exception {
  const ReceiptCancelled();
}
