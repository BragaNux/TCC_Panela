import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/navigation/auth_gate.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/viewmodels/auth_viewmodel.dart';

class PanelaApp extends StatelessWidget {
  /// [themeController] normalmente vem de `main()` já carregado
  /// (`ThemeController.load()` antes do `runApp`); se omitido, cria um em
  /// `ThemeMode.system` sem ler o disco — útil em testes.
  const PanelaApp({super.key, this.themeController});

  final ThemeController? themeController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (themeController != null)
          ChangeNotifierProvider<ThemeController>.value(value: themeController!)
        else
          ChangeNotifierProvider<ThemeController>(create: (_) => ThemeController()),
        ChangeNotifierProvider<AuthViewModel>(create: (_) => AuthViewModel()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: 'Panela',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
