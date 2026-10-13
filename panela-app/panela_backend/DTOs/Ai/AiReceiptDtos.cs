namespace Panela.Api.DTOs.Ai;

/// <summary>Item lido do cupom (só para conferência; não vira despesa sozinho).</summary>
public record ItemCupomDto(string Descricao, decimal Valor);

/// <summary>
/// Sugestão de despesa extraída da foto de um cupom/nota fiscal. Nada é
/// gravado: o app mostra para a pessoa conferir e salva pela rota normal de
/// despesa.
/// </summary>
/// <param name="Data">Data da compra em "yyyy-MM-dd", ou null se não legível.</param>
/// <param name="Confianca">"alta", "media" ou "baixa".</param>
/// <param name="Fonte">Sempre "ia" (não há fallback determinístico para OCR).</param>
public record LeituraCupomDto(
    string Descricao,
    decimal Valor,
    string? Data,
    string Categoria,
    List<ItemCupomDto> Itens,
    string Confianca,
    string Fonte
);

public enum LeituraCupomStatus
{
    Ok,
    /// <summary>Sem ANTHROPIC_API_KEY configurada.</summary>
    Indisponivel,
    /// <summary>Falha HTTP/rede na chamada ou resposta fora do JSON esperado.</summary>
    FalhaIa,
    /// <summary>O modelo não achou um valor total legível (não é cupom, foto ruim, etc.).</summary>
    Ilegivel
}

public record LeituraCupomResultado(LeituraCupomStatus Status, LeituraCupomDto? Leitura = null);
