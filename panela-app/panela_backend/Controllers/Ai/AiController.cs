using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.Services.Ai;

namespace Panela.Api.Controllers.Ai;

[ApiController]
[Route("api/ai")]
[Authorize]
public class AiController : ControllerBase
{
    private readonly AiService _ai;
    public AiController(AiService ai){ _ai = ai; }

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

    [HttpPost("plan")]
    public async Task<ActionResult> PlanEventGeneral([FromBody] PlanEventDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.DescricaoEvento))
            return BadRequest(new { message = "Descrição do evento é obrigatória" });

        var plan = await _ai.PlanEventAsync(Guid.Empty, dto.DescricaoEvento, dto.NumeroPessoas, dto.ContextoAdicional);
        return Ok(new { plan });
    }
}
