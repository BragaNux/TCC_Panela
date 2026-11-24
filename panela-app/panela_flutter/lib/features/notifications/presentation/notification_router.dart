import 'package:flutter/material.dart';

import '../../../core/navigation/root_shell.dart';
import '../../groups/presentation/screens/group_detail_screen.dart';
import '../../planning/presentation/screens/plan_screen.dart';
import 'screens/notifications_screen.dart';

/// Pra onde cada notificação leva — o mesmo destino tocando o push ou o item
/// em Novidades (antes os dois só abriam a panela, na aba Resumo, e as de
/// amizade não abriam nada):
///
/// - despesa nova, despesa editada e acerto Pix: a panela, na aba **Despesas**;
/// - alguém entrou: a panela, na aba **Pessoas**;
/// - alerta de orçamento: o **Planejamento** da panela;
/// - panela encerrada: a panela (o cartão de encerrada fica no topo do Resumo);
/// - convite: **Novidades**, onde estão "Entrar" e "Depois" (do push; em
///   Novidades o convite já resolvido abre a panela);
/// - pedido de amizade ou amizade aceita: a aba **Amigos**;
/// - qualquer outro: Novidades.
class NotificationRouter {
  const NotificationRouter._();

  /// Abre o destino de uma notificação do tipo [type]. [fromList] indica que
  /// o toque veio da própria tela de Novidades (aí não reabre Novidades).
  static Future<void> open(
    NavigatorState navigator, {
    required String type,
    String? groupId,
    bool fromList = false,
  }) async {
    final hasGroup = groupId != null && groupId.isNotEmpty;

    switch (type) {
      case 'friend_request':
      case 'friend_request_accepted':
        navigator.popUntil((route) => route.isFirst);
        RootShell.tabRequest.value = RootShell.friendsTab;
        return;
      case 'group_invite' when !fromList:
        await navigator.push(MaterialPageRoute<bool>(builder: (_) => const NotificationsScreen()));
        return;
      case 'budget_alert' when hasGroup:
        await navigator.push(MaterialPageRoute<bool>(builder: (_) => PlanScreen(groupId: groupId)));
        return;
    }

    if (!hasGroup) {
      if (!fromList) await navigator.push(MaterialPageRoute<bool>(builder: (_) => const NotificationsScreen()));
      return;
    }

    final tab = switch (type) {
      'new_expense' || 'expense_updated' => GroupDetailScreen.expensesTab,
      'member_joined' => GroupDetailScreen.peopleTab,
      _ => GroupDetailScreen.summaryTab,
    };
    await navigator.push(
      MaterialPageRoute<bool>(builder: (_) => GroupDetailScreen(groupId: groupId, initialTab: tab)),
    );
  }

  /// Toda notificação leva a algum lugar agora, inclusive as de amizade.
  static bool canOpen(String type, String? groupId) =>
      type.startsWith('friend_request') || (groupId != null && groupId.isNotEmpty);
}
