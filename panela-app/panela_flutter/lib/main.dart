import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'core/push/push_service.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carrega a preferência de tema antes do primeiro frame: `shared_preferences`
  // é assíncrono e, se o app subisse em `system` pra depois trocar pra `dark`,
  // a tela de login piscaria clara por um instante em quem escolheu o escuro.
  final themeController = ThemeController();
  await themeController.load();

  // Push (FCM). Sem `google-services.json` (ou se o Firebase falhar), o app
  // segue sem push: as notificações continuam na tela Novidades.
  try {
    await Firebase.initializeApp();
    await PushService.instance.init();
  } catch (e) {
    debugPrint('Push desligado: $e');
  }

  runApp(PanelaApp(themeController: themeController));
}
