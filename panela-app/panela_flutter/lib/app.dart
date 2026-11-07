import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/navigation/auth_gate.dart';
import 'core/push/push_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/system_ui.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'features/onboarding/guide/guide.dart';

class PanelaApp extends StatelessWidget {
  /// [themeController] normalmente vem de `main()` já carregado
  /// (`ThemeController.load()` antes do `runApp`); se omitido, cria um em
  /// `ThemeMode.system` sem ler o disco — útil em testes.
  const PanelaApp({super.key, this.themeController});

  final ThemeController? themeController;

  static final _guideObserver = GuideRouteObserver();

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
          // Tocar uma notificação push abre a panela daqui (ver PushService).
          navigatorKey: PushService.instance.navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: theme.mode,
          // pt-BR fixo: calendário/relógio do Material e menus de texto
          // ("Copiar", "Colar") em português.
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Padrão: ícones da status bar conforme o tema (escuros no claro) —
          // vale pro que não tem `ink` atrás dela (splash, carregando/erro sem
          // header). Telas com header `ink` até o topo (`InkHeaderLayout`,
          // Login) sobrescrevem com `statusBarOverInk` (ícones claros).
          // O guia do primeiro evento desenha por cima de todas as telas.
          navigatorObservers: [_guideObserver],
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: statusBarStyleFor(Theme.of(context).brightness),
            child: GuideHost(child: child!),
          ),
          home: const AuthGate(),
        ),
      ),
    );
  }
}
