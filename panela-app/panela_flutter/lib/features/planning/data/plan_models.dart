// Modelos do planejamento prévio de uma panela (RF03) — espelham
// `DTOs/Groups/PlanDtos.cs` e `DTOs/Ai/AiPlanDtos.cs` do backend, conferidos
// campo a campo contra `GET /api/groups/{id}/plan` e
// `POST /api/ai/group/{id}/plan/items` reais (ver `PROGRESS.md`).

/// Categorias fixas aceitas pelo backend (`PlanService.CategoriasValidas`) —
/// qualquer outra string é rejeitada com 400.
const planCategoryKeys = ['comida', 'bebida', 'mercado', 'transporte', 'hospedagem', 'ingresso', 'outros'];

/// Espelha `PlanoDto` (cabeçalho do planejamento: data, local, teto).
class PlanInfo {
  const PlanInfo({this.dataPrevista, this.dataFim, this.local, this.orcamentoTotal, required this.atualizadoEm});

  final DateTime? dataPrevista;

  /// Último dia do evento (viagem de vários dias); nulo = um dia só.
  final DateTime? dataFim;
  final String? local;

  /// Teto opcional. Quando nulo, o backend usa a soma dos envelopes como
  /// `planejadoTotal`.
  final double? orcamentoTotal;
  final DateTime atualizadoEm;

  factory PlanInfo.fromJson(Map<String, dynamic> json) => PlanInfo(
        dataPrevista: json['dataPrevista'] == null ? null : DateTime.parse(json['dataPrevista'] as String),
        dataFim: json['dataFim'] == null ? null : DateTime.parse(json['dataFim'] as String),
        local: json['local'] as String?,
        orcamentoTotal: (json['orcamentoTotal'] as num?)?.toDouble(),
        atualizadoEm: DateTime.parse(json['atualizadoEm'] as String),
      );
}

/// Espelha `ItemPlanejadoDto` — um "envelope" do planejamento.
class PlanItem {
  const PlanItem({
    required this.id,
    required this.descricao,
    required this.categoria,
    required this.valorPrevisto,
    this.responsavelUserId,
    this.responsavelNome,
    required this.valorRealizado,
    required this.despesasVinculadas,
    required this.ordem,
  });

  final String id;
  final String descricao;
  final String categoria;
  final double valorPrevisto;
  final String? responsavelUserId;
  final String? responsavelNome;

  /// Soma das despesas vinculadas a este envelope (`Expense.ItemPlanejadoId`).
  final double valorRealizado;
  final int despesasVinculadas;
  final int ordem;

  /// Realizado passou do previsto (tolerância de 1 centavo).
  bool get estourou => valorRealizado > valorPrevisto + 0.005;

  /// Fração realizado/previsto pra barra de progresso, sempre entre 0 e 1.
  /// Sem previsto (R$ 0) mas com gasto, a barra fica cheia.
  double get fraction {
    if (valorPrevisto <= 0) return valorRealizado > 0 ? 1 : 0;
    return (valorRealizado / valorPrevisto).clamp(0.0, 1.0);
  }

  factory PlanItem.fromJson(Map<String, dynamic> json) => PlanItem(
        id: json['id'] as String,
        descricao: json['descricao'] as String,
        categoria: json['categoria'] as String,
        valorPrevisto: (json['valorPrevisto'] as num).toDouble(),
        responsavelUserId: json['responsavelUserId'] as String?,
        responsavelNome: json['responsavelNome'] as String?,
        valorRealizado: (json['valorRealizado'] as num?)?.toDouble() ?? 0,
        despesasVinculadas: json['despesasVinculadas'] as int? ?? 0,
        ordem: json['ordem'] as int? ?? 0,
      );
}

/// Espelha `CategoriaProgressoDto`.
class PlanCategoryProgress {
  const PlanCategoryProgress({required this.categoria, required this.previsto, required this.realizado});

  final String categoria;
  final double previsto;
  final double realizado;

  bool get estourou => realizado > previsto + 0.005;

  double get fraction {
    if (previsto <= 0) return realizado > 0 ? 1 : 0;
    return (realizado / previsto).clamp(0.0, 1.0);
  }

  factory PlanCategoryProgress.fromJson(Map<String, dynamic> json) => PlanCategoryProgress(
        categoria: json['categoria'] as String,
        previsto: (json['previsto'] as num).toDouble(),
        realizado: (json['realizado'] as num).toDouble(),
      );
}

/// Espelha `ProgressoPlanoDto`.
class PlanProgress {
  const PlanProgress({
    required this.planejadoTotal,
    required this.somaItens,
    required this.realizadoVinculado,
    required this.realizadoTotal,
    required this.porCategoria,
  });

  /// `orcamentoTotal` do plano se definido, senão a soma dos envelopes.
  final double planejadoTotal;
  final double somaItens;

  /// Só o que está vinculado a algum envelope.
  final double realizadoVinculado;

  /// Soma de **todas** as despesas da panela (vinculadas ou não).
  final double realizadoTotal;
  final List<PlanCategoryProgress> porCategoria;

