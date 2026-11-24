using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Expenses;
using Panela.Api.Services.Expenses;
using Panela.Api.Services.Groups;

namespace Panela.Api.Controllers.Expenses;
[ApiController]
[Route("api/expenses")]
[Authorize]
public class ExpensesController : ControllerBase
{
    private readonly ExpenseService _expenses;
    private readonly GroupService _groups;
    public ExpensesController(ExpenseService expenses, GroupService groups){ _expenses = expenses; _groups = groups; }

    // Só membros ativos lançam, listam e apagam despesas da panela (testes
    // PB-01 e PB-02); antes bastava estar logado.
    private ObjectResult NaoMembro() => StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });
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
        if (!await _groups.EhMembroAtivoAsync(dto.GroupId, UserId)) return NaoMembro();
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
        if (!await _groups.EhMembroAtivoAsync(groupId, UserId)) return NaoMembro();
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

    // Detalhe de uma despesa com a divisão completa, pra tela de edição.
    // Splits no mesmo formato que o POST/PUT recebem (SplitDto): reenviar a
    // lista sem mudar nada reproduz a mesma divisão. ShareValue é sempre a
    // cota em reais (o banco não guarda o percentual digitado, só o modo).
    [HttpGet("{id}")]
    public async Task<ActionResult> Obter([FromRoute] Guid id)
    {
        var e = await _expenses.ObterAsync(id);
        if (e == null) return NotFound(new { message = "Despesa não encontrada" });
        if (!await _groups.EhMembroAtivoAsync(e.GroupId, UserId)) return NaoMembro();
        return Ok(new
        {
            e.Id, e.GroupId, e.Descricao, e.Amount, e.Date, e.PayerId, e.PagadorNome,
            e.ItemPlanejadoId, e.Categoria,
            EhAcerto = ExpenseService.EhAcerto(e.Descricao),
            Splits = e.Splits
                .OrderBy(s => s.Member?.JoinedAt)
                .Select(s => new SplitDto(s.Member!.UserId, s.Mode.ToString(), s.ShareValue))
                .ToList()
        });
    }

    // Edição: qualquer membro ativo da panela pode editar qualquer despesa
    // dela, não só quem pagou (mesma regra do DELETE). Quem pagou e a panela
    // não mudam; acerto ("Acerto Pix") não se edita, se apaga e refaz.
    [HttpPut("{id}")]
    public async Task<ActionResult> Atualizar([FromRoute] Guid id, [FromBody] AtualizarDespesaDto dto)
    {
        var grupoId = await _expenses.GrupoDaDespesaAsync(id);
        if (grupoId == null) return NotFound(new { message = "Despesa não encontrada" });
        if (!await _groups.EhMembroAtivoAsync(grupoId.Value, UserId)) return NaoMembro();
        if (dto.Valor <= 0) return BadRequest(new { message = "Valor deve ser positivo" });
        try
        {
            var e = await _expenses.AtualizarAsync(id, UserId, dto.Descricao, dto.Valor, dto.Data, dto.Splits, dto.ItemPlanejadoId, dto.Categoria);
            if (e == null) return NotFound(new { message = "Despesa não encontrada" });
            return Ok(new { e.Id, e.Descricao, e.Amount, e.Date, e.GroupId, e.PayerId, e.PagadorNome, e.ItemPlanejadoId, e.Categoria });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("{id}")]
    public async Task<ActionResult> Remover([FromRoute] Guid id)
    {
        var grupoId = await _expenses.GrupoDaDespesaAsync(id);
        if (grupoId == null) return NotFound();
        if (!await _groups.EhMembroAtivoAsync(grupoId.Value, UserId)) return NaoMembro();
        var ok = await _expenses.RemoverAsync(id);
        if (!ok) return BadRequest("Não foi possível remover a despesa");
        return NoContent();
    }
}
