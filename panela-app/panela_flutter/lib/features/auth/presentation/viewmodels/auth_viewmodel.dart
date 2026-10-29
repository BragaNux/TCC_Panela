import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/push/push_service.dart';
import '../../data/auth_models.dart';
import '../../data/auth_repository.dart';
import '../../data/token_storage.dart';

enum AuthStatus {
  /// Ainda checando se existe uma sessão salva.
  bootstrapping,
  authenticated,
  unauthenticated,
}

/// ViewModel do fluxo de auth (login/registro/logout + sessão persistida).
/// `RootShell` só aparece quando [status] é [AuthStatus.authenticated].
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({AuthRepository? repository, TokenStorage? storage})
      : _repository = repository ?? AuthRepository(),
        _storage = storage ?? TokenStorage() {
    _bootstrap();
  }

  final AuthRepository _repository;
  final TokenStorage _storage;

  AuthStatus _status = AuthStatus.bootstrapping;
  AuthStatus get status => _status;

  AppUser? _user;
  AppUser? get user => _user;

  bool _submitting = false;
  bool get submitting => _submitting;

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
    await _storage.clear();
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
