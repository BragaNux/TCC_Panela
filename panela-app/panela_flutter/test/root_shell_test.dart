// Correções pós-piloto (lote B) no `RootShell` e nas abas que ele hospeda:
//
// - M1: toda aba que ganha foco recebe `refresh()` (antes só Saldo) — depois
//   de lançar uma despesa, Panelas/Amigos/Perfil mostravam valores antigos;
// - BACK do Android fora da aba Saldo volta pra Saldo em vez de fechar o app;
// - Perfil: "1 panela" no singular, "Sair" pede confirmação, nada de link
//   "Style Guide (dev)" visível;
// - Amigos: "Ver contas" (placeholder) saiu e "Pagar com Pix" virou "Copiar
//   código Pix".
//
// Os viewmodels são injetados com repositórios falsos (sem rede) e contam
// quantas vezes `refresh()` foi chamado.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:panela_flutter/core/navigation/root_shell.dart';
import 'package:panela_flutter/core/network/load_status.dart';
import 'package:panela_flutter/core/theme/app_theme.dart';
import 'package:panela_flutter/core/theme/theme_controller.dart';
import 'package:panela_flutter/features/auth/data/auth_models.dart';
import 'package:panela_flutter/features/auth/data/auth_repository.dart';
import 'package:panela_flutter/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:panela_flutter/features/dashboard/data/dashboard_models.dart';
import 'package:panela_flutter/features/dashboard/data/dashboard_repository.dart';
import 'package:panela_flutter/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:panela_flutter/features/friends/data/friend_models.dart';
import 'package:panela_flutter/features/friends/data/friend_repository.dart';
import 'package:panela_flutter/features/friends/presentation/viewmodels/friends_viewmodel.dart';
import 'package:panela_flutter/features/groups/data/group_models.dart';
import 'package:panela_flutter/features/groups/data/group_repository.dart';
import 'package:panela_flutter/features/groups/presentation/viewmodels/groups_list_viewmodel.dart';
import 'package:panela_flutter/features/profile/data/profile_models.dart';
import 'package:panela_flutter/features/profile/data/profile_repository.dart';
import 'package:panela_flutter/features/profile/presentation/viewmodels/profile_viewmodel.dart';
import 'package:panela_flutter/features/profile/presentation/widgets/profile_header.dart';

class _FakeDashboardRepository extends DashboardRepository {
  @override
  Future<BalanceSummary> fetchSummary() async => BalanceSummary.empty;

  @override
  Future<int> fetchUnreadCount() async => 0;
}

class _FakeGroupRepository extends GroupRepository {
  @override
  Future<List<Group>> fetchGroups() async => [];
}

class _FakeFriendRepository extends FriendRepository {
  _FakeFriendRepository(this.friends);

  final List<Friend> friends;
  int fetchCalls = 0;

  @override
  Future<List<Friend>> fetchFriends() async {
    fetchCalls++;
    return friends;
  }

  @override
  Future<List<FriendRequestInfo>> fetchPendingRequests() async => [];
}

class _FakeProfileRepository extends ProfileRepository {
  _FakeProfileRepository(this.summaries);

  /// Uma resposta por chamada (a última se repete).
  final List<ProfileSummary> summaries;
  int fetchCalls = 0;

  @override
  Future<ProfileSummary> fetchSummary() async {
    final s = summaries[fetchCalls.clamp(0, summaries.length - 1)];
    fetchCalls++;
    return s;
  }
}

class _FakeAuthRepository extends AuthRepository {}

class _CountingDashboard extends DashboardViewModel {
  _CountingDashboard()
      : super(
          currentUserId: 'u1',
          repository: _FakeDashboardRepository(),
          groupRepository: _FakeGroupRepository(),
        );

  int refreshes = 0;

  @override
  Future<void> refresh() {
    refreshes++;
    return super.refresh();
  }
}

class _CountingGroups extends GroupsListViewModel {
  _CountingGroups() : super(repository: _FakeGroupRepository());

  int refreshes = 0;

  @override
  Future<void> refresh() {
    refreshes++;
    return super.refresh();
  }
}

final _bruna = Friend(
  id: 'u-bruna',
  nome: 'Bruna Lima',
  email: 'bruna@example.com',
  friendshipDate: DateTime(2026, 9, 1),
  chavePix: 'bruna@example.com',
  saldo: -60,
  panelasJuntas: 1,
);

