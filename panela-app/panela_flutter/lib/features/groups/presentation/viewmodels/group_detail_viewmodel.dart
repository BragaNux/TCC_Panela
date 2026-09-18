import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../planning/data/plan_models.dart';
import '../../../planning/data/plan_repository.dart';
import '../../data/group_models.dart';
import '../../data/group_repository.dart';

/// Estado + lógica da tela "Panela aberta" (1b). Carrega grupo, membros,
/// despesas, saldos, transações simplificadas e o planejamento (RF03) em
/// paralelo e expõe os valores já derivados que a tela precisa (total, sua
/// parte, quem pagou o quê...) — a `GroupDetailScreen` só formata e desenha.
class GroupDetailViewModel extends ChangeNotifier {
  GroupDetailViewModel({
    required this.groupId,
    required this.currentUserId,
    GroupRepository? repository,
    PlanRepository? planRepository,
  })  : _repository = repository ?? GroupRepository(),
        _planRepository = planRepository ?? PlanRepository() {
    load();
  }

  final String groupId;
  final String currentUserId;
  final GroupRepository _repository;
  final PlanRepository _planRepository;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  Group? group;
  List<GroupMember> members = [];
  List<GroupExpense> expenses = [];
  Map<String, double> balances = {};
  List<SimplifiedTransaction> transactions = [];

  /// Planejamento da panela (card "Orçamento" do Resumo + tag de envelope na
  /// aba Despesas). `null` se `GET .../plan` falhou — a tela continua
  /// funcionando sem ele (mostra o CTA "Planejar esta panela").
  PlanSnapshot? plan;

  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchGroup(groupId),
        _repository.fetchMembers(groupId),
        _repository.fetchExpenses(groupId),
        _repository.fetchBalances(groupId),
        _repository.fetchSimplifiedTransactions(groupId),
        _loadPlanSafely(),
      ]);

      group = results[0] as Group;
      members = (results[1] as List<GroupMember>).where((m) => m.isActive).toList();
      expenses = (results[2] as List<GroupExpense>)..sort((a, b) => b.date.compareTo(a.date));
      balances = results[3] as Map<String, double>;
      transactions = results[4] as List<SimplifiedTransaction>;
      plan = results[5] as PlanSnapshot?;
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e is ApiException ? e.message : 'Não foi possível carregar a panela.';
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// O planejamento não pode derrubar a tela inteira (é um complemento da
  /// 1b, não o núcleo dela) — falhou, vira `null`.
  Future<PlanSnapshot?> _loadPlanSafely() async {
    try {
      return await _planRepository.fetchPlan(groupId);
    } catch (_) {
      return null;
    }
  }

  Future<void> refresh() => load();

  /// Descrição do envelope de uma despesa (`GroupExpense.itemPlanejadoId`),
  /// resolvida na lista de itens já carregada — `null` se não vinculada ou
  /// se o plano não carregou.
  String? planItemName(String? itemPlanejadoId) => plan?.itemById(itemPlanejadoId)?.descricao;

  // ---- Derivados -----------------------------------------------------

  /// Soma de todas as despesas da panela.
  double get totalNaPanela => expenses.fold(0, (sum, e) => sum + e.amount);

  /// Quanto o usuário logado já pagou nesta panela (soma das despesas em
  /// que ele é `payerId`).
  double get totalPagoPeloUsuario =>
      expenses.where((e) => e.payerId == currentUserId).fold(0, (sum, e) => sum + e.amount);

  /// Saldo líquido do usuário nesta panela (o que pagou menos a própria
  /// parte) — vem direto de `/balances`.
  double get saldoUsuario => balances[currentUserId] ?? 0;

  /// "SUA PARTE" do header: `saldo = totalPago - suaParte`, logo
  /// `suaParte = totalPago - saldo`. Deriva do que já temos (despesas +
  /// saldos) sem precisar de um endpoint novo.
  double get suaParte => totalPagoPeloUsuario - saldoUsuario;

  /// Total pago por membro (chave = `userId`), usado no cartão "Quem pagou
  /// o quê" e na pilha de avatares do header.
  Map<String, double> get paidByMember {
    final map = <String, double>{};
    for (final e in expenses) {
      map[e.payerId] = (map[e.payerId] ?? 0) + e.amount;
    }
    return map;
  }

  /// Membros ordenados por quanto pagaram (maior primeiro) — mesma ordem do
  /// cartão "Quem pagou o quê" e da pilha de avatares do header.
  List<GroupMember> get membersByPaidDesc {
    final paid = paidByMember;
    final sorted = [...members];
    sorted.sort((a, b) => (paid[b.userId] ?? 0).compareTo(paid[a.userId] ?? 0));
    return sorted;
  }

  /// Nome de exibição de um `userId` — "Você" para o usuário logado, senão
  /// o nome do membro (ou "Desconhecido" se não achar).
  String nameFor(String userId) {
    if (userId == currentUserId) return 'Você';
    for (final m in members) {
      if (m.userId == userId) return m.nome;
    }
    return 'Desconhecido';
  }

  /// Despesas agrupadas por dia (chave truncada em ano/mês/dia), já na
  /// ordem mais recente primeiro — usado pelos divisores de data da aba
  /// Despesas.
  List<MapEntry<DateTime, List<GroupExpense>>> get expensesByDay {
    final map = <DateTime, List<GroupExpense>>{};
    for (final e in expenses) {
      final day = DateTime(e.date.year, e.date.month, e.date.day);
      (map[day] ??= []).add(e);
    }
    final entries = map.entries.toList()..sort((a, b) => b.key.compareTo(a.key));
    return entries;
  }

  /// Impacto pessoal aproximado de uma despesa para o usuário logado.
  ///
  /// Aproximação por divisão igual (`amount / participantesCount`) — o
  /// endpoint de listagem não devolve o detalhe dos `Splits` por membro,
  /// só `participantesCount`. Ver nota em `group_models.dart`.
  double impactoPessoal(GroupExpense expense) {
    if (expense.participantesCount <= 0) return 0;
    final parte = expense.amount / expense.participantesCount;
    if (expense.payerId == currentUserId) {
      return expense.amount - parte;
    }
    return -parte;
  }
}
