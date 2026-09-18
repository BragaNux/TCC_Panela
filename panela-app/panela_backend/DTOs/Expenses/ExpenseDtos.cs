namespace Panela.Api.DTOs.Expenses;

public record CriarDespesaDto(
    Guid GroupId,
    string Descricao,
    decimal Valor,
    DateTime? Data,
    string PagadorNome,
    List<SplitDto>? Splits,
    // Vínculo opcional com um item do planejamento prévio (RF03).
    // Último campo e opcional: clientes que não enviam continuam funcionando.
    Guid? ItemPlanejadoId = null
);

public record SplitDto(
    Guid UserId,
    string Mode,
    decimal ShareValue
);
