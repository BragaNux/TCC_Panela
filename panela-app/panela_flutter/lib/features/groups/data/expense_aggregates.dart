import 'group_models.dart';

/// Agregados puros sobre a lista de `GET /api/expenses/group/{id}` — o
/// backend não devolve total nem "quem pagou o quê" prontos, então tanto a
/// aba Panelas (`GroupsListViewModel`) quanto o Início (`DashboardViewModel`)
/// e a panela aberta (`GroupDetailViewModel.paidByMember`) derivam daqui.

/// Soma de todas as despesas.
double sumExpenses(Iterable<GroupExpense> expenses) => expenses.fold(0, (sum, e) => sum + e.amount);

/// `payerId` → soma do que essa pessoa pagou.
Map<String, double> paidByPayer(Iterable<GroupExpense> expenses) {
  final map = <String, double>{};
  for (final e in expenses) {
    map[e.payerId] = (map[e.payerId] ?? 0) + e.amount;
  }
  return map;
}

/// Fatias do `ShareBar` "quem pagou o quê": valores pagos por pagador, do
/// maior pro menor (lista vazia quando não há despesa).
List<double> paidSharesDesc(Iterable<GroupExpense> expenses) {
  final shares = paidByPayer(expenses).values.toList()..sort((a, b) => b.compareTo(a));
  return shares;
}
