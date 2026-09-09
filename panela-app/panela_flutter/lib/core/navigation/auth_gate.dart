import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../theme/app_colors.dart';
import 'root_shell.dart';

/// Decide entre `LoginScreen` e `RootShell` a partir de [AuthViewModel]
/// — nenhuma das duas telas reais do app é `MaterialApp.home` diretamente.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthViewModel>().status;

    return switch (status) {
      AuthStatus.bootstrapping => Scaffold(
          backgroundColor: context.colors.paper,
          body: Center(child: CircularProgressIndicator(color: context.colors.receber)),
        ),
      AuthStatus.unauthenticated => const LoginScreen(),
      AuthStatus.authenticated => const RootShell(),
    };
  }
}
