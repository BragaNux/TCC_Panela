import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../theme/app_motion.dart';
import '../widgets/panela_loader.dart';
import 'root_shell.dart';

/// Decide entre `LoginScreen` e `RootShell` a partir de [AuthViewModel]
/// — nenhuma das duas telas reais do app é `MaterialApp.home` diretamente.
///
/// Enquanto a sessão salva é lida (`bootstrapping`) mostra
/// [PanelaSplashScreen] — a mesma marca do splash nativo, agora pulsando — e
/// sai dela com um fade curto, que é a "abertura" do app.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  static const transition = AppMotion.slow;

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthViewModel>().status;

    final child = switch (status) {
      AuthStatus.bootstrapping => const PanelaSplashScreen(key: ValueKey('bootstrap')),
      AuthStatus.unauthenticated => const LoginScreen(key: ValueKey('login')),
      AuthStatus.authenticated => const RootShell(key: ValueKey('shell')),
    };

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : transition,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: child,
    );
  }
}
