import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../data/expense_aggregates.dart';
import '../../data/group_models.dart';
import '../../data/group_repository.dart';

/// Estado da aba "Panelas" — esta lista **não é uma das 9 telas
/// desenhadas** no redesign (sem frame no handoff), só o suficiente pra
/// navegar até a `GroupDetailScreen` de verdade. Ver `PROGRESS.md`.
class GroupsListViewModel extends ChangeNotifier {
  GroupsListViewModel({GroupRepository? repository}) : _repository = repository ?? GroupRepository() {
    load();
  }

  final GroupRepository _repository;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;
  List<Group> groups = [];

  /// Total gasto por grupo (`groupId` → soma das despesas), buscado à parte
  /// porque `GrupoDto` não traz esse valor pronto.
  Map<String, double> totals = {};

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
      final totalsEntries = await Future.wait(fetched.map((g) async {
        try {
          final expenses = await _repository.fetchExpenses(g.id);
          return MapEntry(g.id, sumExpenses(expenses));
        } catch (_) {
          return MapEntry(g.id, 0.0);
        }
      }));

      groups = fetched;
      totals = Map.fromEntries(totalsEntries);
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

  /// Recarrega sem piscar quando já há dado na tela.
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
