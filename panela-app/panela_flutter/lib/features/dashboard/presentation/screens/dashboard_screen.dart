import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/placeholder_screen.dart';

/// Aba "Saldo" (etapa 1a do handoff — herói de saldo pessoal, "resolver
/// agora", panelas abertas). Ainda não implementada.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Saldo',
      subtitle: 'Quanto eu devo e o que fazer agora',
      icon: LucideIcons.walletMinimal,
    );
  }
}
