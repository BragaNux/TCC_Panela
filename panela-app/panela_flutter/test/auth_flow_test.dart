// Cobre o AuthGate (LoginScreen <-> RootShell) e o fluxo de login/registro
// da LoginScreen (boas-vindas + folha do formulário), com um AuthRepository
// fake — sem bater na rede de verdade. share_preferences mockado porque o
// AuthViewModel usa TokenStorage pra persistir a sessão.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/navigation/auth_gate.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/auth/data/auth_models.dart';
import 'package:panela_flutter/features/auth/data/auth_repository.dart';
import 'package:panela_flutter/features/auth/presentation/screens/login_screen.dart';
import 'package:panela_flutter/features/auth/presentation/viewmodels/auth_viewmodel.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.shouldFail = false});

  final bool shouldFail;
  int calls = 0;
  String? lastChavePix = "não chamado";
  bool? lastAceitouTermos;

  static final _user = AppUser(
    id: 'u1',
    nome: 'Beatriz Nunes',
    email: 'bea@example.com',
    createdAt: DateTime(2026, 1, 10),
  );

  @override
  Future<AuthResult> login({required String email, required String password}) async {
    calls++;
    if (shouldFail) throw const AuthException('Email ou senha inválidos');
    return AuthResult(token: 'fake-token', user: _user);
  }

  @override
  Future<AuthResult> register({
    required String nome,
    required String email,
    required String password,
    String? chavePix,
    bool aceitouTermos = false,
  }) async {
    calls++;
    lastChavePix = chavePix;
    lastAceitouTermos = aceitouTermos;
    if (shouldFail) throw const AuthException('Email já cadastrado');
    return AuthResult(token: 'fake-token', user: _user);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget harness({bool shouldFail = false, _FakeAuthRepository? repo}) {
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(repository: repo ?? _FakeAuthRepository(shouldFail: shouldFail)),
      child: MaterialApp(theme: AppTheme.light(), home: const AuthGate()),
    );
  }

  /// Abre a folha pelo botão da boas-vindas.
  Future<void> openSheet(WidgetTester tester, {bool register = false}) async {
    await tester.tap(find.byKey(register ? LoginScreen.registerCtaKey : LoginScreen.loginCtaKey));
    await tester.pumpAndSettle();
  }

  /// Toca o botão de enviar da folha (rolando até ele antes: o scroll só
  /// vale depois do próximo quadro).
  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(LoginScreen.submitKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(LoginScreen.submitKey));
    await tester.pumpAndSettle();
  }

  Future<void> acceptTerms(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(LoginScreen.termsCheckKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(LoginScreen.termsCheckKey));
    await tester.pumpAndSettle();
  }

  Future<void> fillLogin(WidgetTester tester, {String senha = 'senha123'}) async {
    await tester.enterText(find.byType(TextField).at(0), 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(1), senha);
  }

  testWidgets('shows the welcome with the two actions and no form yet', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.text('Divida a conta,\nnão a amizade.'), findsOneWidget);
    expect(find.byKey(LoginScreen.registerCtaKey), findsOneWidget);
    expect(find.byKey(LoginScreen.loginCtaKey), findsOneWidget);
    // A folha fica montada mas escondida: nenhum campo à vista.
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('"Já tenho conta" opens the login sheet and the x closes it', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await openSheet(tester);
    expect(find.text('E-mail'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.tap(find.byKey(LoginScreen.closeSheetKey));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('"Criar conta" asks name, e-mail and password, never a Pix key', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await openSheet(tester, register: true);

    expect(find.text('Nome completo'), findsOneWidget);
    expect(find.text('Chave Pix'), findsNothing); // cadastra depois no Perfil
    expect(find.textContaining('Pix'), findsNothing); // nada de Pix antes do login
  });

  testWidgets('successful login navigates from LoginScreen to RootShell', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await openSheet(tester);
    await fillLogin(tester);
    await submit(tester);

    expect(find.text('Saldo'), findsWidgets); // já no RootShell
  });

  testWidgets('failed login shows the error message from the API', (tester) async {
    await tester.pumpWidget(harness(shouldFail: true));
    await tester.pumpAndSettle();

    await openSheet(tester);
    await fillLogin(tester, senha: 'senhaerrada');
    await submit(tester);

    // O backend diz "Email"; a tela normaliza pro "E-mail" do resto do app.
    expect(find.text('E-mail ou senha inválidos'), findsOneWidget);
  });

  testWidgets('switching to Criar conta clears the login error (pilot B4)', (tester) async {
    await tester.pumpWidget(harness(shouldFail: true));
    await tester.pumpAndSettle();

    await openSheet(tester);
    await fillLogin(tester, senha: 'senhaerrada');
    await submit(tester);
    expect(find.text('E-mail ou senha inválidos'), findsOneWidget);

    await tester.ensureVisible(find.byKey(LoginScreen.switchModeKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(LoginScreen.switchModeKey));
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou senha inválidos'), findsNothing);
    expect(find.text('Nome completo'), findsOneWidget);
  });

  testWidgets('keyboard Enter on the password field submits the login', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await openSheet(tester);
    await fillLogin(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Saldo'), findsWidgets); // já no RootShell
  });

  testWidgets('e-mail uses "next" and there is no dead-end "Esqueci a senha" link', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await openSheet(tester);
    final email = tester.widget<TextField>(find.byType(TextField).first);
    final senha = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(email.textInputAction, TextInputAction.next);
    expect(senha.textInputAction, TextInputAction.done);
    expect(find.text('Esqueci a senha'), findsNothing);
  });

  testWidgets('a focused field keeps focus when the keyboard opens (regression)', (tester) async {
    // Uma versão anterior tirava o título da mesma Column do formulário com o
    // teclado aberto: o Flutter recriava os campos e o foco caía na hora (o
    // teclado abria e fechava sozinho no aparelho).
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    await openSheet(tester);

    await tester.tap(find.byType(TextField).at(1)); // senha
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3); // teclado sobe
    await tester.pumpAndSettle();

    final senha = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(senha.focusNode!.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with the keyboard open the sheet keeps the submit button reachable', (tester) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    await openSheet(tester, register: true);

    await tester.ensureVisible(find.byKey(LoginScreen.submitKey));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // sem overflow
    final button = tester.getRect(find.byKey(LoginScreen.submitKey));
    expect(button.bottom, lessThanOrEqualTo(915 - 300)); // acima do teclado
  });

  testWidgets('the brand appears only once (no watermark copy)', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    // A ilustração é desenhada (CustomPaint), não repete o logo.
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Panela'), findsOneWidget); // nome ao lado da marca
  });

  testWidgets('invalid e-mail is flagged only after leaving the field', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    await openSheet(tester);

    final email = find.byType(TextField).first;
    await tester.tap(email);
    await tester.enterText(email, 'bea@exemplo');
    await tester.pump();
    // Ainda digitando: nada de erro.
    expect(find.textContaining('Confira o e-mail'), findsNothing);

    await tester.tap(find.byType(TextField).at(1)); // sai do e-mail
    await tester.pumpAndSettle();
    expect(find.textContaining('Confira o e-mail'), findsOneWidget);

    // Corrigindo, o erro some na hora.
    await tester.enterText(email, 'bea@exemplo.com');
    await tester.pumpAndSettle();
    expect(find.textContaining('Confira o e-mail'), findsNothing);
  });

  testWidgets('submitting empty shows field errors and does not call the API', (tester) async {
    final repo = _FakeAuthRepository();
    await tester.pumpWidget(harness(repo: repo));
    await tester.pumpAndSettle();
    await openSheet(tester);

    await submit(tester);

    expect(find.text('Digite seu e-mail.'), findsOneWidget);
    expect(find.text('Digite sua senha.'), findsOneWidget);
    expect(repo.calls, 0);
  });

  testWidgets('register rejects a short password before calling the API', (tester) async {
    final repo = _FakeAuthRepository();
    await tester.pumpWidget(harness(repo: repo));
    await tester.pumpAndSettle();
    await openSheet(tester, register: true);

    await tester.enterText(find.byType(TextField).at(0), 'Bea Nunes');
    await tester.enterText(find.byType(TextField).at(1), 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(2), '123');
    await submit(tester);

    expect(find.text('A senha precisa de pelo menos 6 caracteres.'), findsOneWidget);
    expect(repo.calls, 0);

    await tester.enterText(find.byType(TextField).at(2), '123456');
    await acceptTerms(tester);
    await submit(tester);
    expect(repo.calls, 1);
    expect(repo.lastAceitouTermos, isTrue);
    expect(repo.lastChavePix, isNull); // backend: `string? ChavePix`
    expect(find.text('Saldo'), findsWidgets);
  });

  testWidgets('register without accepting the Terms (LGPD) does not call the API', (tester) async {
    final repo = _FakeAuthRepository();
    await tester.pumpWidget(harness(repo: repo));
    await tester.pumpAndSettle();
    await openSheet(tester, register: true);

    await tester.enterText(find.byType(TextField).at(0), 'Bea Nunes');
    await tester.enterText(find.byType(TextField).at(1), 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(2), '123456');
    await submit(tester);

    expect(repo.calls, 0);
    expect(find.text('Pra criar a conta, aceite os Termos.'), findsOneWidget);
  });

  testWidgets('server error clears as soon as the user edits a field', (tester) async {
    await tester.pumpWidget(harness(shouldFail: true));
    await tester.pumpAndSettle();
    await openSheet(tester);

    await fillLogin(tester, senha: 'senhaerrada');
    await submit(tester);
    expect(find.text('E-mail ou senha inválidos'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'senhacerta');
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou senha inválidos'), findsNothing);
  });
}
