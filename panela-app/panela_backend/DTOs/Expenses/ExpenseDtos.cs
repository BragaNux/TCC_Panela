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

// Edição (PUT /api/expenses/{id}): mesmos limites do criar. A panela e o
// pagador não mudam, por isso não vêm aqui. Substitui tudo: reserva ou
// categoria nulas desvinculam/limpam; Splits nulo ou vazio volta pra divisão
// igual entre os membros ativos (igual ao criar). Data nula mantém a atual.
public record AtualizarDespesaDto(
    [StringLength(300, ErrorMessage = "A descrição pode ter no máximo 300 caracteres.")] string Descricao,
    [Range(typeof(decimal), "0", "1000000", ErrorMessage = "O valor de uma despesa vai até R$ 1.000.000,00.")] decimal Valor,
    DateTime? Data,
    [MaxLength(100, ErrorMessage = "Uma despesa pode ser dividida entre no máximo 100 pessoas.")] List<SplitDto>? Splits,
    Guid? ItemPlanejadoId = null,
    [StringLength(40, ErrorMessage = "A categoria pode ter no máximo 40 caracteres.")] string? Categoria = null
);

// ShareValue é sempre a cota em REAIS, em qualquer modo: é o que os saldos
// somam direto. Mode ("Equal", "Percentage", "FixedAmount") só registra como
// a divisão foi feita no app; o percentual digitado não é guardado.
public record SplitDto(
    Guid UserId,
    string Mode,
    decimal ShareValue
);