void main() {
  late AuthViewModel auth;
  late _CountingDashboard dashboard;
  late _CountingGroups groups;
  late _FakeFriendRepository friendRepo;
  late FriendsViewModel friends;
  late _FakeProfileRepository profileRepo;
  late ProfileViewModel profile;

  setUp(() async {
    // Sessão "logada" salva, sem passar pela tela de login.
    final user = AppUser(id: 'u1', nome: 'Alex Souza', email: 'alex@example.com', createdAt: DateTime(2026, 1, 1));
    SharedPreferences.setMockInitialValues({
      'auth_token': 'fake',
      'auth_user': jsonEncode(user.toJson()),
    });
    auth = AuthViewModel(repository: _FakeAuthRepository());
    while (auth.status == AuthStatus.bootstrapping) {
      await Future<void>.delayed(Duration.zero);
    }
    dashboard = _CountingDashboard();
    groups = _CountingGroups();
    friendRepo = _FakeFriendRepository([_bruna]);
    friends = FriendsViewModel(repository: friendRepo);
    profileRepo = _FakeProfileRepository([
      const ProfileSummary(panelasCount: 1, amigosCount: 3, totalMovimentado: 360),
      const ProfileSummary(panelasCount: 2, amigosCount: 3, totalMovimentado: 450),
    ]);
    profile = ProfileViewModel(authViewModel: auth, repository: profileRepo);
    // As cargas iniciais começaram aqui, fora do `fakeAsync` do testWidgets —
    // deixa terminarem antes (senão ficam presas em `loading`).
    bool loading() => [dashboard.status, groups.status, friends.status, profile.status].contains(LoadStatus.loading);
    while (loading()) {
      await Future<void>.delayed(Duration.zero);
    }
  });

  Widget harness() => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider(create: (_) => ThemeController()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: RootShell(
            dashboardViewModel: dashboard,
            groupsListViewModel: groups,
            friendsViewModel: friends,
            profileViewModel: profile,
          ),
        ),
      );

  testWidgets('every tab refreshes its viewmodel when it gains focus (M1)', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(friendRepo.fetchCalls, 1); // carga inicial
    expect(profileRepo.fetchCalls, 1);

    await tester.tap(find.text('Panelas'));
    await tester.pumpAndSettle();
    expect(groups.refreshes, 1);

    await tester.tap(find.text('Amigos'));
    await tester.pumpAndSettle();
    expect(friendRepo.fetchCalls, 2);

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(profileRepo.fetchCalls, 2);
    // O resumo novo (2 panelas, R$ 450) já aparece — sem puxar pra atualizar.
    expect(find.text('2'), findsOneWidget);
    expect(find.descendant(of: find.byType(ProfileHeader), matching: find.text('Panelas')), findsOneWidget);

    await tester.tap(find.text('Saldo'));
    await tester.pumpAndSettle();
    expect(dashboard.refreshes, 1);

    // Tocar na aba que já está ativa não recarrega de novo.
    await tester.tap(find.text('Saldo'));
    await tester.pumpAndSettle();
    expect(dashboard.refreshes, 1);
  });

  testWidgets('refresh on focus is silent: the friends list never goes back to loading', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amigos'));
    await tester.pump(); // refresh em andamento
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Bruna Lima'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('Android BACK on a non-Saldo tab goes back to Saldo first', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amigos'));
    await tester.pumpAndSettle();
    final before = dashboard.refreshes;

    // Simula o BACK do sistema.
    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(handled, isTrue, reason: 'o shell consumiu o BACK em vez de deixar o app fechar');
    expect(dashboard.refreshes, before + 1, reason: 'voltou pra aba Saldo (que recarrega ao ganhar foco)');
  });

  testWidgets('Profile: singular "panela", no visible dev link, and Sair asks for confirmation', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    // Sem trocar de aba ainda: o Perfil mostra a primeira resposta (1 panela).
    // A aba ganhando foco recarrega e mostraria 2 — por isso o refresh do
    // perfil aqui devolve a mesma resposta.
    profileRepo.summaries
      ..clear()
      ..add(const ProfileSummary(panelasCount: 1, amigosCount: 1, totalMovimentado: 90));

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Panela'), findsOneWidget);
    expect(find.text('Amigo'), findsOneWidget);
    expect(find.text('Style Guide (dev)'), findsNothing);

    // O botão fica no fim da lista (que só monta o que está visível).
    await tester.scrollUntilVisible(find.text('Sair da conta'), 300, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(auth.status, AuthStatus.authenticated);

    // O botão fica no fim da lista (que só monta o que está visível).
    await tester.scrollUntilVisible(find.text('Sair da conta'), 300, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair').last); // o botão do diálogo
    await tester.pumpAndSettle();
    expect(auth.status, AuthStatus.unauthenticated);
  });

  testWidgets('Friends: one action per open account, "Copiar código Pix" and the key visible', (tester) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amigos'));
    await tester.pumpAndSettle();

    expect(find.text('Ver contas'), findsNothing);
    expect(find.text('Pagar com Pix'), findsNothing);
    expect(find.text('Copiar código Pix'), findsOneWidget);
    expect(find.text('Pix: bruna@example.com'), findsOneWidget);
  });
}
