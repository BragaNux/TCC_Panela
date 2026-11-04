import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import '../../features/friends/presentation/screens/friends_screen.dart';
import '../../features/friends/presentation/viewmodels/friends_viewmodel.dart';
import '../../features/groups/presentation/screens/create_group_screen.dart';
import '../../features/groups/presentation/screens/groups_list_screen.dart';
import '../../features/groups/presentation/viewmodels/groups_list_viewmodel.dart';
import '../../features/onboarding/data/onboarding_store.dart';
import '../../features/onboarding/presentation/tutorial_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/viewmodels/profile_viewmodel.dart';
import '../push/live_refresh.dart';
import '../theme/app_colors.dart';
import '../widgets/motion.dart';
import 'app_tab_bar.dart';

/// Equivalente ao `RootNavigator` do app RN: shell com as 4 abas reais
/// (Saldo, Panelas, Amigos, Perfil) e o "+" central abrindo uma rota modal
/// em vez de ser uma quinta aba. Login/registro entram antes deste shell,
/// condicionados ao token de auth (`AuthGate`).
///
/// Os viewmodels das **quatro** abas moram aqui (não dentro das telas) de
/// propósito: o `IndexedStack` mantém as abas vivas, então elas não
/// recarregam sozinhas. Toda aba que ganha foco recebe um `refresh()` (sem
/// piscar quando já há dado) — achado M1 do piloto: depois de lançar uma
/// despesa dentro de uma panela, Panelas/Amigos/Perfil seguiam com o total,
/// o saldo e o "movimentados" antigos. A rota modal do "+" também recarrega
/// as listas quando fecha com `true` (panela criada).
///
/// BACK do Android numa aba que não é Saldo volta pra Saldo; em Saldo, sai.
class RootShell extends StatefulWidget {
  const RootShell({
    super.key,
    this.dashboardViewModel,
    this.groupsListViewModel,
    this.friendsViewModel,
    this.profileViewModel,
    this.offerTutorial = false,
  });

  /// Na primeira entrada de cada conta neste aparelho, pergunta se a pessoa
  /// quer ver o tutorial. Só o `AuthGate` liga; os testes do shell não.
  final bool offerTutorial;

  /// Injeção pra testes: quando passados, o shell usa estes viewmodels em
  /// vez de criar os seus (e não os descarta — quem criou, descarta).
  @visibleForTesting
  final DashboardViewModel? dashboardViewModel;
  @visibleForTesting
  final GroupsListViewModel? groupsListViewModel;
  @visibleForTesting
  final FriendsViewModel? friendsViewModel;
  @visibleForTesting
  final ProfileViewModel? profileViewModel;

  static const friendsTab = 2;
  static const profileTab = 3;

  /// Pedido de troca de aba vindo de fora do shell (ex.: tocar a
  /// notificação de amizade abre Amigos). O shell escuta, troca e zera.
  static final tabRequest = ValueNotifier<int?>(null);

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> with LiveRefresh {
  static const _dashboardTab = 0;
  static const _groupsTab = 1;
  static const _friendsTab = 2;
  static const _profileTab = 3;

  int _index = _dashboardTab;
  late final DashboardViewModel _dashboardViewModel;
  late final GroupsListViewModel _groupsListViewModel;
  late final FriendsViewModel _friendsViewModel;
  late final ProfileViewModel _profileViewModel;

  @override
  void initState() {
    super.initState();
    // `read` (não `watch`) de propósito: o usuário logado não muda durante a
    // sessão. O id pode ser nulo só fora do `AuthGate` (ex: teste de widget
    // do shell isolado) — o dashboard trata como "sem saldo próprio".
    final auth = context.read<AuthViewModel>();
    _dashboardViewModel = widget.dashboardViewModel ?? DashboardViewModel(currentUserId: auth.user?.id ?? '');
    _groupsListViewModel =
        widget.groupsListViewModel ?? GroupsListViewModel(currentUserId: auth.user?.id ?? '');
    _friendsViewModel = widget.friendsViewModel ?? FriendsViewModel();
    _profileViewModel = widget.profileViewModel ?? ProfileViewModel(authViewModel: auth);
    RootShell.tabRequest.addListener(_onTabRequest);
    if (widget.offerTutorial) WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOfferTutorial());
  }

