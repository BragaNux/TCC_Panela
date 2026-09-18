using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Groups;
using Panela.Api.Services.Groups;

namespace Panela.Api.Controllers.Groups;

/// <summary>
/// Planejamento prévio da panela (RF03): cabeçalho + itens planejados.
/// Todas as rotas exigem membro ativo da panela; escrita é bloqueada em
/// panela finalizada.
/// </summary>
[ApiController]
[Route("api/groups/{groupId}/plan")]
[Authorize]
public class PlanController : ControllerBase
{
    private readonly PlanService _plan;
    public PlanController(PlanService plan) { _plan = plan; }
    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    /// <returns>null se pode prosseguir; caso contrário a resposta de erro.</returns>
    private async Task<ActionResult?> ChecarAcessoAsync(Guid groupId, bool escrita)
    {
        var g = await _plan.ObterGrupoAsync(groupId);
        if (g == null) return NotFound(new { message = "Grupo não encontrado" });
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro ativo desta panela" });
        if (escrita && g.Finalizado)
            return BadRequest("Não é possível alterar o planejamento em grupo finalizado");
        return null;
    }

    [HttpGet]
    public async Task<ActionResult<PlanoCompletoDto>> Obter([FromRoute] Guid groupId)
    {
        var erro = await ChecarAcessoAsync(groupId, escrita: false);
        if (erro != null) return erro;
        return Ok(await _plan.ObterAsync(groupId));
    }

    [HttpPut]
    public async Task<ActionResult<PlanoCompletoDto>> Upsert([FromRoute] Guid groupId, [FromBody] AtualizarPlanoDto dto)
    {
        var erro = await ChecarAcessoAsync(groupId, escrita: true);
        if (erro != null) return erro;
        try
        {
            return Ok(await _plan.UpsertPlanoAsync(groupId, dto));
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost("items")]
    public async Task<ActionResult<ItemPlanejadoDto>> CriarItem([FromRoute] Guid groupId, [FromBody] ItemPlanejadoInputDto dto)
    {
        var erro = await ChecarAcessoAsync(groupId, escrita: true);
        if (erro != null) return erro;
        try
        {
            return Ok(await _plan.CriarItemAsync(groupId, dto));
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost("items/bulk")]
    public async Task<ActionResult> CriarItensEmLote([FromRoute] Guid groupId, [FromBody] BulkItensPlanejadosDto dto)
    {
        var erro = await ChecarAcessoAsync(groupId, escrita: true);
        if (erro != null) return erro;
        if (dto.Itens == null || dto.Itens.Count == 0)
            return BadRequest(new { message = "Informe ao menos um item" });
        try
        {
            var itens = await _plan.CriarItensEmLoteAsync(groupId, dto.Itens);
            return Ok(new { itens });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPut("items/{itemId}")]
    public async Task<ActionResult<ItemPlanejadoDto>> AtualizarItem([FromRoute] Guid groupId, [FromRoute] Guid itemId, [FromBody] ItemPlanejadoInputDto dto)
    {
        var erro = await ChecarAcessoAsync(groupId, escrita: true);
        if (erro != null) return erro;
        try
        {
            var item = await _plan.AtualizarItemAsync(groupId, itemId, dto);
            if (item == null) return NotFound(new { message = "Item não encontrado" });
            return Ok(item);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpDelete("items/{itemId}")]
    public async Task<ActionResult> RemoverItem([FromRoute] Guid groupId, [FromRoute] Guid itemId)
    {
        var erro = await ChecarAcessoAsync(groupId, escrita: true);
        if (erro != null) return erro;
        var ok = await _plan.RemoverItemAsync(groupId, itemId);
        if (!ok) return NotFound(new { message = "Item não encontrado" });
        return NoContent();
    }
}
