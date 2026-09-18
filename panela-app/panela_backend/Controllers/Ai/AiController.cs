using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Ai;
using Panela.Api.Services.Ai;
using Panela.Api.Services.Groups;

namespace Panela.Api.Controllers.Ai;

[ApiController]
[Route("api/ai")]
[Authorize]
public class AiController : ControllerBase
{
    private readonly AiService _ai;
    private readonly PlanService _plan;
    public AiController(AiService ai, PlanService plan){ _ai = ai; _plan = plan; }
    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    [HttpGet("group/{groupId}/summary")]
    public async Task<ActionResult> Summarize([FromRoute] Guid groupId, [FromQuery] string? model = null)
    {
        var s = await _ai.SummarizeGroupAsync(groupId, model);
        return Ok(new { summary = s });
    }

    public record PlanEventDto(string DescricaoEvento, int? NumeroPessoas, string? ContextoAdicional);

    [HttpPost("group/{groupId}/plan")]
    public async Task<ActionResult> PlanEvent([FromRoute] Guid groupId, [FromBody] PlanEventDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.DescricaoEvento))
            return BadRequest(new { message = "Descrição do evento é obrigatória" });

        var plan = await _ai.PlanEventAsync(groupId, dto.DescricaoEvento, dto.NumeroPessoas, dto.ContextoAdicional);
        return Ok(new { plan });
    }

    /// <summary>
    /// RF03 — sugestão estruturada de itens planejados para a panela. Só
    /// sugere; o cliente grava via POST /api/groups/{groupId}/plan/items/bulk.
    /// </summary>
    [HttpPost("group/{groupId}/plan/items")]
    public async Task<ActionResult<SugestaoItensDto>> SuggestPlanItems([FromRoute] Guid groupId, [FromBody] PlanEventDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.DescricaoEvento))
            return BadRequest(new { message = "Descrição do evento é obrigatória" });

        var g = await _plan.ObterGrupoAsync(groupId);
        if (g == null) return NotFound(new { message = "Grupo não encontrado" });
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro ativo desta panela" });

        var sugestao = await _ai.SuggestPlanItemsAsync(groupId, dto.DescricaoEvento, dto.NumeroPessoas, dto.ContextoAdicional);
        return Ok(sugestao);
    }

    [HttpPost("plan")]
    public async Task<ActionResult> PlanEventGeneral([FromBody] PlanEventDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.DescricaoEvento))
            return BadRequest(new { message = "Descrição do evento é obrigatória" });

        var plan = await _ai.PlanEventAsync(Guid.Empty, dto.DescricaoEvento, dto.NumeroPessoas, dto.ContextoAdicional);
        return Ok(new { plan });
    }
}
