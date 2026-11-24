import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../../core/utils/spend_categories.dart';
import '../../../../core/widgets/date_parts_field.dart';
import '../../../groups/data/group_models.dart';
import '../../../groups/data/group_repository.dart';
import '../../../planning/data/plan_models.dart';
import '../../../planning/data/plan_repository.dart';
import '../../data/expense_models.dart';
import '../../data/expense_repository.dart';
import '../../data/receipt_models.dart';
import '../../data/receipt_repository.dart';
import 'plan_item_match.dart';
import '../../../legal/ai_consent.dart';

/// As 3 opções do segmented "Como dividir" (1c).
enum SplitMode { igual, porcentagem, valorFixo }

/// Cor semântica do "restante" mostrado ao lado do título "Como dividir" —
/// verde (`receber`) quando a divisão fecha com o total, `pagar` quando
/// falta ou passou, neutro (sem texto) enquanto não há valor.
enum RestanteTone { receber, pagar, neutral }

/// Estado do "Ler cupom": nada, lendo (com a miniatura e "Cancelar"),
/// leitura pronta (cartão "Lido do cupom") ou erro (com "Tentar outra foto").
enum ReceiptScanStatus { idle, reading, done, error }

/// Como a reserva foi marcada sem a pessoa tocar: palavra da descrição
/// (sem rede) ou palpite da IA.
enum AutoPick { description, ai }

class RestanteInfo {
  const RestanteInfo({required this.label, required this.tone});
  final String label;
  final RestanteTone tone;
}

/// Estado + lógica da tela "Nova despesa" (1c). Carrega os membros ativos
/// do grupo, calcula a cota de cada um nos 3 modos de divisão e monta o
/// payload de `POST /api/expenses` na hora de salvar.
///
/// Com [expenseId] a mesma tela vira "Editar despesa": busca a despesa
/// (`GET /api/expenses/{id}`), preenche os campos e a divisão a partir dos
/// `splits` (ver [_applySplits]) e salva com `PUT /api/expenses/{id}`. O
/// pagador continua o da despesa original (pode não ser você).
///
/// Armadilha importante (ver `ExpenseService.CriarAsync` no backend):
/// `shareValue` de cada split é usado **cru em reais** em todos os
/// cálculos de saldo, mesmo no modo Porcentagem — o backend não faz essa
/// conversão. Por isso todo `shareValue` que sai daqui já é reais, nunca a
/// porcentagem bruta.
class AddExpenseViewModel extends ChangeNotifier {
  AddExpenseViewModel({
    required this.groupId,
    required this.currentUserId,
    required this.currentUserName,
    ExpenseRepository? expenseRepository,
    GroupRepository? groupRepository,
    PlanRepository? planRepository,
    ReceiptRepository? receiptRepository,
    DateTime Function()? clock,
    this.expenseId,
  })  : _expenseRepository = expenseRepository ?? ExpenseRepository(),
        _groupRepository = groupRepository ?? GroupRepository(),
        _planRepository = planRepository ?? PlanRepository(),
        _receiptRepository = receiptRepository ?? ReceiptRepository(),
        _clock = clock ?? DateTime.now {
    load();
  }

  final String groupId;
  final String currentUserId;
  final String currentUserName;

  /// Despesa sendo editada; `null` = Nova despesa.
  final String? expenseId;
  final ExpenseRepository _expenseRepository;
  final GroupRepository _groupRepository;
  final PlanRepository _planRepository;
  final ReceiptRepository _receiptRepository;
  final DateTime Function() _clock;

  static final _moneyFormatter = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;
  List<GroupMember> members = [];

  /// Envelopes do planejamento (RF03) — a seção "Vincular a um envelope" só
  /// aparece se a panela tiver algum. Falha ao buscar o plano não bloqueia a
  /// tela (vira lista vazia).
  List<PlanItem> planItems = [];
  String? selectedItemId;

  double totalValue = 0;
  String descricao = '';
  SplitMode mode = SplitMode.igual;

  final Map<String, double> _percentShares = {};
  final Set<String> _percentTouched = {};
  final Map<String, double> _fixedShares = {};
  final Set<String> _fixedTouched = {};

