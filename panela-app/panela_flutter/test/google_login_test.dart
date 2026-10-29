// "Continuar com Google" no AuthViewModel, sem o Google de verdade: a escolha
// de conta e o servidor são falsos.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/features/auth/data/auth_models.dart';
import 'package:panela_flutter/features/auth/data/auth_repository.dart';
import 'package:panela_flutter/features/auth/data/google_auth_client.dart';
import 'package:panela_flutter/features/auth/presentation/viewmodels/auth_viewmodel.dart';

class _FakeGoogle extends GoogleAuthClient {
  _FakeGoogle(this.token);
  final String? token;
  int calls = 0;

  @override
  Future<String?> idToken() async {
    calls++;
    return token;
  }

  @override
  Future<void> signOut() async {}
}

class _FakeRepo extends AuthRepository {
  _FakeRepo({required this.contaExiste});
  final bool contaExiste;
  final chamadas = <(String, bool)>[];

  @override
  Future<AuthResult> loginWithGoogle({required String idToken, bool aceitouTermos = false}) async {
    chamadas.add((idToken, aceitouTermos));
    if (!contaExiste && !aceitouTermos) {
      throw const AuthException('Aceite os Termos.', code: 'termos_necessarios');
    }
    return AuthResult(
      token: 'sessao',
      user: AppUser(id: 'u1', nome: 'Bea', email: 'bea@gmail.com', createdAt: DateTime(2026, 10, 29)),
    );
  }
}

Future<AuthViewModel> _vm(_FakeRepo repo, _FakeGoogle google) async {
  final vm = AuthViewModel(repository: repo, google: google);
  await Future<void>.delayed(Duration.zero);
  return vm;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('fechar a escolha de conta não chama o servidor', () async {
    final repo = _FakeRepo(contaExiste: true);
    final vm = await _vm(repo, _FakeGoogle(null));

    expect(await vm.loginWithGoogle(), GoogleLoginOutcome.canceled);
    expect(repo.chamadas, isEmpty);
    expect(vm.status, AuthStatus.unauthenticated);
  });

  test('conta que já existe entra direto', () async {
    final repo = _FakeRepo(contaExiste: true);
    final vm = await _vm(repo, _FakeGoogle('tok'));

    expect(await vm.loginWithGoogle(), GoogleLoginOutcome.signedIn);
    expect(repo.chamadas, [('tok', false)]);
    expect(vm.status, AuthStatus.authenticated);
  });

  test('conta nova pede os Termos e, depois do aceite, usa o mesmo token', () async {
    final repo = _FakeRepo(contaExiste: false);
    final google = _FakeGoogle('tok');
    final vm = await _vm(repo, google);

    expect(await vm.loginWithGoogle(), GoogleLoginOutcome.needsTerms);
    expect(vm.status, AuthStatus.unauthenticated);
    expect(await vm.acceptTermsAndContinueWithGoogle(), GoogleLoginOutcome.signedIn);

    expect(repo.chamadas, [('tok', false), ('tok', true)]);
    expect(google.calls, 1);
    expect(vm.status, AuthStatus.authenticated);
  });
}