  Future<void> _maybeOfferTutorial() async {
    final userId = context.read<AuthViewModel>().user?.id ?? '';
    if (userId.isEmpty) return;
    const store = OnboardingStore();
    if (await store.tutorialOffered(userId)) return;
    await store.markTutorialOffered(userId);
    if (!mounted) return;
    final ver = await showTutorialOffer(context);
    if (ver && mounted) await TutorialScreen.open(context);
  }

  /// Push com o app aberto pode ter mudado qualquer aba (amizade aceita,
  /// convite, despesa nova): todas recarregam em silêncio. Na volta do
  /// segundo plano basta a aba à vista; as outras recarregam ao ganhar foco.
  @override
  void onLiveRefresh({required bool fromPush}) {
    if (fromPush) {
      _dashboardViewModel.refresh();
      _groupsListViewModel.refresh();
      _friendsViewModel.refresh();
      _profileViewModel.refresh();
      return;
    }
    switch (_index) {
      case _dashboardTab:
        _dashboardViewModel.refresh();
      case _groupsTab:
        _groupsListViewModel.refresh();
      case _friendsTab:
        _friendsViewModel.refresh();
      case _profileTab:
        _profileViewModel.refresh();
    }
  }

  void _onTabRequest() {
    final requested = RootShell.tabRequest.value;
    if (requested == null || !mounted) return;
    RootShell.tabRequest.value = null;
    _selectTab(requested);
  }

  @override
  void dispose() {
    RootShell.tabRequest.removeListener(_onTabRequest);
    if (widget.dashboardViewModel == null) _dashboardViewModel.dispose();
    if (widget.groupsListViewModel == null) _groupsListViewModel.dispose();
    if (widget.friendsViewModel == null) _friendsViewModel.dispose();
    if (widget.profileViewModel == null) _profileViewModel.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _index) return;
    // Toda aba mostra agregado de várias panelas — qualquer despesa/acerto
    // feito em outro lugar pode tê-lo mudado.
    switch (index) {
      case _dashboardTab:
        _dashboardViewModel.refresh();
      case _groupsTab:
        _groupsListViewModel.refresh();
      case _friendsTab:
        _friendsViewModel.refresh();
      case _profileTab:
        _profileViewModel.refresh();
    }
    setState(() => _index = index);
  }

  Future<void> _openCreateGroup() async {
    final created = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const CreateGroupScreen()));
    // `CreateGroupScreen` faz `pushReplacement(..., result: true)` pra
    // `GroupDetailScreen` ao salvar — o future acima completa nesse momento,
    // então as listas já estão frescas quando o usuário voltar pra aba.
    if (created == true) {
      _groupsListViewModel.refresh();
      _dashboardViewModel.refresh();
      _profileViewModel.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _groupsListViewModel),
        ChangeNotifierProvider.value(value: _dashboardViewModel),
        ChangeNotifierProvider.value(value: _friendsViewModel),
        ChangeNotifierProvider.value(value: _profileViewModel),
      ],
      // BACK fora da aba Saldo volta pra ela em vez de fechar o app (achado
      // do piloto); em Saldo, `canPop` libera e o sistema sai normalmente.
      child: PopScope(
        canPop: _index == _dashboardTab,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _selectTab(_dashboardTab);
        },
        child: Scaffold(
          backgroundColor: colors.paper,
          body: FadeIndexedStack(
            index: _index,
            children: [
              DashboardScreen(onViewAllGroups: () => _selectTab(_groupsTab)),
              const GroupsListScreen(),
              const FriendsScreen(),
              const ProfileScreen(),
            ],
          ),
          bottomNavigationBar: AppTabBar(currentIndex: _index, onTap: _selectTab, onCreatePressed: _openCreateGroup),
        ),
      ),
    );
  }
}
