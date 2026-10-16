using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Expenses;
using Panela.Api.Services.Expenses;

namespace Panela.Api.Controllers.Expenses;
[ApiController]
[Route("api/expenses")]
[Authorize]
public class ExpensesController : ControllerBase
{
    private readonly ExpenseService _expenses;
    public ExpensesController(ExpenseService expenses){ _expenses = expenses; }
    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);
    [HttpPost]
    public async Task<ActionResult> Criar([FromBody] CriarDespesaDto dto)
    {
        if (dto.Valor <= 0) return BadRequest("Valor deve ser positivo");
        if (string.IsNullOrWhiteSpace(dto.PagadorNome)) return BadRequest("Nome do pagador obrigatório");
        // Panela encerrada não aceita gasto novo, mas aceita o registro de
        // acerto ("Acerto Pix → Bruna", feito pelo "Já paguei" do Início):
        // encerrar não pode impedir de quitar o que ficou devendo.
        var g = await _expenses.ObterGrupoAsync(dto.GroupId);
        if (g == null) return NotFound("Grupo não encontrado");
        var ehAcerto = dto.Descricao?.TrimStart().StartsWith("Acerto Pix") == true;
        if (g.Finalizado && !ehAcerto) return BadRequest("Não é possível adicionar despesas em grupo finalizado");
        try
        {
            var e = await _expenses.CriarAsync(dto.GroupId, UserId, dto.Descricao, dto.Valor, dto.Data ?? DateTime.UtcNow, dto.PagadorNome, dto.Splits, dto.ItemPlanejadoId, dto.Categoria);
            return Ok(new { e.Id, e.Descricao, e.Amount, e.Date, e.GroupId, e.PayerId, e.PagadorNome, e.ItemPlanejadoId, e.Categoria });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
    [HttpGet("group/{groupId}")]
    public async Task<ActionResult> Listar([FromRoute] Guid groupId)
    {
        var lista = await _expenses.ListarPorGrupoAsync(groupId);
        // MinhaParte: a cota de quem pede (0 se não entrou na divisão); o app
        // usava amount / participantes, que errava em divisão desigual.
        var me = UserId;
        return Ok(lista.Select(e => new
        {
            e.Id, e.Descricao, e.Amount, e.Date, e.PayerId, e.PagadorNome,
            ParticipantesCount = e.Splits.Count(s => s.ShareValue > 0),
            MinhaParte = e.Splits.Where(s => s.Member != null && s.Member.UserId == me).Sum(s => s.ShareValue),
            e.ItemPlanejadoId, e.Categoria
        }));
    }

    [HttpDelete("{id}")]
    public async Task<ActionResult> Remover([FromRoute] Guid id)
    {
        var ok = await _expenses.RemoverAsync(id);
        if (!ok) return BadRequest("Não foi possível remover a despesa");
        return NoContent();
    }
}
