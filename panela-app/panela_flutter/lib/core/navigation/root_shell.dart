import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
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
/// Os viewmodels das abas "Saldo" (`DashboardViewModel`) e "Panelas"
/// (`GroupsListViewModel`) moram aqui (não dentro das telas) de propósito: o
/// `IndexedStack` mantém as abas vivas, então elas não recarregam sozinhas —
/// quando a rota modal do "+" fecha com `true` (panela criada) ou a aba Saldo
/// volta a ganhar foco, o shell manda recarregar.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  static const _dashboardTab = 0;
  static const _groupsTab = 1;

  int _index = _dashboardTab;
  late final GroupsListViewModel _groupsListViewModel = GroupsListViewModel();
  late final DashboardViewModel _dashboardViewModel;

  @override
  void initState() {
    super.initState();
    // `read` (não `watch`) de propósito: o id do usuário logado não muda
    // durante a sessão. Pode ser nulo só fora do `AuthGate` (ex: teste de
    // widget do shell isolado) — o dashboard trata como "sem saldo próprio".
    final userId = context.read<AuthViewModel>().user?.id ?? '';
    _dashboardViewModel = DashboardViewModel(currentUserId: userId);
  }

  @override
  void dispose() {
    _groupsListViewModel.dispose();
    _dashboardViewModel.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _index) return;
    // A aba Saldo agrega dado de todas as panelas — qualquer despesa/acerto
    // feito por outra aba pode tê-lo mudado, então recarrega (sem piscar) ao
    // voltar pra ela.
    if (index == _dashboardTab) _dashboardViewModel.refresh();
    setState(() => _index = index);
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
    // então as listas já estão frescas quando o usuário voltar pra aba.
    if (created == true) {
      _groupsListViewModel.refresh();
      _dashboardViewModel.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _groupsListViewModel),
        ChangeNotifierProvider.value(value: _dashboardViewModel),
      ],
      child: Scaffold(
        backgroundColor: colors.paper,
        body: IndexedStack(
          index: _index,
          children: [
            DashboardScreen(onViewAllGroups: () => _selectTab(_groupsTab)),
            const GroupsListScreen(),
            const FriendsScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: AppTabBar(
          currentIndex: _index,
          onTap: _selectTab,
          onCreatePressed: _openCreateGroup,
        ),
      ),
    );
  }
}
