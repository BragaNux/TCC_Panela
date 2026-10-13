import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/utils/pix_brcode.dart';
import '../../../expenses/data/expense_models.dart';
import '../../../expenses/data/expense_repository.dart';
import '../../../groups/data/expense_aggregates.dart';
import '../../../groups/data/group_models.dart';
import '../../../groups/data/group_repository.dart';
import '../../data/dashboard_models.dart';
import '../../data/dashboard_repository.dart';

/// Resultado de achar a panela de uma `Pendencia` na lista do usuário — por
/// `groupId` quando a API manda, senão casando `grupoNome` (ver
/// `DashboardViewModel.resolveGroupFor`); "marcar como pago" precisa de um
/// id pra gravar o acerto.
enum GroupResolutionStatus { found, ambiguous, notFound }

class GroupResolution {
  const GroupResolution._(this.status, this.group);

  const GroupResolution.found(Group group) : this._(GroupResolutionStatus.found, group);
  const GroupResolution.ambiguous() : this._(GroupResolutionStatus.ambiguous, null);
  const GroupResolution.notFound() : this._(GroupResolutionStatus.notFound, null);

  final GroupResolutionStatus status;
  final Group? group;

  bool get isFound => status == GroupResolutionStatus.found;
}

/// Estado da aba "Saldo"/Início (1a): saldo consolidado + pendências
/// ("Resolver agora") + as 3 panelas abertas mais recentes + contador de
/// notificações não lidas.
///
/// Mora no `RootShell` (não dentro da tela) pelo mesmo motivo de
/// `GroupsListViewModel`: o `IndexedStack` mantém a aba viva, então quem
/// altera dado fora dela (rota modal do "+", troca de aba) pede `refresh()`.
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({
    required this.currentUserId,
    DashboardRepository? repository,
    GroupRepository? groupRepository,
    ExpenseRepository? expenseRepository,
    bool autoLoad = true,
  })  : _repository = repository ?? DashboardRepository(),
        _groupRepository = groupRepository ?? GroupRepository(),
        _expenseRepository = expenseRepository ?? ExpenseRepository() {
    if (autoLoad) load();
  }

  final String currentUserId;
  final DashboardRepository _repository;
  final GroupRepository _groupRepository;
  final ExpenseRepository _expenseRepository;

  /// Quantas panelas abertas o Início mostra (o resto fica pra aba Panelas,
  /// via "ver todas") — também limita o N+1 de membros/despesas/saldos.
  static const maxOpenGroups = 3;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  BalanceSummary summary = BalanceSummary.empty;
  List<Group> groups = [];
  List<OpenGroupSummary> openGroups = [];
  int unreadCount = 0;

  /// Pendências (`Pendencia.key`) cujo código Pix já foi copiado nesta sessão — mostra a
  /// faixa "Código copiado — marque como pago quando enviar" no cartão.
  final Set<String> copiedFor = {};

  /// Pendência (`Pendencia.key`) com acerto em andamento (`markAsPaid`), pra desabilitar os
  /// botões daquele cartão enquanto grava.
  String? settlingKey;
  String? actionError;

  /// Id da despesa de acerto criada pelo último "Já paguei" (o `POST
  /// /api/expenses` devolve o id) — o acerto é uma despesa comum, então
  /// "Desfazer" é um `DELETE` nela. `null` = nada a desfazer.
  String? lastSettlementExpenseId;

  /// Desfaz o último acerto (HE02): `DELETE /api/expenses/{id}` + recarga
  /// silenciosa. Devolve `null` se deu certo ou a mensagem de erro.
  Future<String?> undoLastSettlement() async {
    final id = lastSettlementExpenseId;
    if (id == null) return 'Nada para desfazer.';
    lastSettlementExpenseId = null;
    try {
      await _groupRepository.deleteExpense(id);
      await load(silent: true);
      return null;
    } catch (_) {
      return 'Não foi possível desfazer o pagamento.';
    }
  }

  List<Pendencia> get pendencias => summary.pendencias;
  bool get hasPendencias => pendencias.isNotEmpty;
  bool get hasUnread => unreadCount > 0;

  /// Frase sob o valor do herói.
  String get saldoPhrase {
    final saldo = summary.saldoLiquido;
    if (saldo < -0.005) return 'Você deve mais do que tem a receber';
    if (saldo > 0.005) return 'Você tem mais a receber do que deve';
    return 'Tudo em dia';
  }

  String get pendenciasCountLabel {
    final n = pendencias.length;
    if (n == 0) return 'nada pendente';
    return n == 1 ? '1 pendência' : '$n pendências';
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait<dynamic>([
        _repository.fetchSummary(),
        _groupRepository.fetchGroups(),
        _loadUnreadSafely(),
      ]);
      final fetchedSummary = results[0] as BalanceSummary;
      final fetchedGroups = results[1] as List<Group>;
      final fetchedUnread = results[2] as int;

      final open = await _loadOpenGroups(fetchedGroups);

      summary = fetchedSummary;
      groups = fetchedGroups;
      openGroups = open;
      unreadCount = fetchedUnread;
      errorMessage = null;
      status = LoadStatus.loaded;

      // Pendência que sumiu (acertada em outro lugar) não precisa mais da
      // faixa "código copiado".
      copiedFor.retainAll(pendencias.map((p) => p.key).toSet());
    } catch (e) {
      errorMessage = e is ApiException ? e.message : 'Não foi possível carregar seu saldo.';
      // Num refresh silencioso mantém o que já estava na tela; o erro só
      // toma a tela inteira quando ainda não há nada carregado.
      if (!silent || status != LoadStatus.loaded) status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Recarrega sem piscar a tela quando já há dado (pull-to-refresh, volta
  /// de navegação, aba ganhando foco).
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  Future<int> _loadUnreadSafely() async {
    try {
      return await _repository.fetchUnreadCount();
    } catch (_) {
      // O sino é acessório: sem contador a tela continua inteira.
      return 0;
    }
  }

  /// As [maxOpenGroups] panelas não finalizadas mais recentes, cada uma
  /// com membros/despesas/saldos carregados em paralelo. Falha individual
  /// vira cartão "zerado" em vez de derrubar a tela.
  Future<List<OpenGroupSummary>> _loadOpenGroups(List<Group> all) async {
    final open = all.where((g) => !g.finalizado).toList()..sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    final picked = open.take(maxOpenGroups).toList();

    return Future.wait(picked.map((group) async {
      try {
        final results = await Future.wait<dynamic>([
          _groupRepository.fetchMembers(group.id),
          _groupRepository.fetchExpenses(group.id),
          _groupRepository.fetchBalances(group.id),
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
      } catch (_) {
        return OpenGroupSummary(
          group: group,
          activeMemberCount: 0,
          expenseCount: 0,
          total: 0,
          saldoUsuario: 0,
          paidShares: const [],
        );
      }
    }));
  }

  // ---- Resolver agora ------------------------------------------------------

  /// Com `groupId` na pendência (API atual), acha a panela por id — sem
  /// ambiguidade possível; se o id não estiver na lista →
  /// [GroupResolutionStatus.notFound]. Sem `groupId` (API antiga), casa
  /// `grupoNome` com as panelas **abertas** do usuário (o resumo só considera
  /// não finalizadas, então finalizadas com o mesmo nome não entram na
  /// disputa); mais de uma com o mesmo nome → [GroupResolutionStatus.ambiguous].
  GroupResolution resolveGroupFor(Pendencia pendencia) {
    final id = pendencia.groupId;
    if (id != null) {
      for (final g in groups) {
        if (g.id == id) return GroupResolution.found(g);
      }
      return const GroupResolution.notFound();
    }

    final wanted = pendencia.grupoNome.trim();
    final matches = groups.where((g) => !g.finalizado && g.nome.trim() == wanted).toList();
    if (matches.isEmpty) return const GroupResolution.notFound();
    if (matches.length > 1) return const GroupResolution.ambiguous();
    return GroupResolution.found(matches.first);
  }

  /// BR Code "Pix Copia e Cola" pra pagar esta pendência, ou `null` quando a
  /// contraparte não tem chave Pix cadastrada.
  String? pixCodeFor(Pendencia pendencia) {
    if (!pendencia.voceDeve || !pendencia.temChavePix) return null;
    return buildPixBrCode(
      chave: pendencia.chavePix!,
      nome: pendencia.nome,
      valor: pendencia.valor,
    );
  }

  /// Registra que o código foi copiado (faixa de confirmação no cartão).
  void markCopied(Pendencia pendencia) {
    copiedFor.add(pendencia.key);
    notifyListeners();
  }

  /// "Marcar como pago": não existe endpoint de acerto no backend, então o
  /// pagamento vira uma despesa-transferência via `POST /api/expenses`
  /// (padrão dos apps do gênero): pagador = você, `valor` = a pendência, um
  /// único split `FixedAmount` inteiro pro credor. No `CalculationService`
  /// isso soma `+valor` pra você e `-valor` pro credor — zera o par.
  ///
  /// Devolve `null` em sucesso ou a mensagem de erro. Recarrega o resumo ao
  /// gravar (a pendência some e o herói muda).
  Future<String?> markAsPaid(Pendencia pendencia, {required String pagadorNome}) async {
    if (!pendencia.voceDeve) return 'Só dá pra marcar como pago o que você deve.';
    final resolution = resolveGroupFor(pendencia);
    switch (resolution.status) {
      case GroupResolutionStatus.ambiguous:
        return 'Você tem mais de uma panela chamada "${pendencia.grupoNome}" — registre o acerto por dentro da panela certa.';
      case GroupResolutionStatus.notFound:
        return 'Não achei a panela "${pendencia.grupoNome}" na sua lista.';
      case GroupResolutionStatus.found:
        break;
    }

    settlingKey = pendencia.key;
    actionError = null;
    lastSettlementExpenseId = null;
    notifyListeners();

    try {
      lastSettlementExpenseId = await _expenseRepository.createExpense(
        groupId: resolution.group!.id,
        descricao: 'Acerto Pix → ${pendencia.nome}',
        valor: pendencia.valor,
        pagadorNome: pagadorNome,
        splits: [
          ExpenseSplitInput(userId: pendencia.userId, mode: 'FixedAmount', shareValue: pendencia.valor),
        ],
      );
      copiedFor.remove(pendencia.key);
      await load(silent: true);
      return null;
    } catch (e) {
      actionError = e is ApiException ? e.message : 'Não foi possível registrar o pagamento.';
      notifyListeners();
      return actionError;
    } finally {
      settlingKey = null;
      notifyListeners();
    }
  }
}
