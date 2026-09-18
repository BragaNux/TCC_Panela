namespace Panela.Api.DTOs.Ai;

/// <summary>Item sugerido pela IA (ou pelo fallback) — nada é gravado até o usuário aceitar via bulk.</summary>
public record ItemSugeridoDto(
    string Descricao,
    string Categoria,
    decimal ValorPrevisto,
    string Justificativa
);

/// <param name="Fonte">"ia" quando veio do modelo; "fallback" quando gerado deterministicamente.</param>
public record SugestaoItensDto(
    List<ItemSugeridoDto> Itens,
    string Fonte
);
