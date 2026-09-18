import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/widgets/placeholder_screen.dart';

/// "Nova despesa" (1c) — aberta a partir do botão de mesmo nome em
/// `GroupDetailScreen`. Etapa 1c do handoff, ainda não migrada; por
/// enquanto só sustenta a navegação a partir da Panela aberta (1b).
class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key, required this.groupId, required this.groupName});

  final String groupId;
  final String groupName;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      title: 'Nova despesa',
      subtitle: 'em $groupName',
      icon: LucideIcons.receipt,
      onBack: () => Navigator.of(context).maybePop(),
      backIcon: LucideIcons.x,
    );
  }
}
