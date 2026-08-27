import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/placeholder_screen.dart';

/// Aba "Panelas" — lista de grupos do usuário. Ainda não implementada.
class GroupsListScreen extends StatelessWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Panelas',
      subtitle: 'Suas panelas abertas e finalizadas',
      icon: LucideIcons.cookingPot,
    );
  }
}
