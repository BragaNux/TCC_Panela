import 'package:flutter/foundation.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/load_status.dart';
import '../../../groups/data/group_models.dart';
import '../../../groups/data/group_repository.dart';
import '../../data/plan_draft_store.dart';
import '../../data/plan_models.dart';
import '../../data/plan_repository.dart';
import '../widgets/plan_format.dart' show planEventDays;

/// Uma sugestão da IA na lista "aceitar/editar" da `PlanScreen`: começa
/// marcada, com o valor sugerido; o usuário pode desmarcar ou trocar o valor
/// antes de "Adicionar N itens".
class SuggestionDraft {
  SuggestionDraft({
    required this.descricao,
    required this.categoria,
    required this.valorPrevisto,
    required this.justificativa,
    this.selected = true,
  });

  final String descricao;
  final String categoria;
  double valorPrevisto;
  final String justificativa;
  bool selected;

  PlanItemInput toInput() => PlanItemInput(descricao: descricao, categoria: categoria, valorPrevisto: valorPrevisto);
}

/// Estado + lógica da `PlanScreen` (RF03). Carrega grupo + membros ativos +
/// planejamento em paralelo e expõe as ações de escrita (cabeçalho, itens,
/// sugestão/aceite em lote). Toda escrita recarrega o `GET .../plan` depois,
/// porque só ele traz o `progresso` recalculado (os endpoints de item
/// devolvem só o item).
class PlanViewModel extends ChangeNotifier {
  PlanViewModel({
    required this.groupId,
    required this.currentUserId,
    this.autoSuggest = false,
    PlanRepository? planRepository,
    GroupRepository? groupRepository,
    PlanDraftStore? draftStore,
  })  : _planRepository = planRepository ?? PlanRepository(),
        _groupRepository = groupRepository ?? GroupRepository(),
        _draftStore = draftStore ?? const PlanDraftStore() {
    load();
  }

  final String groupId;
  final String currentUserId;

  /// Dispara `suggest()` assim que a tela carrega. Desde o piloto de
  /// usabilidade (A2) nenhuma tela passa `true` — o card "Planejar com IA"
  /// só abre a tela e a pessoa pede a sugestão lá dentro. Mantido para uso
  /// futuro (ex.: atalho explícito "sugerir agora").
  final bool autoSuggest;

  final PlanRepository _planRepository;
  final GroupRepository _groupRepository;
  final PlanDraftStore _draftStore;

  /// Há um rascunho guardado no aparelho que ainda não foi salvo (ver
  /// [PlanDraftStore]). A `PlanScreen` mostra o aviso "não salvo".
  bool hasStoredDraft = false;

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  Group? group;
  List<GroupMember> members = [];

  /// O que está gravado no servidor.
  PlanSnapshot _saved = PlanSnapshot.empty;

  /// O que a tela mostra: o rascunho enquanto o passo a passo está aberto
  /// ([editing]), senão o gravado. Os cartões e diálogos leem só daqui, então
  /// servem pros dois modos sem saber em qual estão.
  PlanSnapshot get plan => editing ? _draftSnapshot() : _saved;

  // ---- Rascunho do passo a passo -------------------------------------------
  //
  // Pedido do autor (29/10): planejar em etapas (evento, reservas, revisar) e
  // só gravar no "Salvar planejamento". Enquanto [editing], toda escrita
  // (evento, descrição, reservas, sugestões aceitas) muda só a memória;
  // [commitDraft] compara com [_saved] e manda só as diferenças.

  bool editing = false;
  DateTime? _draftDate;
  DateTime? _draftDataFim;
  String? _draftLocal;
  double? _draftBudget;
  String _draftDescricao = '';
  List<PlanItem> _draftItems = [];
  int _draftSeq = 0;

  /// Alguma escrita teve sucesso desde que a tela abriu — quem abriu a
  /// `PlanScreen` (1b) usa isso pra recarregar ao voltar (`pop(changed)`).
  bool changed = false;

  bool saving = false;

  bool suggesting = false;
  String? suggestError;
  List<SuggestionDraft>? suggestions;
  bool suggestionIsFallback = false;

