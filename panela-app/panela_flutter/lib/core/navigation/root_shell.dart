import 'package:flutter/material.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/friends/presentation/screens/friends_screen.dart';
import '../../features/groups/presentation/screens/create_group_screen.dart';
import '../../features/groups/presentation/screens/groups_list_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../theme/app_colors.dart';
import 'app_tab_bar.dart';

/// Equivalente ao `RootNavigator` do app RN: shell com as 4 abas reais
/// (Saldo, Panelas, Amigos, Perfil) e o "+" central abrindo uma rota modal
/// em vez de ser uma quinta aba. Login/registro (fora do escopo desta
/// etapa) entrariam antes deste shell, condicionados ao token de auth.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    GroupsListScreen(),
    FriendsScreen(),
    ProfileScreen(),
  ];

  void _openCreateGroup() {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const CreateGroupScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.paper,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: AppTabBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        onCreatePressed: _openCreateGroup,
      ),
    );
  }
}
