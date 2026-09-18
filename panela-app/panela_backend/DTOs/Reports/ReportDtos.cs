namespace Panela.Api.DTOs.Reports;

public record PendenciaDto(
    Guid UserId,
    string Nome,
    string? ChavePix,
    decimal Valor,
    string Direcao,
    string GrupoNome,
    Guid GroupId
);

public record SaldoConsolidadoDto(
    decimal SaldoLiquido,
    decimal TotalDevo,
    decimal TotalReceber,
    List<PendenciaDto> Pendencias
);

public record ProfileSummaryDto(
    int PanelasCount,
    int AmigosCount,
    decimal TotalMovimentado
);
