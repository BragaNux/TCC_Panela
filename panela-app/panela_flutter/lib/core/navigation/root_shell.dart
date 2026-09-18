import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/friends/presentation/screens/friends_screen.dart';
import '../../features/groups/presentation/screens/create_group_screen.dart';
import '../../features/groups/presentation/screens/groups_list_screen.dart';
import '../../features/groups/presentation/viewmodels/groups_list_viewmodel.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../theme/app_colors.dart';
import 'app_tab_bar.dart';

/// Equivalente ao `RootNavigator` do app RN: shell com as 4 abas reais
/// (Saldo, Panelas, Amigos, Perfil) e o "+" central abrindo uma rota modal
/// em vez de ser uma quinta aba. Login/registro entram antes deste shell,
/// condicionados ao token de auth (`AuthGate`).
///
/// O `GroupsListViewModel` da aba "Panelas" mora aqui (não dentro de
/// `GroupsListScreen`) de propósito: o `IndexedStack` mantém a aba viva, então
/// ela não recarrega sozinha ao voltar — quando a rota modal do "+" fecha
/// com `true` (panela criada), o shell manda a lista recarregar.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  late final GroupsListViewModel _groupsListViewModel = GroupsListViewModel();

  static const _screens = [
    DashboardScreen(),
    GroupsListScreen(),
    FriendsScreen(),
    ProfileScreen(),
  ];

  @override
  void dispose() {
    _groupsListViewModel.dispose();
    super.dispose();
  }

  Future<void> _openCreateGroup() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const CreateGroupScreen(),
      ),
    );
    // `CreateGroupScreen` faz `pushReplacement(..., result: true)` pra
    // `GroupDetailScreen` ao salvar — o future acima completa nesse momento,
    // então a lista já está fresca quando o usuário voltar pra aba.
    if (created == true) {
      _groupsListViewModel.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ChangeNotifierProvider.value(
      value: _groupsListViewModel,
      child: Scaffold(
        backgroundColor: colors.paper,
        body: IndexedStack(index: _index, children: _screens),
        bottomNavigationBar: AppTabBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          onCreatePressed: _openCreateGroup,
        ),
      ),
    );
  }
}
