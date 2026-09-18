// Widget tests da alternância de tema:
//  1. `PanelaApp` liga `MaterialApp.themeMode` ao `ThemeController` — mudar
//     o controller re-renderiza o app no modo novo.
//  2. O switch "Tema escuro" da `SettingsList` (1f), ligado ao controller do
//     mesmo jeito que a `ProfileScreen` faz, alterna o `themeMode` e reflete
//     o brilho do sistema quando o modo é `system`.
//
// Não pumpa a `ProfileScreen` inteira: sem sessão a `ProfileViewModel` cai
// no estado de erro (a API de teste devolve 400) e a lista de configuração
// nem é montada — o harness abaixo replica só a fiação do switch.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/app.dart';
import 'package:panela_flutter/core/theme/app_colors.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/theme/theme_controller.dart';
import 'package:panela_flutter/features/profile/presentation/widgets/settings_list.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  MaterialApp materialAppOf(WidgetTester tester) => tester.widget<MaterialApp>(find.byType(MaterialApp));

  ThemeSwitch themeSwitchOf(WidgetTester tester) => tester.widget<ThemeSwitch>(find.byType(ThemeSwitch));

  testWidgets('PanelaApp binds MaterialApp.themeMode to the ThemeController', (tester) async {
    final controller = ThemeController();
    await tester.pumpWidget(PanelaApp(themeController: controller));
    await tester.pump();

    expect(materialAppOf(tester).themeMode, ThemeMode.system);

    await controller.setDark(true);
    await tester.pump();
    expect(materialAppOf(tester).themeMode, ThemeMode.dark);

    await controller.setDark(false);
    await tester.pump();
    expect(materialAppOf(tester).themeMode, ThemeMode.light);

    // O Scaffold da tela de fundo (AuthGate) segue os tokens do modo ativo.
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppColors.light.paper);
  });

  // Mesma fiação de `ProfileScreen`: "ligado" = `isDark(platformBrightness)`,
  // toque → `setDark(valor novo)`.
  Widget harness(ThemeController controller) {
    return ChangeNotifierProvider<ThemeController>.value(
      value: controller,
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          home: Scaffold(
            body: Builder(
              builder: (context) => SettingsList(
                passwordSubtitle: 'x',
                onEditName: () {},
                onEditPassword: () {},
                darkThemeOn: theme.isDark(MediaQuery.platformBrightnessOf(context)),
                onToggleTheme: theme.setDark,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('tapping "Tema escuro" toggles themeMode dark ⇄ light and persists', (tester) async {
    final controller = ThemeController();
    await tester.pumpWidget(harness(controller));

    expect(themeSwitchOf(tester).value, isFalse);
    expect(find.text('Desligado'), findsOneWidget);

    await tester.tap(find.text('Tema escuro'));
    await tester.pumpAndSettle();

    expect(controller.mode, ThemeMode.dark);
    expect(materialAppOf(tester).themeMode, ThemeMode.dark);
    expect(themeSwitchOf(tester).value, isTrue);
    expect(find.text('Ligado'), findsOneWidget);
    // Os tokens escuros passam a valer na árvore.
    final ctx = tester.element(find.byType(SettingsList));
    expect(ctx.colors.paper, AppColors.dark.paper);

    await tester.tap(find.text('Tema escuro'));
    await tester.pumpAndSettle();

    expect(controller.mode, ThemeMode.light);
    expect(materialAppOf(tester).themeMode, ThemeMode.light);
    expect(themeSwitchOf(tester).value, isFalse);
    expect(tester.element(find.byType(SettingsList)).colors.paper, AppColors.light.paper);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ThemeController.prefsKey), 'light');
  });

  testWidgets('in system mode the switch mirrors the platform brightness; turning it off writes light',
      (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final controller = ThemeController();
    await tester.pumpWidget(harness(controller));

    // `system` + plataforma escura → switch ligado e tokens escuros, sem o
    // usuário ter escolhido nada.
    expect(controller.mode, ThemeMode.system);
    expect(themeSwitchOf(tester).value, isTrue);
    expect(tester.element(find.byType(SettingsList)).colors.paper, AppColors.dark.paper);

    await tester.tap(find.text('Tema escuro'));
    await tester.pumpAndSettle();

    // Desligar num sistema escuro grava `light` explícito — não volta pra
    // `system` (o que deixaria o app escuro de novo).
    expect(controller.mode, ThemeMode.light);
    expect(themeSwitchOf(tester).value, isFalse);
    expect(tester.element(find.byType(SettingsList)).colors.paper, AppColors.light.paper);
  });
}
