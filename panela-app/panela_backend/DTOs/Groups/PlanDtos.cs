namespace Panela.Api.DTOs.Groups;

// ----- Entrada -----

/// <summary>Upsert do cabeçalho do planejamento (todos os campos opcionais).</summary>
public record AtualizarPlanoDto(
    DateTime? DataPrevista,
    string? Local,
    decimal? OrcamentoTotal,
    DateTime? DataFim = null
);

/// <summary>Criação/edição de um item planejado ("envelope").</summary>
public record ItemPlanejadoInputDto(
    string Descricao,
    string Categoria,
    decimal ValorPrevisto,
    Guid? ResponsavelUserId
);

/// <summary>Criação em lote (ex.: aceitar as sugestões da IA de uma vez).</summary>
public record BulkItensPlanejadosDto(
    List<ItemPlanejadoInputDto> Itens
);

// ----- Saída -----

public record PlanoDto(
    DateTime? DataPrevista,
    string? Local,
    decimal? OrcamentoTotal,
    DateTime AtualizadoEm,
    DateTime? DataFim = null
);

public record ItemPlanejadoDto(
    Guid Id,
    string Descricao,
    string Categoria,
    decimal ValorPrevisto,
    Guid? ResponsavelUserId,
    string? ResponsavelNome,
    decimal ValorRealizado,
    int DespesasVinculadas,
    int Ordem
);

public record CategoriaProgressoDto(
    string Categoria,
    decimal Previsto,
    decimal Realizado
);

public record ProgressoPlanoDto(
    decimal PlanejadoTotal,
    decimal SomaItens,
    decimal RealizadoVinculado,
    decimal RealizadoTotal,
    List<CategoriaProgressoDto> PorCategoria
);

public record PlanoCompletoDto(
    PlanoDto? Plano,
    List<ItemPlanejadoDto> Itens,
    ProgressoPlanoDto Progresso
);
