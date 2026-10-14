import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../dashboard/data/dashboard_models.dart';
import '../../data/expense_aggregates.dart';
import '../../data/group_models.dart';
import '../../data/group_repository.dart';

/// Estado da aba "Panelas". A lista não tem frame próprio no handoff; os
/// cartões são os mesmos de "Panelas abertas" do Início (1a): pessoas,
/// despesas, total, a sua situação na panela e quem pagou o quê
/// ([OpenGroupSummary]), separados em abertas e encerradas.
class GroupsListViewModel extends ChangeNotifier {
  GroupsListViewModel({GroupRepository? repository, this.currentUserId = ''})
      : _repository = repository ?? GroupRepository() {
    load();
  }

  final GroupRepository _repository;

  /// Usuário logado: o saldo dele em cada panela vira a linha "você deve" /
  /// "sobra pra você" do cartão. Vazio (testes do shell isolado) → saldo 0.
  final String currentUserId;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;
  List<Group> groups = [];

  /// Resumo por panela (`groupId` → cartão). Cada pedaço (membros, despesas,
  /// saldos) é buscado à parte e cai pra vazio sozinho se falhar: uma panela
  /// com problema não derruba a lista.
  Map<String, OpenGroupSummary> summaries = {};

  /// Total gasto por grupo (`groupId` → soma das despesas).
  Map<String, double> get totals => {for (final e in summaries.entries) e.key: e.value.total};

  List<Group> get openGroups => groups.where((g) => !g.finalizado).toList();
  List<Group> get closedGroups => groups.where((g) => g.finalizado).toList();

  bool _disposed = false;

  /// [silent]: recarrega sem voltar pra `loading` (a lista atual continua na
  /// tela) e, se falhar, mantém o que já estava — usado quando a aba ganha
  /// foco (`RootShell`) e no pull-to-refresh. Mesmo padrão de
  /// `FriendsViewModel`/`ProfileViewModel`.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final fetched = await _repository.fetchGroups();
      final entries = await Future.wait(fetched.map((g) async => MapEntry(g.id, await _summaryOf(g))));

      groups = fetched;
      summaries = Map.fromEntries(entries);
      errorMessage = null;
      status = LoadStatus.loaded;
    } catch (e) {
      if (!silent || status != LoadStatus.loaded) {
        errorMessage = e is ApiException ? e.message : 'Não foi possível carregar suas panelas.';
        status = LoadStatus.error;
      }
    }
    if (!_disposed) notifyListeners();
  }

  Future<OpenGroupSummary> _summaryOf(Group group) async {
    Future<T> attempt<T>(Future<T> Function() fetch, T fallback) async {
      try {
        return await fetch();
      } catch (_) {
        return fallback;
      }
    }

    final results = await Future.wait<Object>([
      attempt<List<GroupMember>>(() => _repository.fetchMembers(group.id), const []),
      attempt<List<GroupExpense>>(() => _repository.fetchExpenses(group.id), const []),
      attempt<Map<String, double>>(() => _repository.fetchBalances(group.id), const {}),
    ]);
    final members = results[0] as List<GroupMember>;
    final expenses = results[1] as List<GroupExpense>;
    final balances = results[2] as Map<String, double>;
    return OpenGroupSummary(
      group: group,
      activeMemberCount: members.where((m) => m.isActive).length,
      pendingInviteCount: members.where((m) => m.isPending).length,
      expenseCount: expenses.length,
      total: sumExpenses(expenses),
      saldoUsuario: balances[currentUserId] ?? 0,
      paidShares: paidSharesDesc(expenses),
    );
  }

  /// Recarrega sem piscar quando já há dado na tela.
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
