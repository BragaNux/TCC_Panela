using System.ComponentModel.DataAnnotations;

namespace Panela.Api.DTOs.Groups;

// ----- Entrada -----

/// <summary>Upsert do cabeçalho do planejamento (todos os campos opcionais).</summary>
// Limites (pente fino de segurança, 02/11): tamanhos iguais aos das colunas
// do banco e teto de valor. Antes o excesso virava erro 500.
public record AtualizarPlanoDto(
    DateTime? DataPrevista,
    [StringLength(200, ErrorMessage = "O local pode ter no máximo 200 caracteres.")] string? Local,
    [Range(typeof(decimal), "0", "10000000", ErrorMessage = "O orçamento vai de R$ 0 a R$ 10.000.000,00.")] decimal? OrcamentoTotal,
    DateTime? DataFim = null
);

/// <summary>Criação/edição de um item planejado ("envelope").</summary>
public record ItemPlanejadoInputDto(
    [StringLength(200, ErrorMessage = "A descrição da reserva pode ter no máximo 200 caracteres.")] string Descricao,
    [StringLength(40, ErrorMessage = "A categoria pode ter no máximo 40 caracteres.")] string Categoria,
    [Range(typeof(decimal), "0", "10000000", ErrorMessage = "Uma reserva vai de R$ 0 a R$ 10.000.000,00.")] decimal ValorPrevisto,
    Guid? ResponsavelUserId
);

/// <summary>Criação em lote (ex.: aceitar as sugestões da IA de uma vez).</summary>
// A IA sugere de 3 a 12 itens; 50 cobre qualquer uso real (antes aceitava 5000).
public record BulkItensPlanejadosDto(
    [MaxLength(50, ErrorMessage = "Dá pra criar no máximo 50 reservas de uma vez.")] List<ItemPlanejadoInputDto> Itens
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
