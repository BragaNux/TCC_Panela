using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Reports;
using Panela.Api.Services.Shared;
using System.Security.Claims;

namespace Panela.Api.Controllers.Reports;

[ApiController]
[Route("api/reports")]
[Authorize]
public class ReportsController : ControllerBase
{
    private readonly CalculationService _calculationService;
    private readonly PdfService _pdfService;
    private readonly GroupService _groups;
    
    public ReportsController(CalculationService calculationService, PdfService pdfService, GroupService groups)
    {
        _calculationService = calculationService;
        _pdfService = pdfService;
        _groups = groups;
    }

    // Relatórios de uma panela: só para membros ativos (antes qualquer
    // usuário logado com o id lia saldos e baixava o PDF de outra panela).
    private async Task<bool> PodeVerAsync(Guid groupId) => await _groups.EhMembroAtivoAsync(groupId, UserId);

    private ObjectResult NaoMembro() =>
        StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });

    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    [HttpGet("me/summary")]
    public async Task<ActionResult> ObterResumoConsolidado()
    {
        try
        {
            var resumo = await _calculationService.ObterSaldoConsolidadoUsuarioAsync(UserId);
            return Ok(resumo);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }

    [HttpGet("me/profile-summary")]
    public async Task<ActionResult> ObterResumoPerfil()
    {
        try
        {
            var resumo = await _calculationService.ObterResumoPerfilUsuarioAsync(UserId);
            return Ok(resumo);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }

    [HttpGet("group/{groupId}/summary")]
    public async Task<ActionResult> ObterResumoFinanceiro([FromRoute] Guid groupId)
    {
        if (!await PodeVerAsync(groupId)) return NaoMembro();
        try
        {
            var resumo = await _calculationService.ObterResumoFinanceiroAsync(groupId);
            return Ok(resumo);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }

    [HttpGet("group/{groupId}/balances")]
    public async Task<ActionResult> ObterSaldos([FromRoute] Guid groupId)
    {
        if (!await PodeVerAsync(groupId)) return NaoMembro();
        try
        {
            var saldos = await _calculationService.CalcularSaldosAsync(groupId);
            return Ok(saldos);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }

    [HttpGet("group/{groupId}/simplified-transactions")]
    public async Task<ActionResult> ObterTransacoesSimplificadas([FromRoute] Guid groupId)
    {
        if (!await PodeVerAsync(groupId)) return NaoMembro();
        try
        {
            var saldos = await _calculationService.CalcularSaldosAsync(groupId);
            var transacoes = _calculationService.SimplificarTransacoes(saldos);
            return Ok(transacoes);
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }

    [HttpGet("group/{groupId}/pdf")]
    public async Task<ActionResult> GerarPdf([FromRoute] Guid groupId)
    {
        if (!await PodeVerAsync(groupId)) return NaoMembro();
        try
        {
            var pdfBytes = await _pdfService.GerarRelatorioGrupoAsync(groupId);
            return File(pdfBytes, "application/pdf", "relatorio-panela.pdf");
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }
}