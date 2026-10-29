import 'package:google_sign_in/google_sign_in.dart';

import 'auth_models.dart';

/// Abre a escolha de conta do Google e devolve o ID token, que o servidor
/// confere (`POST /api/auth/google`). O destinatário do token é o cliente web
/// OAuth do projeto Firebase ([serverClientId]); o app Android é reconhecido
/// pela SHA-1 da chave cadastrada no Firebase.
class GoogleAuthClient {
  /// Cliente web OAuth do projeto Firebase "panela-babab" (não é segredo; o
  /// servidor usa o mesmo como audience).
  static const serverClientId = '141024122963-ogus61u74cd5pgv8u64l2a23v1p8p219.apps.googleusercontent.com';

  bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(serverClientId: serverClientId);
    _initialized = true;
  }

  /// O ID token da conta escolhida, ou `null` se a pessoa fechou a escolha.
  Future<String?> idToken() async {
    try {
      await _init();
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const AuthException('O Google não devolveu a confirmação da conta. Tente de novo.');
      }
      return token;
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw const AuthException('O login com Google não está configurado neste aparelho. Use e-mail e senha.');
        case GoogleSignInExceptionCode.uiUnavailable:
          throw const AuthException('Não foi possível abrir a escolha de conta do Google.');
        default:
          throw const AuthException('Não foi possível entrar com o Google. Tente de novo.');
      }
    }
  }

  /// No logout: a próxima vez mostra a escolha de conta de novo.
  Future<void> signOut() async {
    if (!_initialized) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
