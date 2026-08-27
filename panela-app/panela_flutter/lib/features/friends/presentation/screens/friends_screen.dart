import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/placeholder_screen.dart';

/// Aba "Amigos" — saldo acumulado por amigo. Ainda não implementada.
class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Amigos',
      subtitle: 'Contas abertas e em dia',
      icon: LucideIcons.usersRound,
    );
  }
}
