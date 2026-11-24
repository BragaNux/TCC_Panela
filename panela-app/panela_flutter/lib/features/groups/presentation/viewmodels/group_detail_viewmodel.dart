import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../planning/data/plan_draft_store.dart';
import '../../../planning/data/plan_models.dart';
import '../../../planning/data/plan_repository.dart';
import '../../data/expense_aggregates.dart';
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
    PlanDraftStore? planDraftStore,
  }) : _repository = repository ?? GroupRepository(),
       _planRepository = planRepository ?? PlanRepository(),
       _planDraftStore = planDraftStore ?? const PlanDraftStore() {
    load();
  }

  final String groupId;
  final String currentUserId;
  final GroupRepository _repository;
  final PlanRepository _planRepository;
  final PlanDraftStore _planDraftStore;

  /// Há um planejamento começado e não salvo neste aparelho: o cartão do
  /// orçamento avisa (teste de usabilidade, 02/11).
  bool hasPlanDraft = false;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  Group? group;

  /// Só membros **ativos** — é com eles que saldo, divisão e "quem pagou o
  /// quê" são calculados.
  List<GroupMember> members = [];

  /// Convidados que ainda não aceitaram (`status 0`) — listados à parte na
  /// aba Pessoas com o selo "Convite pendente", sem saldo (A3 do piloto).
  List<GroupMember> pendingMembers = [];

  // ---- Resumo com IA (RF07) -------------------------------------------

  /// Texto do último resumo gerado (`null` = ainda não gerado).
  String? aiSummary;
  bool aiSummaryLoading = false;
  String? aiSummaryError;
  List<GroupExpense> expenses = [];
  Map<String, double> balances = {};
  List<SimplifiedTransaction> transactions = [];

  /// Planejamento da panela (card "Orçamento" do Resumo + tag de envelope na
  /// aba Despesas). `null` se `GET .../plan` falhou — a tela continua
  /// funcionando sem ele (mostra o CTA "Planejar esta panela").
  PlanSnapshot? plan;

  /// [silent]: recarrega com a tela montada (sem voltar pra `loading`) e, se
  /// falhar, mantém o que já estava — usado depois de excluir uma despesa.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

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
      final allMembers = results[1] as List<GroupMember>;
      members = allMembers.where((m) => m.isActive).toList();
      pendingMembers = allMembers.where((m) => m.isPending).toList();
      expenses = (results[2] as List<GroupExpense>)..sort((a, b) => b.date.compareTo(a.date));
      balances = results[3] as Map<String, double>;
      transactions = results[4] as List<SimplifiedTransaction>;
      plan = results[5] as PlanSnapshot?;
      hasPlanDraft = await _planDraftStore.exists(currentUserId, groupId);
      errorMessage = null;
      status = LoadStatus.loaded;
    } catch (e) {
      if (!silent || status != LoadStatus.loaded) {
        errorMessage = e is ApiException ? e.message : 'Não foi possível carregar a panela.';
        status = LoadStatus.error;
      }
    }
    if (!_disposed) notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // ---- Excluir despesa (HE01) ------------------------------------------

  /// Id da despesa sendo excluída agora (spinner no botão do detalhe).
  String? deletingExpenseId;

  /// Panela finalizada não aceita exclusão (o backend devolve 400) — o
  /// detalhe esconde o botão.
  bool get canDeleteExpenses => !(group?.finalizado ?? false);

  /// `DELETE /api/expenses/{id}` e recarrega a panela em silêncio (saldos,
  /// acerto e totais recalculados pelo backend). Devolve `null` se deu certo
  /// ou a mensagem de erro pra mostrar.
  Future<String?> deleteExpense(GroupExpense expense) async {
    if (deletingExpenseId != null) return null;
    deletingExpenseId = expense.id;
    notifyListeners();
    String? error;
    try {
      await _repository.deleteExpense(expense.id);
      // O resumo de IA descrevia as contas antigas.
      aiSummary = null;
      await load(silent: true);
    } catch (e) {
      error = group?.finalizado == true
          ? 'Esta panela está encerrada, então as despesas não podem mais ser excluídas.'
          : 'Não foi possível excluir a despesa. Tente de novo.';
    } finally {
      deletingExpenseId = null;
      if (!_disposed) notifyListeners();
    }
    return error;
  }

  // ---- Editar despesa (pedido da banca) ----------------------------------------

  /// "Editar" só aparece com a panela aberta e fora dos acertos Pix (o
  /// backend recusa os dois casos; acerto se apaga e registra de novo).
  bool canEditExpense(GroupExpense expense) => !isFinalized && !isSettlement(expense);

  /// Acerto Pix: pagamento entre pessoas gravado como despesa (mesma regra
  /// do backend, pela descrição).
  static bool isSettlement(GroupExpense expense) => expense.descricao.trimLeft().startsWith('Acerto Pix');

  /// Depois de salvar a edição: o resumo de IA descrevia as contas antigas e
  /// lista, saldos e acerto são recarregados em silêncio (como no excluir).
  Future<void> onExpenseEdited() {
    aiSummary = null;
    return load(silent: true);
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

  /// Relê só o aviso de rascunho (volta do Planejamento sem ter salvo).
  Future<void> refreshPlanDraft() async {
    final has = await _planDraftStore.exists(currentUserId, groupId);
    if (has == hasPlanDraft || _disposed) return;
    hasPlanDraft = has;
    notifyListeners();
  }

  /// Com dado na tela (volta da Nova despesa/Planejamento) recarrega sem
  /// piscar o spinner.
  Future<void> refresh() => load(silent: status == LoadStatus.loaded);

  // ---- Editar panela (autor, 31/10) -----------------------------------------

  /// Nome e descrição. Devolve `null` ou a mensagem de erro.
  Future<String?> updateInfo({required String nome, required String descricao}) =>
      _updateGroup(() => _repository.updateGroup(groupId, nome: nome, descricao: descricao));

  Future<String?> uploadPhoto(Uint8List bytes) => _updateGroup(() => _repository.uploadGroupPhoto(groupId, bytes));

  Future<String?> removePhoto() => _updateGroup(() => _repository.removeGroupPhoto(groupId));

  Future<String?> _updateGroup(Future<Group> Function() call) async {
    try {
      group = await call();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível salvar. Tente de novo.';
    }
  }

  /// Quem já está (ativo ou convidado): fica fora da lista de convite.
  Set<String> get memberAndInvitedIds => {...members.map((m) => m.userId), ...pendingMembers.map((m) => m.userId)};

  /// Convida amigos pra esta panela e recarrega a aba Pessoas (eles entram
  /// como "Convite pendente"). Devolve `null` ou a mensagem de erro.
  Future<String?> inviteMembers(List<String> userIds) async {
    try {
      for (final id in userIds) {
        await _repository.inviteMember(groupId, id);
      }
      await load(silent: true);
      return null;
    } on ApiException catch (e) {
      await load(silent: true);
      return e.message;
    } catch (_) {
      return 'Não foi possível enviar os convites. Tente de novo.';
    }
  }

  /// Pede o resumo em linguagem natural (`GET /api/ai/group/{id}/summary`).
  /// Só roda quando a pessoa toca "Gerar resumo" (custa uma chamada de IA).
  /// Em erro mantém o resumo anterior, se houver, e expõe uma mensagem
  /// amigável em [aiSummaryError].
  Future<void> generateAiSummary() async {
    if (aiSummaryLoading) return;
    aiSummaryLoading = true;
    aiSummaryError = null;
    notifyListeners();
    try {
      final text = await _repository.fetchAiSummary(groupId);
      if (text.isEmpty) {
        aiSummaryError = 'A IA não devolveu nenhum texto. Tente de novo.';
      } else {
        aiSummary = text;
      }
    } catch (_) {
      aiSummaryError = 'Não foi possível gerar o resumo agora. Confira a conexão e tente de novo.';
    } finally {
      aiSummaryLoading = false;
      notifyListeners();
    }
  }

  /// "3 pessoas · 2 convites pendentes" — contador do header da panela
  /// (só ativos contam como pessoas; os pendentes vêm à parte).
  String get peopleCountLabel {
    final n = members.length;
    final people = n == 1 ? '1 pessoa' : '$n pessoas';
    final p = pendingMembers.length;
    if (p == 0) return people;
    return '$people · ${p == 1 ? '1 convite pendente' : '$p convites pendentes'}';
  }

  /// Descrição do envelope de uma despesa (`GroupExpense.itemPlanejadoId`),
  /// resolvida na lista de itens já carregada — `null` se não vinculada ou
  /// se o plano não carregou.
  String? planItemName(String? itemPlanejadoId) => plan?.itemById(itemPlanejadoId)?.descricao;

  // ---- Derivados -----------------------------------------------------

  /// Soma de todas as despesas da panela.
  double get totalNaPanela => sumExpenses(expenses);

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

  /// O número do herói ao lado de "TOTAL NA PANELA": o saldo final do
  /// usuário na panela, já descontado o que ele pagou. Antes era "SUA PARTE"
  /// (a fatia dele no total), e no teste de usabilidade (02/11) dois de cinco
  /// participantes erraram "quanto você deve e pra quem": um leu os R$ 150
  /// de "sua parte" como dívida e outro somou o efeito de cada despesa.
  String get positionLabel {
    if (saldoUsuario < -0.005) return 'VOCÊ DEVE';
    if (saldoUsuario > 0.005) return 'VOCÊ RECEBE';
    return 'VOCÊ ESTÁ QUITE';
  }

  double get positionValue => saldoUsuario.abs() < 0.005 ? 0 : saldoUsuario.abs();

  /// Transferências do acerto sugerido em que o usuário paga.
  List<SimplifiedTransaction> get myDebts => transactions.where((t) => t.devedorId == currentUserId).toList();

  /// Transferências do acerto sugerido em que o usuário recebe.
  List<SimplifiedTransaction> get myCredits => transactions.where((t) => t.credorId == currentUserId).toList();

  /// Total pago por membro (chave = `userId`), usado no cartão "Quem pagou
  /// o quê" e na pilha de avatares do header.
  Map<String, double> get paidByMember => paidByPayer(expenses);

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

  /// Impacto pessoal de uma despesa para o usuário logado: o que você pagou
  /// menos a sua cota (`minhaParte`, vinda da API). Exemplo do autor: R$ 331
  /// com 100% pra você e 0% pro outro dava "+R$ 165,50" pela aproximação
  /// antiga; agora dá zero.
  ///
  /// Sem `minhaParte` (API antiga), aproxima por divisão igual
  /// (`amount / participantesCount`).
  double impactoPessoal(GroupExpense expense) {
    final minha = expense.minhaParte;
    if (minha != null) {
      final pago = expense.payerId == currentUserId ? expense.amount : 0.0;
      return pago - minha;
    }
    if (expense.participantesCount <= 0) return 0;
    final parte = expense.amount / expense.participantesCount;
    if (expense.payerId == currentUserId) {
      return expense.amount - parte;
    }
    return -parte;
  }

  // ---- Encerrar a panela e relatório -------------------------------------

  /// Só quem criou encerra (o backend devolve 403 pros outros).
  bool get isCreator => group?.creatorId == currentUserId;

  bool get isFinalized => group?.finalizado ?? false;

  /// Nome de quem criou ("Bruna Lima"), pra explicar por que o botão não
  /// aparece pros outros.
  String get creatorName {
    final id = group?.creatorId;
    if (id == null) return '';
    for (final m in members) {
      if (m.userId == id) return m.nome;
    }
    return 'quem criou';
  }

  /// Despesa de verdade: acerto Pix é pagamento entre pessoas e não conta
  /// (mesma regra do backend pra deixar encerrar).
  bool get hasRealExpenses => expenses.any((e) => !isSettlement(e));

  /// Gasto de verdade (sem acertos Pix), como no relatório em PDF.
  double get gastoTotal => sumExpenses(expenses.where((e) => !isSettlement(e)));

  bool finalizing = false;

  /// Encerra e recarrega (o cartão de fechamento aparece no topo do Resumo).
  /// Devolve `null` se deu certo ou a mensagem de erro.
  Future<String?> finalize() async {
    if (finalizing) return null;
    finalizing = true;
    notifyListeners();
    String? error;
    try {
      await _repository.finalizeGroup(groupId);
      await load(silent: true);
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Não foi possível encerrar a panela. Tente de novo.';
    } finally {
      finalizing = false;
      if (!_disposed) notifyListeners();
    }
    return error;
  }

  bool downloadingReport = false;

  /// Baixa o PDF do relatório (o backend monta na hora, com o resumo de IA;
  /// leva uns segundos). Lança [ApiException] em erro.
  Future<Uint8List> downloadReport() async {
    downloadingReport = true;
    notifyListeners();
    try {
      return await _repository.downloadReport(groupId);
    } finally {
      downloadingReport = false;
      if (!_disposed) notifyListeners();
    }
  }
}