  bool _autoSuggestDone = false;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Sair da tela ou da panela com uma busca em andamento não pode dar erro.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  /// [silent]: recarrega com a tela montada (aba Plano, depois de lançar uma
  /// despesa), sem voltar pro esqueleto e, se falhar, mantendo o que já estava.
  Future<void> load({bool silent = false}) async {
    final keepOnFailure = silent && status == LoadStatus.loaded;
    if (!keepOnFailure) {
      status = LoadStatus.loading;
      errorMessage = null;
      notifyListeners();
    }

    try {
      final results = await Future.wait([
        _groupRepository.fetchGroup(groupId),
        _groupRepository.fetchMembers(groupId),
        _planRepository.fetchPlan(groupId),
      ]);
      group = results[0] as Group;
      members = (results[1] as List<GroupMember>).where((m) => m.isActive).toList();
      _saved = results[2] as PlanSnapshot;
      hasStoredDraft = await _draftStore.exists(currentUserId, groupId);
      status = LoadStatus.loaded;
    } catch (e) {
      if (!keepOnFailure) {
        errorMessage = e is ApiException ? e.message : 'Não foi possível carregar o planejamento.';
        status = LoadStatus.error;
      }
    }
    notifyListeners();

    if (status == LoadStatus.loaded && autoSuggest && !_autoSuggestDone && !readOnly) {
      _autoSuggestDone = true;
      await suggest();
    }
  }

  // ---- Derivados -----------------------------------------------------------

  /// Panela finalizada: o backend rejeita qualquer escrita (400), então a
  /// tela desabilita os botões e mostra o motivo.
  bool get readOnly => group?.finalizado ?? false;

  String? get readOnlyReason =>
      readOnly ? 'Panela encerrada: o planejamento fica só pra consulta.' : null;

  List<PlanItem> get items => plan.itens;
  PlanInfo? get info => plan.plano;
  PlanProgress get progress => plan.progresso;

  double get planejadoTotal => plan.planejadoTotal;
  double get realizadoTotal => plan.realizadoTotal;
  bool get estourou => plan.estourou;
  bool get hasContent => plan.hasContent;

  /// Parte do teto (`orcamentoTotal`) que ainda não foi reservada em
  /// envelopes — `null` sem teto definido ou quando os envelopes já cobrem
  /// o teto todo (M7 do piloto: nada na tela falava em "reservar").
  double? get unreservedAmount {
    final teto = info?.orcamentoTotal;
    if (teto == null || teto <= 0) return null;
    final rest = teto - progress.somaItens;
    return rest > 0.009 ? rest : null;
  }

  /// Descrição da panela como a tela deve mostrar (a do rascunho, no passo a
  /// passo).
  String get descricao => editing ? _draftDescricao : (group?.descricao ?? '');

  /// A IA de sugestão usa o nome e a descrição da panela; sem descrição a
  /// sugestão tende a sair genérica (A2 do piloto) — a tela avisa.
  bool get groupHasDescription => descricao.trim().isNotEmpty;

  /// Nome de exibição do responsável: "Você" pro usuário logado, senão o
  /// nome que a API já devolve junto do item.
  String? responsavelLabel(PlanItem item) {
    if (item.responsavelUserId == null) return null;
    if (item.responsavelUserId == currentUserId) return 'Você';
    return item.responsavelNome ?? _memberName(item.responsavelUserId!);
  }

  String _memberName(String userId) {
    for (final m in members) {
      if (m.userId == userId) return m.nome;
    }
    return 'Desconhecido';
  }

  // ---- Escrita -----------------------------------------------------------

