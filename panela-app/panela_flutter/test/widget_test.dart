// Smoke test: confirma que o RootShell sobe na aba Saldo, que a barra de
// abas troca de tela ao tocar, que o "+" abre uma rota modal (não uma aba)
// e que o atalho de dev pro style guide funciona.
//
// Pumpa `RootShell` isolado (não `PanelaApp`) de propósito: `PanelaApp` hoje
// passa pelo `AuthGate` (login real, sessão via shared_preferences), que é
// coberto pelos próprios testes de auth — este arquivo testa só a navegação
// do shell. Ainda assim precisa mockar `shared_preferences`: a aba "Panelas"
// (`GroupsListScreen`) já busca dado real via `ApiClient`/`TokenStorage`, e
// sem o mock o `SharedPreferences.getInstance()` nunca resolve dentro do
// binding de teste — trava o `pumpAndSettle` mesmo sem tocar na aba.
// `IndexedStack` builda as 4 abas de uma vez, então isso acontece já no
// primeiro pump. A chamada HTTP em si é inofensiva: o `HttpOverrides` de
// teste do Flutter devolve 400 sem rede de verdade, o que já vira
// `LoadStatus.error` tratado normalmente.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/navigation/root_shell.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:panela_flutter/features/profile/presentation/widgets/profile_header.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // `RootShell` sozinho não tem mais `AuthViewModel` acima dele neste
  // harness (é `PanelaApp`, via `AuthGate`, quem faz isso na prática) — a
  // aba Perfil (`ProfileScreen`) passou a depender dele (nome/e-mail/sessão),
  // então o teste precisa prover o mesmo ancestor que a composição real tem.
  Widget harness() => ChangeNotifierProvider(
        create: (_) => AuthViewModel(),
        child: MaterialApp(theme: AppTheme.light(), home: const RootShell()),
      );

  testWidgets('RootShell starts on Saldo and switches tabs', (WidgetTester tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    // A aba Saldo (`DashboardScreen`) é real agora: o herói da faixa `ink`
    // aparece sempre (mesmo sem sessão, quando a API responde 400 e o corpo
    // cai no estado de erro tratado, como as outras abas).
    expect(find.text('Saldo'), findsOneWidget); // rótulo da aba
    expect(find.text('SEU SALDO ENTRE AMIGOS'), findsOneWidget);
    expect(find.text('Tentar de novo'), findsOneWidget);

    await tester.tap(find.text('Amigos'));
    await tester.pumpAndSettle();
    // `FriendsScreen` já bate em rede de verdade via `ApiClient` (mesmo
    // padrão de `GroupsListScreen`, ver comentário no topo do arquivo) — sem
    // sessão salva, o `HttpOverrides` de teste devolve 400 (sem corpo) e a
    // tela cai no estado de erro tratado; não fixamos a mensagem exata (vem
    // de `ApiException` com o texto genérico "Erro inesperado (400)"), só o
    // botão de retry que aparece em qualquer erro.
    expect(find.text('Amigos'), findsWidgets); // título da tela + rótulo da aba
    expect(find.text('Tentar de novo'), findsOneWidget);
  });

  testWidgets('Central + button opens a modal route, not a tab', (WidgetTester tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    final plusIcon = find.byWidgetPredicate((w) => w is Icon && w.icon == LucideIcons.plus);
    await tester.tap(plusIcon);
    await tester.pumpAndSettle();

    expect(find.text('Nova panela'), findsOneWidget);

    // fecha o modal (ícone "x") e confirma que a tela some, sem deixar
    // nenhuma aba marcada como "selecionada" por engano.
    final closeIcon = find.byWidgetPredicate((w) => w is Icon && w.icon == LucideIcons.x);
    await tester.tap(closeIcon);
    await tester.pumpAndSettle();

    expect(find.text('Nova panela'), findsNothing);
  });

  testWidgets('Profile header long-press opens the dev style guide (debug only, no visible link)', (WidgetTester tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    // A aba Perfil (`ProfileScreen`) já bate em rede de verdade pelo resumo
    // (`ProfileViewModel`/`ApiClient`, mesmo padrão de `FriendsScreen`) — sem
    // sessão salva, o botão "Sair" ainda aparece (não depende de dado
    // carregado). O link "Style Guide (dev)" visível saiu depois do piloto;
    // em debug (testes rodam em debug) o atalho é um long-press no header.
    expect(find.text('Sair da conta'), findsOneWidget);
    expect(find.text('Style Guide (dev)'), findsNothing);

    await tester.longPress(find.byType(ProfileHeader));
    await tester.pumpAndSettle();

    expect(find.text('Conferência de tokens (não é tela final)'), findsOneWidget);
    expect(find.text('Beatriz Nunes'), findsOneWidget);
  });
}
