using System.ComponentModel.DataAnnotations;

namespace Panela.Api.DTOs.Expenses;

// Limites (pente fino de segurança, 02/11): tamanhos iguais aos das colunas
// do banco e teto de valor. Antes o excesso virava erro 500.
public record CriarDespesaDto(
    Guid GroupId,
    [StringLength(300)] string Descricao,
    [Range(typeof(decimal), "0", "1000000")] decimal Valor,
    DateTime? Data,
    [StringLength(200)] string PagadorNome,
    [MaxLength(100)] List<SplitDto>? Splits,
    // Vínculo opcional com um item do planejamento prévio (RF03).
    // Último campo e opcional: clientes que não enviam continuam funcionando.
    Guid? ItemPlanejadoId = null,
    // Categoria do gasto (PlanService.CategoriasValidas); inválida ou nula
    // cai na categoria da reserva vinculada, se houver.
    [StringLength(40)] string? Categoria = null
);

public record SplitDto(
    Guid UserId,
    string Mode,
    decimal ShareValue
);
