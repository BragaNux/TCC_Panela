// Cobre o AuthGate (LoginScreen <-> RootShell) e o fluxo de login/registro
// da LoginScreen, com um AuthRepository fake — sem bater na rede de
// verdade. share_preferences mockado porque o AuthViewModel usa
// TokenStorage pra persistir a sessão.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/navigation/auth_gate.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/auth/data/auth_models.dart';
import 'package:panela_flutter/features/auth/data/auth_repository.dart';
import 'package:panela_flutter/features/auth/presentation/viewmodels/auth_viewmodel.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.shouldFail = false});

  final bool shouldFail;

  static final _user = AppUser(
    id: 'u1',
    nome: 'Beatriz Nunes',
    email: 'bea@example.com',
    createdAt: DateTime(2026, 1, 10),
  );

  @override
  Future<AuthResult> login({required String email, required String password}) async {
    if (shouldFail) throw const AuthException('Email ou senha inválidos');
    return AuthResult(token: 'fake-token', user: _user);
  }

  @override
  Future<AuthResult> register({
    required String nome,
    required String email,
    required String password,
    String? chavePix,
  }) async {
    if (shouldFail) throw const AuthException('Email já cadastrado');
    return AuthResult(token: 'fake-token', user: _user);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget harness({bool shouldFail = false}) {
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(repository: _FakeAuthRepository(shouldFail: shouldFail)),
      child: MaterialApp(theme: AppTheme.light(), home: const AuthGate()),
    );
  }

  testWidgets('shows LoginScreen when there is no saved session', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsWidgets); // aba do segmented + botão
    expect(find.text('E-mail'), findsOneWidget);
  });

  testWidgets('switching to Criar conta reveals Nome and Chave Pix fields', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Nome completo'), findsOneWidget);
    expect(find.text('Chave Pix'), findsOneWidget);
  });

  testWidgets('successful login navigates from LoginScreen to RootShell', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');

    // "Entrar" (o botão) fica dentro do scroll da folha, abaixo da área
    // visível padrão de teste (800x600) — precisa rolar até ele antes.
    await tester.ensureVisible(find.text('Entrar').last);
    await tester.tap(find.text('Entrar').last); // último = o botão, não a aba
    await tester.pumpAndSettle();

    expect(find.text('Saldo'), findsWidgets); // já no RootShell
  });

  testWidgets('failed login shows the error message from the API', (tester) async {
    await tester.pumpWidget(harness(shouldFail: true));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senhaerrada');
    await tester.ensureVisible(find.text('Entrar').last);
    await tester.tap(find.text('Entrar').last);
    await tester.pumpAndSettle();

    // O backend diz "Email"; a tela normaliza pro "E-mail" do resto do app.
    expect(find.text('E-mail ou senha inválidos'), findsOneWidget);
  });

  testWidgets('switching to Criar conta clears the login error (pilot B4)', (tester) async {
    await tester.pumpWidget(harness(shouldFail: true));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senhaerrada');
    await tester.ensureVisible(find.text('Entrar').last);
    await tester.tap(find.text('Entrar').last);
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou senha inválidos'), findsOneWidget);

    await tester.tap(find.text('Criar conta').first); // a aba do segmented
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou senha inválidos'), findsNothing);
  });

  testWidgets('keyboard Enter on the password field submits the login', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'bea@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Saldo'), findsWidgets); // já no RootShell
  });

  testWidgets('e-mail uses "next" and there is no dead-end "Esqueci a senha" link', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    final email = tester.widget<TextField>(find.byType(TextField).first);
    final senha = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(email.textInputAction, TextInputAction.next);
    expect(senha.textInputAction, TextInputAction.done);
    expect(find.text('Esqueci a senha'), findsNothing);
  });

  testWidgets('with the keyboard open the hero collapses and Entrar stays reachable', (tester) async {
    tester.view.physicalSize = const Size(412 * 3, 915 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    // Frase de efeito some com o teclado aberto; abas e botão continuam.
    expect(find.text('Divida a conta sem cobrar ninguém no grupo.'), findsNothing);
    await tester.ensureVisible(find.text('Entrar').last);
    expect(tester.takeException(), isNull); // sem overflow
  });
}