  bool submitting = false;
  String? submitError;

  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _groupRepository.fetchMembers(groupId),
        _loadPlanItemsSafely(),
        if (isEditing) _expenseRepository.fetchExpense(expenseId!),
      ]);
      final all = results[0] as List<GroupMember>;
      members = all.where((m) => m.isActive).toList();
      planItems = results[1] as List<PlanItem>;
      if (isEditing) {
        final detail = results[2] as ExpenseDetail;
        editing = detail;
        if (detail.ehAcerto) {
          // Mesma regra do backend (400 no PUT): acerto não se edita.
          editBlocked = true;
          errorMessage = acertoBlockedMessage;
          status = LoadStatus.error;
          notifyListeners();
          return;
        }
        _prefill(detail, all);
      } else if (selectedItemId != null && planItems.every((i) => i.id != selectedItemId)) {
        selectedItemId = null;
      }
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e is ApiException
          ? e.message
          : isEditing
              ? 'Não foi possível carregar a despesa.'
              : 'Não foi possível carregar os membros da panela.';
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  // ---- Editar despesa --------------------------------------------------------

  bool get isEditing => expenseId != null;

  /// A despesa como veio do `GET` (só em modo edição).
  ExpenseDetail? editing;

  /// Abriu um acerto Pix pela edição: a tela mostra [errorMessage] e não
  /// deixa salvar (o backend recusaria).
  bool editBlocked = false;

  static const acertoBlockedMessage = 'Acertos não podem ser editados. Apague e registre de novo.';

  /// Quem pagou: você na Nova despesa; na edição, quem pagou a original (o
  /// pagador não muda).
  String get payerId => editing?.payerId ?? currentUserId;
  String get payerName => editing?.pagadorNome ?? currentUserName;
  bool get payerIsYou => payerId == currentUserId;

  /// Primeiro nome de quem pagou ("Bruna"), para os textos do "só quem
  /// pagou" quando a despesa editada não é sua.
  String get payerFirstName {
    final name = payerName.trim();
    if (name.isEmpty) return 'quem pagou';
    return name.split(RegExp(r'\s+')).first;
  }

  /// Data da despesa na edição, digitada em partes (a Nova despesa não tem
  /// esse campo: usa "agora" ou a data do cupom).
  DateParts dateParts = const DateParts.empty();

  void setDateParts(DateParts value) {
    dateParts = value;
    notifyListeners();
  }

  /// Erro do campo de data na edição; `null` = ok.
  String? get dateError {
    if (!isEditing || editing == null) return null;
    final d = dateParts.date;
    if (d == null) return 'Informe uma data válida';
    final now = _clock();
    if (d.isAfter(DateTime(now.year, now.month, now.day))) return 'A data não pode ser no futuro';
    return null;
  }

  /// Data enviada no `PUT`: `null` se o dia não mudou (o backend mantém a
  /// atual, sem risco de mexer no fuso); senão o dia novo com a hora da
  /// original, para a ordem dentro do dia continuar a mesma.
  DateTime? get editedDate {
    final original = editing?.date;
    final d = dateParts.date;
    if (original == null || d == null) return null;
    if (d.year == original.year && d.month == original.month && d.day == original.day) return null;
    return DateTime(d.year, d.month, d.day, original.hour, original.minute, original.second).toUtc();
  }

  bool _prefilled = false;
  String? _baseline;

  void _prefill(ExpenseDetail detail, List<GroupMember> allMembers) {
    if (_prefilled) return;
    totalValue = (detail.amount * 100).round() / 100;
    descricao = detail.descricao;
    // A escolha já foi feita: nada de reserva/categoria automática por cima.
    _itemTouched = true;
    itemAutoPick = null;
    selectedItemId = detail.itemPlanejadoId;
    final categoria = detail.categoria?.trim().toLowerCase();
    chosenCategory = categoria == null || categoria.isEmpty ? null : categoria;
    dateParts = DateParts.of(detail.date);
    _applySplits(detail, allMembers);
    _prefilled = true;
    _baseline = _signature();
  }

  /// Reconstrói o "Como dividir" a partir dos `splits` (sempre em reais):
  ///
  /// - uma cota só, de quem pagou, com o valor todo: "Dividir com a panela"
  ///   desligado;
  /// - `Equal` com todo mundo da panela e as cotas iguais (com tolerância de
  ///   1 centavo do resto): modo Igual;
  /// - `Percentage`: modo Porcentagem, com `cota / total * 100` de cada um e
  ///   0% para quem ficou fora;
  /// - `FixedAmount`, ou `Equal` só com parte da panela: modo Valor fixo, com
  ///   a cota exata de cada um e R$ 0,00 para quem ficou fora.
  ///
  /// Quem está na divisão mas saiu da panela fica de fora (o backend recusa
  /// reenviar a cota dele, 400 "Participante não é membro ativo da panela")
  /// e vai para [removedParticipants]: a tela avisa que a divisão precisa
  /// ser revista. Se era Igual e sobrou a panela inteira, o Igual já
  /// redistribui sozinho; nos outros modos a divisão fica sem fechar até a
  /// pessoa ajustar.
  void _applySplits(ExpenseDetail detail, List<GroupMember> allMembers) {
    final activeIds = {for (final m in members) m.userId};
    final positive = detail.splits.where((s) => s.shareValue > 0.004).toList();
    final splits = positive.where((s) => activeIds.contains(s.userId)).toList();
    removedParticipants = [
      for (final s in positive)
        if (!activeIds.contains(s.userId))
          allMembers.where((m) => m.userId == s.userId).map((m) => m.nome).firstOrNull ?? 'Alguém',
    ];

    splitWithGroup = true;
    mode = SplitMode.igual;
    if (splits.isEmpty) return;

    final total = totalValue;
    final first = splits.first;
    final coversTotal = (first.shareValue - total).abs() <= 0.01;
    if (splits.length == 1 &&
        first.userId == payerId &&
        coversTotal &&
        (members.length > 1 || first.mode != 'Equal')) {
      splitWithGroup = false;
      return;
    }

    final byUser = {for (final s in splits) s.userId: s.shareValue};
    if (first.mode == 'Equal') {
      final sameSet = byUser.length == members.length && members.every((m) => byUser.containsKey(m.userId));
      // Com alguém removido as cotas antigas não batem mais com o Igual
      // novo, e tudo bem: o Igual reparte o total entre quem ficou.
      final equalShares = sameSet &&
          (removedParticipants.isNotEmpty ||
              members.every((m) => (equalShareFor(m.userId) - byUser[m.userId]!).abs() <= 0.011));
      if (equalShares) return;
    }

    if (first.mode == 'Percentage' && total > 0.009) {
      mode = SplitMode.porcentagem;
      for (final m in members) {
        _percentShares[m.userId] = (byUser[m.userId] ?? 0) / total * 100;
        _percentTouched.add(m.userId);
      }
      return;
    }

    mode = SplitMode.valorFixo;
    for (final m in members) {
      _fixedShares[m.userId] = byUser[m.userId] ?? 0;
      _fixedTouched.add(m.userId);
    }
  }

  /// O que vai no `PUT`, sem o rótulo do modo: trocar Igual por Valor fixo
  /// com as mesmas cotas não é alteração.
  String _signature() => [
        (totalValue * 100).round(),
        descricao.trim(),
        activeCategory ?? '',
        selectedItemId ?? '',
        '${dateParts.day}/${dateParts.month}/${dateParts.year}',
        for (final s in _buildSplits()) '${s.userId}:${(s.shareValue * 100).round()}',
      ].join('|');

  /// Na edição: algo diferente do que veio do `GET`.
  bool get hasChanges => _prefilled && _signature() != _baseline;

  /// Quem estava na divisão da despesa e saiu da panela (nomes).
  List<String> removedParticipants = const [];

  /// Salvar já corrige a divisão guardada (sem quem saiu), mesmo sem outra
  /// mudança no formulário.
  bool get _canSaveEdit => hasChanges || removedParticipants.isNotEmpty;

  /// Aviso da tela quando [removedParticipants] não está vazio.
  String? get splitReviewMessage {
    final names = removedParticipants;
    if (names.isEmpty) return null;
    final who = names.length == 1
        ? names.first
        : '${names.sublist(0, names.length - 1).join(', ')} e ${names.last}';
    final verb = names.length == 1 ? 'saiu da panela e estava' : 'saíram da panela e estavam';
    return '$who $verb nesta divisão. Revise como dividir antes de salvar.';
  }

  Future<List<PlanItem>> _loadPlanItemsSafely() async {
    try {
      return (await _planRepository.fetchPlan(groupId)).itens;
    } catch (_) {
      return [];
    }
  }

  // ---- Envelope (RF03) ---------------------------------------------------

  bool get hasPlanItems => planItems.isNotEmpty;

  PlanItem? get selectedItem {
    for (final i in planItems) {
      if (i.id == selectedItemId) return i;
    }
    return null;
  }

  /// Tocar o chip já selecionado desmarca (o vínculo é opcional). Depois de
  /// um toque a escolha é da pessoa: a descrição não troca mais a reserva.
  void selectItem(String? itemId) {
    selectedItemId = selectedItemId == itemId ? null : itemId;
    _itemTouched = true;
    itemAutoPick = null;
    notifyListeners();
  }

  /// Cria uma reserva no planejamento da panela sem sair da Nova despesa
  /// (autor, 31/10) e já desconta esta despesa dela. Devolve `null` ou o erro.
  Future<String?> createPlanItem(PlanItemInput input) async {
    try {
      final item = await _planRepository.createItem(groupId, input);
      planItems = [...planItems, item];
      selectedItemId = item.id;
      _itemTouched = true;
      itemAutoPick = null;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível criar a reserva. Tente de novo.';
    }
  }

  // ---- Reserva e categoria automáticas -------------------------------------

  /// A pessoa tocou num chip de reserva.
  bool _itemTouched = false;

  /// Por que a reserva marcada está marcada sem a pessoa ter tocado (o
  /// cartão avisa e explica como desfazer); `null` = escolha dela ou nenhuma.
  AutoPick? itemAutoPick;

  /// Palpite da IA para a descrição [_aiFor] (normalizada).
  String? _aiCategory;
  String? _aiFor;
  Timer? _aiDebounce;

  /// Espera a pessoa parar de digitar antes de perguntar à IA.
  static const aiDebounce = Duration(milliseconds: 600);

  static String _aiKey(String s) => s.trim().toLowerCase();

  String? get _aiCategoryNow => _aiFor != null && _aiFor == _aiKey(descricao) ? _aiCategory : null;

  /// A categoria destacada veio da IA (nada local reconheceu a descrição).
  bool get categoryFromAi =>
      chosenCategory == null && selectedItem == null && categoryKeyForDescription(descricao) == null && _aiCategoryNow != null;

  /// Marca a reserva que casa com a descrição ([matchPlanItem]); se a
  /// descrição mudou e não casa mais, desmarca o que tinha sido automático.
  void _autoPickItem() {
    if (_itemTouched || planItems.isEmpty) return;
    final match = matchPlanItem(descricao, planItems);
    if (match != null) {
      selectedItemId = match.id;
      itemAutoPick = AutoPick.description;
      return;
    }
    if (itemAutoPick == AutoPick.ai && _aiFor == _aiKey(descricao)) return;
    if (itemAutoPick != null) {
      selectedItemId = null;
      itemAutoPick = null;
    }
  }

  /// Pergunta à IA só quando o app não resolveu sozinho: sem categoria pela
  /// palavra-chave, ou com reservas e nenhuma casando.
  void _scheduleAi() {
    _aiDebounce?.cancel();
    final key = _aiKey(descricao);
    if (key.length < 3 || key == _aiFor) return;
    final needsCategory = chosenCategory == null && categoryKeyForDescription(descricao) == null;
    final needsItem = planItems.isNotEmpty && !_itemTouched && itemAutoPick != AutoPick.description;
    if (!needsCategory && !needsItem) return;
    _aiDebounce = Timer(aiDebounce, () => _askAi(key));
  }

  Future<void> _askAi(String key) async {
    // Roda sozinha enquanto a pessoa digita: sem permissão para a IA, não
    // chama nem pergunta (as palavras-chave do app continuam valendo).
    if (!await AiConsent.isGranted()) return;
    try {
      final guess = await _expenseRepository.guessCategory(groupId: groupId, descricao: descricao.trim());
      if (_disposed || _aiKey(descricao) != key) return;
      _aiFor = key;
      // "Outros" não ajuda a pessoa: melhor nenhum chip do que esse.
      _aiCategory = guess.categoria == 'outros' ? null : guess.categoria;
      final itemId = guess.itemPlanejadoId;
      if (itemId != null && !_itemTouched && itemAutoPick != AutoPick.description && planItems.any((i) => i.id == itemId)) {
        selectedItemId = itemId;
        itemAutoPick = AutoPick.ai;
      }
      notifyListeners();
    } catch (_) {
      // IA fora do ar: fica valendo só o que o app reconheceu sozinho.
    }
  }

  // ---- Categoria (HE04) ----------------------------------------------------

  /// Categoria escolhida à mão num chip (chave de `planCategories`). Só UI
  /// local — o backend não guarda categoria de despesa.
  String? chosenCategory;

  void chooseCategory(String key) {
    chosenCategory = chosenCategory == key ? null : key;
    notifyListeners();
  }

  /// Chip destacado (e categoria salva na despesa): o que a pessoa escolheu;
  /// senão a da reserva vinculada; senão a da palavra-chave; senão o
  /// palpite da IA.
  String? get activeCategory =>
      chosenCategory ?? selectedItem?.categoria ?? categoryKeyForDescription(descricao) ?? _aiCategoryNow;

  // ---- Campos simples --------------------------------------------------

  void setTotalValue(double value) {
    totalValue = value;
    notifyListeners();
  }

  void setDescricao(String value) {
    descricao = value;
    _autoPickItem();
    _scheduleAi();
    notifyListeners();
  }

  void setMode(SplitMode value) {
    mode = value;
    notifyListeners();
  }

  /// Desligado = despesa só de quem pagou: entra no total da panela, mas
  /// ninguém fica devendo (pedido do autor: "pagar individualmente, não
  /// necessariamente dividir").
  bool splitWithGroup = true;

  void setSplitWithGroup(bool value) {
    splitWithGroup = value;
    notifyListeners();
  }

  // ---- Cotas por membro --------------------------------------------------

  /// Cota "Igual" de cada membro, em centavos, com o resto da divisão
  /// distribuído nos primeiros membros da lista (ex: R$100 / 3 membros →
  /// R$33,34 + R$33,33 + R$33,33) — a soma bate exatamente com [totalValue]
  /// sempre, sem depender de arredondamento.
  List<int> get _equalSharesCents {
    final n = members.length;
    if (n == 0) return [];
    final totalCents = (totalValue * 100).round();
    final base = totalCents ~/ n;
    final remainder = totalCents % n;
    return List.generate(n, (i) => base + (i < remainder ? 1 : 0));
  }

  double equalShareFor(String userId) {
    final index = members.indexWhere((m) => m.userId == userId);
    final cents = _equalSharesCents;
    if (index < 0 || index >= cents.length) return 0;
    return cents[index] / 100;
  }

  double percentDefaultFor(String userId) => members.isEmpty ? 0 : 100 / members.length;

  bool isPercentTouched(String userId) => _percentTouched.contains(userId);

  double percentShareFor(String userId) =>
      _percentTouched.contains(userId) ? (_percentShares[userId] ?? 0) : percentDefaultFor(userId);

  void setPercentShare(String userId, double value) {
    _percentShares[userId] = value;
    _percentTouched.add(userId);
    notifyListeners();
  }

  bool isFixedTouched(String userId) => _fixedTouched.contains(userId);

  double fixedShareFor(String userId) =>
      _fixedTouched.contains(userId) ? (_fixedShares[userId] ?? 0) : equalShareFor(userId);

  void setFixedShare(String userId, double value) {
    _fixedShares[userId] = value;
    _fixedTouched.add(userId);
    notifyListeners();
  }

  // ---- Derivados ---------------------------------------------------------

  /// Soma das cotas no modo atual, já convertida para reais.
  double get allocatedValue {
    if (!splitWithGroup) return totalValue;
    switch (mode) {
      case SplitMode.igual:
        return totalValue;
      case SplitMode.porcentagem:
        return members.fold(0.0, (sum, m) => sum + percentShareFor(m.userId) / 100 * totalValue);
      case SplitMode.valorFixo:
        return members.fold(0.0, (sum, m) => sum + fixedShareFor(m.userId));
    }
  }

  /// `total - alocado`. Positivo = ainda falta atribuir; negativo = a soma
  /// das cotas já passou do total.
  double get remaining => totalValue - allocatedValue;

  /// Tolerância de 1 centavo por arredondamento (handoff: "salvar só
  /// habilita quando fecha").
  bool get closes => remaining.abs() <= 0.01;

  /// Algo já foi preenchido (valor ou descrição) — fechar a tela pede
  /// confirmação antes de descartar (M6 do piloto).
  bool get hasUnsavedInput => isEditing ? hasChanges : totalValue > 0.009 || descricao.trim().isNotEmpty;

  bool get canSubmit =>
      descricao.trim().isNotEmpty &&
      totalValue > 0.009 &&
      members.isNotEmpty &&
      closes &&
      !submitting &&
      (!isEditing || (!editBlocked && dateError == null && _canSaveEdit));

  /// Por que "Salvar despesa" está desabilitado (HE11) — mostrado acima do
  /// botão. `null` = pode salvar (ou já está salvando).
  String? get disabledReason {
    if (submitting) return null;
    if (totalValue <= 0.009) return 'Informe o valor';
    if (descricao.trim().isEmpty) return 'Escreva uma descrição';
    if (members.isEmpty) return 'Ninguém na panela para dividir';
    if (!closes) return 'A divisão ainda não fecha';
    if (isEditing) {
      final dateIssue = dateError;
      if (dateIssue != null) return dateIssue;
      if (!_canSaveEdit) return 'Nenhuma alteração para salvar';
    }
    return null;
  }

  /// Texto + cor do "restante" ao lado do título "Como dividir".
  ///
  /// Pós-piloto (M3): o antigo "fecha em R$ 0,00" era igual com valor zero e
  /// com o valor todo dividido — ambíguo. Agora: sem valor → neutro e vazio;
  /// fechou → "dividido certinho" (verde, com ✓ desenhado pelo cartão);
  /// falta → "faltam R$ X"; passou → "passou R$ X" (os dois em `pagar`). No
  /// modo Porcentagem a diferença sai em pontos percentuais.
  RestanteInfo get restante {
    if (totalValue <= 0.009) {
      return const RestanteInfo(label: '', tone: RestanteTone.neutral);
    }
    if (!splitWithGroup) {
      return RestanteInfo(label: payerIsYou ? 'Só você' : 'Só $payerFirstName', tone: RestanteTone.neutral);
    }
    if (closes) {
      return const RestanteInfo(label: 'Dividido certinho', tone: RestanteTone.receber);
    }
    final r = remaining;
    final verb = r > 0 ? 'Faltam' : 'Passou';
    if (mode == SplitMode.porcentagem) {
      final totalPercent = members.fold(0.0, (sum, m) => sum + percentShareFor(m.userId));
      final diff = (100 - totalPercent).abs();
      final rounded = (diff * 10).round() / 10;
      final text = rounded == rounded.roundToDouble() ? rounded.round().toString() : rounded.toStringAsFixed(1);
      return RestanteInfo(label: '$verb $text%', tone: RestanteTone.pagar);
    }
    return RestanteInfo(label: '$verb ${_moneyFormatter.format(r.abs())}', tone: RestanteTone.pagar);
  }

  // ---- Salvar --------------------------------------------------------------

  List<ExpenseSplitInput> _buildSplits() {
    final n = members.length;
    if (n == 0) return [];
    final totalCents = (totalValue * 100).round();
    if (!splitWithGroup) {
      return [ExpenseSplitInput(userId: payerId, mode: 'FixedAmount', shareValue: totalCents / 100)];
    }

    late final List<int> rawCents;
    late final String modeLabel;
    switch (mode) {
      case SplitMode.igual:
        rawCents = _equalSharesCents;
        modeLabel = 'Equal';
      case SplitMode.porcentagem:
        rawCents = members.map((m) => (percentShareFor(m.userId) / 100 * totalValue * 100).round()).toList();
        modeLabel = 'Percentage';
      case SplitMode.valorFixo:
        rawCents = members.map((m) => (fixedShareFor(m.userId) * 100).round()).toList();
        modeLabel = 'FixedAmount';
    }

    // Corrige qualquer sobra/falta de centavo de arredondamento na maior
    // cota, pra garantir que a soma enviada bate exatamente com o valor
    // total (mesmo que a validação de "fecha" tolere até 1 centavo). Na
    // maior, não na última: a última pode ser um 0% que não deve virar 1
    // centavo.
    final sum = rawCents.fold(0, (s, c) => s + c);
    final diff = totalCents - sum;
    final reconciled = [...rawCents];
    if (diff != 0 && reconciled.isNotEmpty) {
      var largest = 0;
      for (var i = 1; i < reconciled.length; i++) {
        if (reconciled[i] > reconciled[largest]) largest = i;
      }
      reconciled[largest] += diff;
    }

    // Cota zero não é participação (0% pra alguém = fora da divisão).
    return [
      for (var i = 0; i < n; i++)
        if (reconciled[i] > 0)
          ExpenseSplitInput(userId: members[i].userId, mode: modeLabel, shareValue: reconciled[i] / 100),
    ];
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;

    submitting = true;
    submitError = null;
    notifyListeners();

    try {
      if (isEditing) {
        await _expenseRepository.updateExpense(
          expenseId: expenseId!,
          descricao: descricao.trim(),
          valor: totalValue,
          data: editedDate,
          splits: _buildSplits(),
          itemPlanejadoId: selectedItemId,
          categoria: activeCategory,
        );
        // Salvo: sair agora não é "sair sem salvar".
        _baseline = _signature();
        return true;
      }
      await _expenseRepository.createExpense(
        groupId: groupId,
        descricao: descricao.trim(),
        valor: totalValue,
        pagadorNome: currentUserName,
        data: expenseDate,
        splits: _buildSplits(),
        itemPlanejadoId: selectedItemId,
        categoria: activeCategory,
      );
      return true;
    } on ApiException catch (e) {
      submitError = e.message;
      return false;
    } catch (_) {
      submitError = isEditing ? 'Não foi possível salvar as alterações.' : 'Não foi possível salvar a despesa.';
      return false;
    } finally {
      submitting = false;
      notifyListeners();
    }
  }

  // ---- Ler cupom -----------------------------------------------------------

  ReceiptScanStatus receiptStatus = ReceiptScanStatus.idle;

  /// Bytes da foto enviada (já comprimida), só para a miniatura.
  Uint8List? receiptPhoto;
  ReceiptReading? receipt;
  String? receiptError;

  /// Cada leitura ganha um número; resposta de uma leitura cancelada ou
  /// substituída por outra é ignorada.
  int _scanSeq = 0;
  Completer<void>? _receiptCancel;

  /// O que a última leitura aplicada pôs nos campos: se a pessoa não mexeu
  /// depois, ler outro cupom pode sobrescrever sem perguntar.
  double? _appliedTotal;
  String? _appliedDescricao;

  bool get readingReceipt => receiptStatus == ReceiptScanStatus.reading;

  /// A data do cupom só vale se não estiver no futuro (leitura errada da IA).
  bool get receiptDateUsable {
    final d = receipt?.data;
    if (d == null) return false;
    final now = _clock();
    return !d.isAfter(DateTime(now.year, now.month, now.day));
  }

  /// Data enviada em `POST /api/expenses`: a do cupom (meio-dia local, em
  /// UTC, para não virar o dia anterior no fuso de Brasília) enquanto o
  /// cartão "Lido do cupom" estiver na tela; senão `null` (o backend usa
  /// "agora").
  DateTime? get expenseDate {
    if (receiptStatus != ReceiptScanStatus.done || !receiptDateUsable) return null;
    final d = receipt!.data!;
    return DateTime(d.year, d.month, d.day, 12).toUtc();
  }

  /// A pessoa já digitou valor ou descrição (diferentes do que o último
  /// cupom preencheu): aplicar uma leitura nova precisa perguntar antes.
  bool get receiptNeedsOverwriteConfirmation {
    if (!hasUnsavedInput) return false;
    final sameAsApplied = _appliedTotal != null &&
        (totalValue - _appliedTotal!).abs() < 0.005 &&
        descricao == _appliedDescricao;
    return !sameAsApplied;
  }

  /// Envia a foto para a IA. Devolve a leitura (ainda **não** aplicada nos
  /// campos, ver [applyReceipt]) ou `null` se deu erro ou foi cancelada.
  Future<ReceiptReading?> scanReceipt(Uint8List bytes, {String filename = 'cupom.jpg'}) async {
    if (!(_receiptCancel?.isCompleted ?? true)) _receiptCancel!.complete();
    final seq = ++_scanSeq;
    receiptPhoto = bytes;
    receipt = null;
    receiptError = null;

    if (bytes.length > ReceiptRepository.maxBytes) {
      receiptStatus = ReceiptScanStatus.error;
      receiptError = 'A foto ficou grande demais (máximo 5 MB). Tente outra foto.';
      notifyListeners();
      return null;
    }

    final cancel = Completer<void>();
    _receiptCancel = cancel;
    receiptStatus = ReceiptScanStatus.reading;
    notifyListeners();

    try {
      final reading = await _receiptRepository.readReceipt(
        groupId: groupId,
        bytes: bytes,
        filename: filename,
        cancel: cancel.future,
      );
      if (seq != _scanSeq) return null;
      receipt = reading;
      receiptStatus = ReceiptScanStatus.done;
      return reading;
    } on ReceiptCancelled {
      return null;
    } on ApiException catch (e) {
      if (seq != _scanSeq) return null;
      receiptError = receiptErrorMessage(e);
      receiptStatus = ReceiptScanStatus.error;
      return null;
    } catch (_) {
      if (seq != _scanSeq) return null;
      receiptError = receiptRetryMessage;
      receiptStatus = ReceiptScanStatus.error;
      return null;
    } finally {
      if (seq == _scanSeq && !_disposed) {
        _receiptCancel = null;
        notifyListeners();
      }
    }
  }

  static const receiptRetryMessage = 'Não deu pra ler agora. Tente de novo.';

  /// Mensagem amigável por status: 422 (não leu o valor) e 400/403/404 usam
  /// a mensagem de negócio do backend; 503 = sem chave de IA; 502, outros
  /// 5xx e falha de rede (sem status) = tentar de novo.
  static String receiptErrorMessage(ApiException e) {
    final status = e.statusCode;
    if (status == 503) return 'Leitura de cupom indisponível no momento.';
    if (status == null || status >= 500) return receiptRetryMessage;
    return e.message;
  }

  /// "Cancelar" enquanto lê: aborta o envio e volta ao formulário como
  /// estava.
  void cancelReceipt() {
    if (!readingReceipt) return;
    _scanSeq++;
    if (!(_receiptCancel?.isCompleted ?? true)) _receiptCancel!.complete();
    _receiptCancel = null;
    clearReceipt();
  }

  /// Tira o cartão do cupom (e a data dele do payload); os campos ficam como
  /// estão.
  void clearReceipt() {
    receiptStatus = ReceiptScanStatus.idle;
    receiptPhoto = null;
    receipt = null;
    receiptError = null;
    notifyListeners();
  }

  /// Preenche valor total, descrição e categoria com a leitura. Com
  /// [overwrite] falso, só os campos vazios (a pessoa escolheu "Manter o que
  /// digitei"). Nada é salvo: a pessoa revisa e toca "Salvar despesa".
  void applyReceipt({bool overwrite = true}) {
    final r = receipt;
    if (r == null) return;
    if (r.valor > 0 && (overwrite || totalValue <= 0.009)) {
      totalValue = (r.valor * 100).round() / 100;
    }
    if (r.descricao.isNotEmpty && (overwrite || descricao.trim().isEmpty)) {
      descricao = r.descricao;
      // A categoria acompanha a descrição: se a descrição digitada ficou, o
      // chip continua o que a pessoa tinha.
      chosenCategory = planCategoryFor(r.categoria).key;
      _autoPickItem();
      _scheduleAi();
    }
    _appliedTotal = totalValue;
    _appliedDescricao = descricao;
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _aiDebounce?.cancel();
    if (!(_receiptCancel?.isCompleted ?? true)) _receiptCancel!.complete();
    super.dispose();
  }
}
