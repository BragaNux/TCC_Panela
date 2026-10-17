using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.Services.Expenses;
using Panela.Api.Services.Groups;

namespace Panela.Api.Controllers.Expenses;
[ApiController]
[Route("api/rateio")]
[Authorize]
public class RateioController : ControllerBase
{
    private readonly RateioService _rateio;
    private readonly GroupService _groups;
    public RateioController(RateioService rateio, GroupService groups){ _rateio = rateio; _groups = groups; }
    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);
    [HttpGet("group/{grupoId}")]
    public async Task<ActionResult> Calcular([FromRoute] Guid grupoId)
    {
        if (!await _groups.EhMembroAtivoAsync(grupoId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });
        var saldos = await _rateio.CalcularSaldoPorUsuarioAsync(grupoId);
        return Ok(saldos.Select(kv => new { UsuarioId = kv.Key, Saldo = kv.Value }));
    }
}