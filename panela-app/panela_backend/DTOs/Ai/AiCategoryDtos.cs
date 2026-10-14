namespace Panela.Api.DTOs.Ai;

/// <summary>Descrição digitada na Nova despesa, pra IA classificar.</summary>
public record CategorizarDespesaDto(string Descricao);

/// <param name="Categoria">Uma de PlanService.CategoriasValidas, ou null se a IA não respondeu algo válido.</param>
/// <param name="ItemPlanejadoId">Reserva da panela de onde o gasto claramente sai, se houver.</param>
public record CategoriaDespesaDto(string? Categoria, Guid? ItemPlanejadoId);