  /// Executa uma escrita e recarrega o plano. Devolve a mensagem de erro
  /// (pronta pra mostrar) ou `null` em caso de sucesso.
  Future<String?> _write(Future<void> Function() action) async {
    if (readOnly) return readOnlyReason;
    saving = true;
    notifyListeners();
    try {
      await action();
      _saved = await _planRepository.fetchPlan(groupId);
      changed = true;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível salvar. Tente de novo.';
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<String?> savePlan({DateTime? dataPrevista, DateTime? dataFim, String? local, double? orcamentoTotal}) {
    if (editing) {
      _draftDate = dataPrevista;
      _draftDataFim = dataFim;
      _draftLocal = local;
      _draftBudget = orcamentoTotal;
      notifyListeners();
      return Future.value();
    }
    return _write(() async {
      await _planRepository.updatePlan(
        groupId,
        dataPrevista: dataPrevista,
        dataFim: dataFim,
        local: local,
        orcamentoTotal: orcamentoTotal,
      );
    });
  }

  /// Grava a descrição da panela (`PUT /api/groups/{id}`, mantendo o nome) —
  /// é o contexto que a IA de sugestão usa. Devolve a mensagem de erro ou
  /// `null`. Marca [changed] pra 1b recarregar a panela ao voltar.
  Future<String?> saveGroupDescription(String descricao) async {
    final g = group;
    if (g == null) return 'Panela não carregada.';
    if (readOnly) return readOnlyReason;
    if (editing) {
      _draftDescricao = descricao.trim();
      notifyListeners();
      return null;
    }
    saving = true;
    notifyListeners();
    try {
      group = await _groupRepository.updateGroup(groupId, nome: g.nome, descricao: descricao.trim());
      changed = true;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Não foi possível salvar a descrição. Tente de novo.';
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<String?> addItem(PlanItemInput input) {
    if (editing) {
      _draftItems = [..._draftItems, _draftItem(input)];
      notifyListeners();
      return Future.value();
    }
    return _write(() => _planRepository.createItem(groupId, input));
  }

  Future<String?> editItem(String itemId, PlanItemInput input) {
    if (editing) {
      _draftItems = [
        for (final i in _draftItems) i.id == itemId ? _draftItem(input, keep: i) : i,
      ];
      notifyListeners();
      return Future.value();
    }
    return _write(() => _planRepository.updateItem(groupId, itemId, input));
  }

  Future<String?> removeItem(String itemId) {
    if (editing) {
      _draftItems = _draftItems.where((i) => i.id != itemId).toList();
      notifyListeners();
      return Future.value();
    }
    return _write(() => _planRepository.deleteItem(groupId, itemId));
  }

  // ---- Sugestão por IA -----------------------------------------------------

  /// `descricaoEvento` = nome da panela e `contextoAdicional` = descrição da
  /// panela (decisão da spec: não pedimos texto extra ao usuário).
  Future<void> suggest() async {
    if (readOnly || suggesting) return;
    suggesting = true;
    suggestError = null;
    notifyListeners();

    try {
      final g = group;
      final result = await _planRepository.suggestItems(
        groupId,
        descricaoEvento: g?.nome ?? 'Evento',
        contextoAdicional: suggestionContext(),
      );
      suggestions = [
        for (final s in result.itens)
          SuggestionDraft(
            descricao: s.descricao,
            categoria: s.categoria,
            valorPrevisto: s.valorPrevisto,
            justificativa: s.justificativa,
          ),
      ];
      suggestionIsFallback = result.isFallback;
    } on ApiException catch (e) {
      suggestError = e.message;
    } catch (_) {
      suggestError = 'Não foi possível gerar sugestões agora.';
    } finally {
      suggesting = false;
      notifyListeners();
    }
  }

  void toggleSuggestion(int index) {
    final list = suggestions;
    if (list == null || index < 0 || index >= list.length) return;
    list[index].selected = !list[index].selected;
    notifyListeners();
  }

  void setSuggestionValue(int index, double value) {
    final list = suggestions;
    if (list == null || index < 0 || index >= list.length) return;
    list[index].valorPrevisto = value;
    notifyListeners();
  }

  void clearSuggestions() {
    suggestions = null;
    suggestError = null;
    notifyListeners();
  }

  int get selectedSuggestionCount => suggestions?.where((s) => s.selected).length ?? 0;

  double get selectedSuggestionTotal {
    var total = 0.0;
    for (final s in suggestions ?? const <SuggestionDraft>[]) {
      if (s.selected) total += s.valorPrevisto;
    }
    return total;
  }

  /// `POST .../items/bulk` só com as sugestões marcadas (e com os valores
  /// editados). Limpa a lista de sugestões ao gravar com sucesso.
  Future<String?> acceptSuggestions() async {
    final selected = suggestions?.where((s) => s.selected).map((s) => s.toInput()).toList() ?? [];
    if (selected.isEmpty) return 'Marque ao menos um item.';
    if (editing) {
      _draftItems = [..._draftItems, for (final input in selected) _draftItem(input)];
      suggestions = null;
      suggestionIsFallback = false;
      notifyListeners();
      return null;
    }
    final error = await _write(() => _planRepository.createItemsBulk(groupId, selected));
    if (error == null) {
      suggestions = null;
      suggestionIsFallback = false;
      notifyListeners();
    }
    return error;
  }

  /// O que vai pra IA além do nome da panela: a descrição e o que já se sabe
  /// do evento. Antes ia só a descrição, e a IA sugeria sem saber data, local
  /// nem teto (o autor viu gente pedir sugestão antes de dizer a data).
  String? suggestionContext() {
    final linhas = <String>[];
    final d = descricao.trim();
    if (d.isNotEmpty) linhas.add(d);
    final p = plan.plano;
    if (p?.dataPrevista != null) {
      final dias = planEventDays(p!.dataPrevista!, p.dataFim);
      linhas.add(dias > 1
          ? 'Data do evento: ${_dateLabel(p.dataPrevista!)} a ${_dateLabel(p.dataFim!)} ($dias dias).'
          : 'Data do evento: ${_dateLabel(p.dataPrevista!)}${_hoursLabel(p.dataPrevista!, p.dataFim)} (um dia só).');
    }
    if ((p?.local ?? '').trim().isNotEmpty) linhas.add('Local: ${p!.local!.trim()}.');
    if (p?.orcamentoTotal != null) {
      linhas.add('Orçamento total: R\$ ${p!.orcamentoTotal!.toStringAsFixed(2).replaceAll('.', ',')}.');
    }
    if (plan.itens.isNotEmpty) {
      final ja = plan.itens.map((i) => '${i.descricao} (R\$ ${i.valorPrevisto.toStringAsFixed(2).replaceAll('.', ',')})');
      linhas.add('Já reservado: ${ja.join('; ')}. Sugira só o que falta.');
    }
    return linhas.isEmpty ? null : linhas.join('\n');
  }

  /// ", das 19:00 às 23:00" quando há hora; vazio sem hora.
  static String _hoursLabel(DateTime start, DateTime? end) {
    String two(int n) => n.toString().padLeft(2, '0');
    final s = start.toLocal();
    final e = end?.toLocal();
    final hasStart = s.hour != 0 || s.minute != 0;
    final hasEnd = e != null && (e.hour != 0 || e.minute != 0);
    if (hasStart && hasEnd) return ', das ${two(s.hour)}:${two(s.minute)} às ${two(e.hour)}:${two(e.minute)}';
    if (hasStart) return ', às ${two(s.hour)}:${two(s.minute)}';
    if (hasEnd) return ', até ${two(e.hour)}:${two(e.minute)}';
    return '';
  }

  static String _dateLabel(DateTime date) {
    final l = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(l.day)}/${two(l.month)}/${l.year}';
  }

  // ---- Passo a passo -------------------------------------------------------

  /// Abre o rascunho a partir do que está gravado.
  void startEditing() {
    if (readOnly) return;
    final p = _saved.plano;
    _draftDate = p?.dataPrevista?.toLocal();
    _draftDataFim = p?.dataFim?.toLocal();
    _draftLocal = p?.local;
    _draftBudget = p?.orcamentoTotal;
    _draftDescricao = (group?.descricao ?? '').trim();
    _draftItems = List.of(_saved.itens);
    suggestions = null;
    suggestError = null;
    editing = true;
    notifyListeners();
  }

  /// Sai do passo a passo sem gravar nada.
  void discardDraft() {
    editing = false;
    suggestions = null;
    suggestError = null;
    notifyListeners();
  }

  /// O evento e a descrição como estão gravados (fora do rascunho): a tela
  /// do passo a passo compara com o que está digitado pra saber se há algo a
  /// perder.
  PlanInfo? get savedInfo => _saved.plano;
  String get savedDescricao => (group?.descricao ?? '').trim();

  /// Etapa 1 completa: a IA e as reservas dependem da data do evento.
  bool get draftEventReady => _draftDate != null;

  bool get hasDraftChanges {
    if (!editing) return false;
    if (_draftDescricao != (group?.descricao ?? '').trim()) return true;
    if (!_sameEvent(_saved.plano)) return true;
    if (_draftItems.length != _saved.itens.length) return true;
    final savedById = {for (final s in _saved.itens) s.id: s};
    return _draftItems.any((d) => savedById[d.id] == null || !_sameItem(savedById[d.id]!, d));
  }

  /// "Salvar planejamento": grava só o que mudou, na ordem descrição →
  /// evento → exclusões → edições → novas (em lote, atômico, por último). Se
  /// algo falhar, recarrega o gravado e mantém o rascunho: tentar de novo
  /// recompara e não repete o que já foi.
  Future<String?> commitDraft() async {
    if (!editing) return null;
    if (readOnly) return readOnlyReason;
    saving = true;
    notifyListeners();
    try {
      final g = group!;
      if (_draftDescricao != g.descricao.trim()) {
        group = await _groupRepository.updateGroup(groupId, nome: g.nome, descricao: _draftDescricao);
      }
      if (!_sameEvent(_saved.plano)) {
        await _planRepository.updatePlan(
          groupId,
          dataPrevista: _draftDate,
          dataFim: _draftDataFim,
          local: (_draftLocal ?? '').trim().isEmpty ? null : _draftLocal!.trim(),
          orcamentoTotal: _draftBudget,
        );
      }
      final draftIds = _draftItems.map((i) => i.id).toSet();
      for (final s in _saved.itens) {
        if (!draftIds.contains(s.id)) await _planRepository.deleteItem(groupId, s.id);
      }
      final savedById = {for (final s in _saved.itens) s.id: s};
      final novos = <PlanItemInput>[];
      for (final d in _draftItems) {
        final original = savedById[d.id];
        if (original == null) {
          novos.add(_inputOf(d));
        } else if (!_sameItem(original, d)) {
          await _planRepository.updateItem(groupId, d.id, _inputOf(d));
        }
      }
      if (novos.isNotEmpty) await _planRepository.createItemsBulk(groupId, novos);
      _saved = await _planRepository.fetchPlan(groupId);
      editing = false;
      changed = true;
      await _draftStore.clear(currentUserId, groupId);
      hasStoredDraft = false;
      return null;
    } on ApiException catch (e) {
      await _reloadSaved();
      return e.message;
    } catch (_) {
      await _reloadSaved();
      return 'Não foi possível salvar o planejamento. Tente de novo.';
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  // ---- Rascunho guardado no aparelho --------------------------------------

  /// Grava o rascunho no aparelho. [form] é o que está digitado na etapa do
  /// evento e ainda não passou pro viewmodel; [dirty] diz se há algo a
  /// guardar (sem mudança nenhuma, apaga, pra não avisar "não salvo" à toa).
  Future<void> persistDraft({required int step, required Map<String, dynamic> form, required bool dirty}) async {
    if (!editing) return;
    if (!dirty && !hasDraftChanges) {
      // Só apaga se havia algo: `forgetStoredDraft` avisa os ouvintes, e a
      // tela grava de novo quando é avisada.
      if (hasStoredDraft) await forgetStoredDraft();
      return;
    }
    hasStoredDraft = true;
    await _draftStore.save(currentUserId, groupId, {
      'step': step,
      'form': form,
      'dataPrevista': _draftDate?.toIso8601String(),
      'dataFim': _draftDataFim?.toIso8601String(),
      'local': _draftLocal,
      'orcamentoTotal': _draftBudget,
      'descricao': _draftDescricao,
      'itens': [
        for (final i in _draftItems)
          {
            'id': i.id,
            'descricao': i.descricao,
            'categoria': i.categoria,
            'valorPrevisto': i.valorPrevisto,
            'responsavelUserId': i.responsavelUserId,
          },
      ],
    });
  }

  /// Retoma, por cima do rascunho recém-aberto, o que ficou guardado no
  /// aparelho. Devolve os dados (a tela usa `step` e `form`) ou `null`
  /// se não havia nada. Reserva que já não existe no servidor volta como nova.
  Future<Map<String, dynamic>?> resumeStoredDraft() async {
    if (!editing) return null;
    final data = await _draftStore.load(currentUserId, groupId);
    if (data == null) {
      hasStoredDraft = false;
      return null;
    }
    try {
      DateTime? date(Object? v) => v is String ? DateTime.tryParse(v) : null;
      _draftDate = date(data['dataPrevista']);
      _draftDataFim = date(data['dataFim']);
      _draftLocal = data['local'] as String?;
      _draftBudget = (data['orcamentoTotal'] as num?)?.toDouble();
      _draftDescricao = (data['descricao'] as String?) ?? _draftDescricao;
      final savedById = {for (final s in _saved.itens) s.id: s};
      final itens = <PlanItem>[];
      for (final raw in (data['itens'] as List? ?? const [])) {
        final m = raw as Map<String, dynamic>;
        final keep = savedById[m['id']];
        final input = PlanItemInput(
          descricao: m['descricao'] as String,
          categoria: m['categoria'] as String,
          valorPrevisto: (m['valorPrevisto'] as num).toDouble(),
          responsavelUserId: m['responsavelUserId'] as String?,
        );
        _draftItems = itens;
        itens.add(_draftItem(input, keep: keep));
      }
      _draftItems = itens;
      hasStoredDraft = true;
      notifyListeners();
      return data;
    } catch (_) {
      // Formato estranho (versão antiga, arquivo corrompido): começa do zero.
      await forgetStoredDraft();
      startEditing();
      return null;
    }
  }

  /// Descarta de vez o rascunho guardado (a pessoa escolheu "Descartar").
  Future<void> forgetStoredDraft() async {
    hasStoredDraft = false;
    await _draftStore.clear(currentUserId, groupId);
    notifyListeners();
  }

  Future<void> _reloadSaved() async {
    try {
      _saved = await _planRepository.fetchPlan(groupId);
      changed = true;
    } catch (_) {}
  }

  PlanItem _draftItem(PlanItemInput input, {PlanItem? keep}) => PlanItem(
        id: keep?.id ?? 'rascunho-${++_draftSeq}',
        descricao: input.descricao,
        categoria: input.categoria,
        valorPrevisto: input.valorPrevisto,
        responsavelUserId: input.responsavelUserId,
        responsavelNome: input.responsavelUserId == null ? null : _memberName(input.responsavelUserId!),
        valorRealizado: keep?.valorRealizado ?? 0,
        despesasVinculadas: keep?.despesasVinculadas ?? 0,
        ordem: keep?.ordem ?? _draftItems.length,
      );

  static PlanItemInput _inputOf(PlanItem i) => PlanItemInput(
        descricao: i.descricao,
        categoria: i.categoria,
        valorPrevisto: i.valorPrevisto,
        responsavelUserId: i.responsavelUserId,
      );

  static bool _sameItem(PlanItem a, PlanItem b) =>
      a.descricao == b.descricao &&
      a.categoria == b.categoria &&
      (a.valorPrevisto - b.valorPrevisto).abs() < 0.005 &&
      a.responsavelUserId == b.responsavelUserId;

  bool _sameEvent(PlanInfo? p) {
    final savedDate = p?.dataPrevista?.toUtc().millisecondsSinceEpoch;
    final draftDate = _draftDate?.toUtc().millisecondsSinceEpoch;
    final sameFim = p?.dataFim?.toUtc().millisecondsSinceEpoch == _draftDataFim?.toUtc().millisecondsSinceEpoch;
    final savedLocal = (p?.local ?? '').trim();
    final draftLocal = (_draftLocal ?? '').trim();
    final savedBudget = p?.orcamentoTotal;
    final sameBudget = (savedBudget == null && _draftBudget == null) ||
        (savedBudget != null && _draftBudget != null && (savedBudget - _draftBudget!).abs() < 0.005);
    return savedDate == draftDate && sameFim && savedLocal == draftLocal && sameBudget;
  }

  /// O rascunho no mesmo formato da resposta da API, com o progresso
  /// recalculado aqui (o "realizado" de cada reserva vem do que já estava
  /// gravado; reserva nova começa em zero).
  PlanSnapshot _draftSnapshot() {
    final hasEvent = _draftDate != null || (_draftLocal ?? '').trim().isNotEmpty || _draftBudget != null;
    var soma = 0.0;
    var realizado = 0.0;
    final porCategoria = <String, List<double>>{};
    for (final i in _draftItems) {
      soma += i.valorPrevisto;
      realizado += i.valorRealizado;
      final c = porCategoria.putIfAbsent(i.categoria, () => [0, 0]);
      c[0] += i.valorPrevisto;
      c[1] += i.valorRealizado;
    }
    return PlanSnapshot(
      plano: hasEvent
          ? PlanInfo(
              dataPrevista: _draftDate,
              dataFim: _draftDataFim,
              local: _draftLocal,
              orcamentoTotal: _draftBudget,
              atualizadoEm: _saved.plano?.atualizadoEm ?? DateTime.now(),
            )
          : null,
      itens: _draftItems,
      progresso: PlanProgress(
        planejadoTotal: _draftBudget ?? soma,
        somaItens: soma,
        realizadoVinculado: realizado,
        realizadoTotal: _saved.progresso.realizadoTotal,
        porCategoria: [
          for (final e in porCategoria.entries)
            PlanCategoryProgress(categoria: e.key, previsto: e.value[0], realizado: e.value[1]),
        ],
      ),
    );
  }
}