  factory PlanProgress.fromJson(Map<String, dynamic> json) => PlanProgress(
        planejadoTotal: (json['planejadoTotal'] as num).toDouble(),
        somaItens: (json['somaItens'] as num).toDouble(),
        realizadoVinculado: (json['realizadoVinculado'] as num).toDouble(),
        realizadoTotal: (json['realizadoTotal'] as num).toDouble(),
        porCategoria: (json['porCategoria'] as List<dynamic>? ?? [])
            .map((e) => PlanCategoryProgress.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  static const empty = PlanProgress(
    planejadoTotal: 0,
    somaItens: 0,
    realizadoVinculado: 0,
    realizadoTotal: 0,
    porCategoria: [],
  );
}

/// Espelha `PlanoCompletoDto` — a resposta inteira de `GET .../plan` (e de
/// `PUT .../plan`, que devolve o mesmo shape). Os derivados aqui são puros
/// (sem widget) pra `GroupDetailViewModel` e `PlanViewModel` mostrarem a
/// mesma leitura sem duplicar regra.
class PlanSnapshot {
  const PlanSnapshot({this.plano, required this.itens, required this.progresso});

  final PlanInfo? plano;
  final List<PlanItem> itens;
  final PlanProgress progresso;

  static const empty = PlanSnapshot(plano: null, itens: [], progresso: PlanProgress.empty);

  /// Existe algo planejado (cabeçalho ou ao menos um envelope) — decide entre
  /// o card "Orçamento" e o CTA "Planejar esta panela" no Resumo da 1b.
  bool get hasContent => plano != null || itens.isNotEmpty;

  double get planejadoTotal => progresso.planejadoTotal;
  double get realizadoTotal => progresso.realizadoTotal;

  /// Realizado passou do planejado. Sem nada planejado (`planejadoTotal`
  /// zero) não faz sentido falar em estouro — fica `false`.
  bool get estourou => planejadoTotal > 0 && realizadoTotal > planejadoTotal + 0.005;

  /// Fração realizado/planejado pra barra do card "Orçamento" (0..1).
  double get fraction {
    if (planejadoTotal <= 0) return realizadoTotal > 0 ? 1 : 0;
    return (realizadoTotal / planejadoTotal).clamp(0.0, 1.0);
  }

  /// Categoria com o maior estouro (realizado − previsto), ou `null` se
  /// nenhuma passou do previsto.
  String? get categoriaMaisEstourada {
    String? worst;
    var worstOver = 0.0;
    for (final c in progresso.porCategoria) {
      final over = c.realizado - c.previsto;
      if (over > 0.005 && over > worstOver) {
        worstOver = over;
        worst = c.categoria;
      }
    }
    return worst;
  }

  PlanItem? itemById(String? id) {
    if (id == null) return null;
    for (final i in itens) {
      if (i.id == id) return i;
    }
    return null;
  }

  factory PlanSnapshot.fromJson(Map<String, dynamic> json) => PlanSnapshot(
        plano: json['plano'] == null ? null : PlanInfo.fromJson(json['plano'] as Map<String, dynamic>),
        itens: (json['itens'] as List<dynamic>? ?? []).map((e) => PlanItem.fromJson(e as Map<String, dynamic>)).toList(),
        progresso: json['progresso'] == null
            ? PlanProgress.empty
            : PlanProgress.fromJson(json['progresso'] as Map<String, dynamic>),
      );
}

/// Espelha `ItemPlanejadoInputDto` — corpo de `POST/PUT .../items` e de cada
/// entrada de `POST .../items/bulk`. `responsavelUserId: null` remove o
/// responsável (o `PUT` é substituição completa).
class PlanItemInput {
  const PlanItemInput({
    required this.descricao,
    required this.categoria,
    required this.valorPrevisto,
    this.responsavelUserId,
  });

  final String descricao;
  final String categoria;
  final double valorPrevisto;
  final String? responsavelUserId;

  Map<String, dynamic> toJson() => {
        'descricao': descricao,
        'categoria': categoria,
        'valorPrevisto': valorPrevisto,
        'responsavelUserId': responsavelUserId,
      };
}

/// Espelha `ItemSugeridoDto` — uma sugestão da IA (ainda não gravada).
class PlanSuggestion {
  const PlanSuggestion({
    required this.descricao,
    required this.categoria,
    required this.valorPrevisto,
    required this.justificativa,
  });

  final String descricao;
  final String categoria;
  final double valorPrevisto;
  final String justificativa;

  factory PlanSuggestion.fromJson(Map<String, dynamic> json) => PlanSuggestion(
        descricao: json['descricao'] as String,
        categoria: json['categoria'] as String? ?? 'outros',
        valorPrevisto: (json['valorPrevisto'] as num?)?.toDouble() ?? 0,
        justificativa: json['justificativa'] as String? ?? '',
      );
}

/// Espelha `SugestaoItensDto`. `fonte` é `"ia"` ou `"fallback"` (sem chave
/// de IA configurada no backend, ou resposta inválida do modelo, vem a lista
/// genérica por número de pessoas).
class PlanSuggestionResult {
  const PlanSuggestionResult({required this.itens, required this.fonte});

  final List<PlanSuggestion> itens;
  final String fonte;

  bool get isFallback => fonte == 'fallback';

  factory PlanSuggestionResult.fromJson(Map<String, dynamic> json) => PlanSuggestionResult(
        itens: (json['itens'] as List<dynamic>? ?? [])
            .map((e) => PlanSuggestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        fonte: json['fonte'] as String? ?? 'fallback',
      );
}
