using System.ComponentModel.DataAnnotations;

namespace Panela.Api.DTOs.Expenses;

// Limites (pente fino de segurança, 02/11): tamanhos iguais aos das colunas
// do banco e teto de valor. Antes o excesso virava erro 500.
public record CriarDespesaDto(
    Guid GroupId,
    [StringLength(300, ErrorMessage = "A descrição pode ter no máximo 300 caracteres.")] string Descricao,
    [Range(typeof(decimal), "0", "1000000", ErrorMessage = "O valor de uma despesa vai até R$ 1.000.000,00.")] decimal Valor,
    DateTime? Data,
    [StringLength(200, ErrorMessage = "O nome de quem pagou pode ter no máximo 200 caracteres.")] string PagadorNome,
    [MaxLength(100, ErrorMessage = "Uma despesa pode ser dividida entre no máximo 100 pessoas.")] List<SplitDto>? Splits,
    // Vínculo opcional com um item do planejamento prévio (RF03).
    // Último campo e opcional: clientes que não enviam continuam funcionando.
    Guid? ItemPlanejadoId = null,
    // Categoria do gasto (PlanService.CategoriasValidas); inválida ou nula
    // cai na categoria da reserva vinculada, se houver.
    [StringLength(40, ErrorMessage = "A categoria pode ter no máximo 40 caracteres.")] string? Categoria = null
);

public record SplitDto(
    Guid UserId,
    string Mode,
    decimal ShareValue
);
