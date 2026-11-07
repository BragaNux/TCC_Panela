import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/push/push_service.dart';
import '../../data/auth_models.dart';
import '../../data/auth_repository.dart';
import '../../data/google_auth_client.dart';
import '../../data/token_storage.dart';
import '../../../legal/ai_consent.dart';
import '../../../onboarding/guide/guide.dart';

/// Como terminou o "Continuar com Google".
enum GoogleLoginOutcome {
  signedIn,

  /// Fechou a escolha de conta: nada a mostrar.
  canceled,

  /// Conta nova: a tela mostra os Termos e chama
  /// [AuthViewModel.acceptTermsAndContinueWithGoogle].
  needsTerms,

  /// Erro, já em [AuthViewModel.errorMessage].
  failed,
}

enum AuthStatus {
  /// Ainda checando se existe uma sessão salva.
  bootstrapping,
  authenticated,
  unauthenticated,
}

/// ViewModel do fluxo de auth (login/registro/logout + sessão persistida).
/// `RootShell` só aparece quando [status] é [AuthStatus.authenticated].
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthRepository? repository, TokenStorage? storage, GoogleAuthClient? google})
      : _repository = repository ?? AuthRepository(),
        _storage = storage ?? TokenStorage(),
        _google = google ?? GoogleAuthClient() {
    _bootstrap();
  }

  final AuthRepository _repository;
  final TokenStorage _storage;
  final GoogleAuthClient _google;

  /// Token do Google guardado entre o "precisa aceitar os Termos" e o aceite
  /// (vale ~1 h, a pessoa não escolhe a conta duas vezes).
  String? _pendingGoogleToken;

  AuthStatus _status = AuthStatus.bootstrapping;
  AuthStatus get status => _status;

  AppUser? _user;
  AppUser? get user => _user;

  bool _submitting = false;
  bool get submitting => _submitting;

  /// "Continuar com Google" em andamento (separado de [submitting] pra não
  /// girar o botão do e-mail e senha junto).
  bool _googleBusy = false;
  bool get googleBusy => _googleBusy;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> _bootstrap() async {
    final saved = await _storage.read();
    _user = saved?.user;
    _status = saved != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
    // Já logado ao abrir: garante o token de push atualizado no backend.
    if (saved != null) unawaited(PushService.instance.registerDevice());
  }

  Future<bool> login({required String email, required String password}) {
    return _submit(() => _repository.login(email: email, password: password));
  }

  Future<bool> register({
    required String nome,
    required String email,
    required String password,
    String? chavePix,
    bool aceitouTermos = false,
  }) {
    return _submit(() => _repository.register(
          nome: nome,
          email: email,
          password: password,
          chavePix: chavePix,
          aceitouTermos: aceitouTermos,
        ));
  }

  /// "Continuar com Google": escolhe a conta, troca o token por uma sessão.
  /// Conta que já existe (inclusive criada com senha, mesmo e-mail) entra
  /// direto; conta nova volta [GoogleLoginOutcome.needsTerms].
  Future<GoogleLoginOutcome> loginWithGoogle() async {
    _googleBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final token = await _google.idToken();
      if (token == null) return GoogleLoginOutcome.canceled;
      _pendingGoogleToken = token;
      return await _googleSession(token, aceitouTermos: false);
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return GoogleLoginOutcome.failed;
    } finally {
      _googleBusy = false;
      notifyListeners();
    }
  }

  /// Depois que a pessoa aceitou os Termos na tela: cria a conta.
  Future<GoogleLoginOutcome> acceptTermsAndContinueWithGoogle() async {
    final token = _pendingGoogleToken;
    if (token == null) return loginWithGoogle();
    _googleBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await _googleSession(token, aceitouTermos: true);
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return GoogleLoginOutcome.failed;
    } finally {
      _googleBusy = false;
      notifyListeners();
    }
  }

  Future<GoogleLoginOutcome> _googleSession(String token, {required bool aceitouTermos}) async {
    try {
      final result = await _repository.loginWithGoogle(idToken: token, aceitouTermos: aceitouTermos);
      _pendingGoogleToken = null;
      await _storage.save(result);
      _user = result.user;
      _status = AuthStatus.authenticated;
      unawaited(PushService.instance.registerDevice());
      return GoogleLoginOutcome.signedIn;
    } on AuthException catch (e) {
      if (e.code == 'termos_necessarios') return GoogleLoginOutcome.needsTerms;
      rethrow;
    }
  }

  Future<bool> _submit(Future<AuthResult> Function() action) async {
    _submitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await action();
      await _storage.save(result);
      _user = result.user;
      _status = AuthStatus.authenticated;
      unawaited(PushService.instance.registerDevice());
      return true;
    } on AuthException catch (e) {
      // O backend escreve "Email"; o resto do app usa "E-mail".
      _errorMessage = e.message.replaceAll(RegExp(r'\bEmail\b'), 'E-mail');
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  /// Some com a mensagem de erro do último login/registro — ex: ao trocar
  /// entre as abas "Entrar"/"Criar conta" (o erro de uma não vale pra outra).
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    // Antes de apagar a sessão: a chamada que tira o aparelho precisa do token.
    await PushService.instance.unregisterDevice();
    await _google.signOut();
    await _storage.clear();
    AiConsent.reset();
    GuideController.instance.stop();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  /// Atualiza a sessão inteira (token + usuário) depois de uma chamada que
  /// devolve um `AuthResponseDto` novo (ex: `PUT /api/auth/profile`, tela
  /// Perfil) — mantém o app logado sem precisar de um novo login manual.
  Future<void> updateSession(AuthResult result) async {
    await _storage.save(result);
    _user = result.user;
    notifyListeners();
  }

  /// Atualiza só o usuário salvo localmente, mantendo o token atual — usado
  /// por chamadas que não devolvem um token novo (ex: `PUT /api/auth/password`,
  /// que só confirma sucesso; a tela Perfil reflete `passwordChangedAt`
  /// localmente em vez de esperar o próximo login).
  Future<void> updateUser(AppUser user) async {
    final saved = await _storage.read();
    final token = saved?.token;
    if (token == null) return;
    await updateSession(AuthResult(token: token, user: user));
  }
}
