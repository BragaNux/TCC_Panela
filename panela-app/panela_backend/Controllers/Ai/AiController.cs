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
        // O resumo descreve quem deve a quem: só membros (teste PB-01).
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });
        var s = await _ai.SummarizeGroupAsync(groupId, model);
        return Ok(new { summary = s });
    }

    public record PlanEventDto(string DescricaoEvento, int? NumeroPessoas, string? ContextoAdicional);

    [HttpPost("group/{groupId}/plan")]
    public async Task<ActionResult> PlanEvent([FromRoute] Guid groupId, [FromBody] PlanEventDto dto)
    {
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });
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

        try
        {
            var sugestao = await _ai.SuggestPlanItemsAsync(groupId, dto.DescricaoEvento, dto.NumeroPessoas, dto.ContextoAdicional);
            return Ok(sugestao);
        }
        catch (AiRecusadoException ex)
        {
            // O app mostra a mensagem no lugar das sugestões.
            return UnprocessableEntity(new { message = ex.Message });
        }
    }

    /// <summary>
    /// Categoria e reserva de uma despesa pela descrição (a Nova despesa
    /// chama quando as palavras-chave não reconhecem). Não grava nada.
    /// </summary>
    [HttpPost("group/{groupId}/categorize")]
    public async Task<ActionResult<CategoriaDespesaDto>> CategorizeExpense([FromRoute] Guid groupId, [FromBody] CategorizarDespesaDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Descricao))
            return BadRequest(new { message = "Descrição é obrigatória" });
        var g = await _plan.ObterGrupoAsync(groupId);
        if (g == null) return NotFound(new { message = "Grupo não encontrado" });
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro ativo desta panela" });

        var r = await _ai.CategorizeExpenseAsync(groupId, dto.Descricao);
        if (r == null)
            return StatusCode(StatusCodes.Status503ServiceUnavailable, new { message = "IA indisponível no momento." });
        return Ok(r);
    }

    // A API da Anthropic recusa imagens acima de ~5 MB; validar aqui evita um
    // 502 confuso. O app deve comprimir a foto antes (image_picker maxWidth/quality).
    private const long ReceiptMaxBytes = 5_000_000;

    /// <summary>
    /// Lê a foto de um cupom/nota fiscal com IA e devolve uma sugestão de
    /// despesa (descrição, valor total, data, categoria, itens). Não grava
    /// nada: o app mostra para conferência e salva pela rota normal de
    /// despesa. A imagem só fica em memória durante a requisição (LGPD).
    /// </summary>
    [HttpPost("group/{groupId}/receipt")]
    [RequestSizeLimit(6_000_000)]
    [Consumes("multipart/form-data")]
    public async Task<ActionResult<LeituraCupomDto>> ReadReceipt([FromRoute] Guid groupId, IFormFile? file)
    {
        var g = await _plan.ObterGrupoAsync(groupId);
        if (g == null) return NotFound(new { message = "Grupo não encontrado" });
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro ativo desta panela" });
        if (g.Finalizado)
            return BadRequest(new { message = "Esta panela já foi finalizada e não aceita novas despesas." });

        if (file == null || file.Length == 0)
            return BadRequest(new { message = "Envie a foto do cupom no campo \"file\"." });
        if (file.Length > ReceiptMaxBytes)
            return BadRequest(new { message = "A foto é grande demais (máximo 5 MB). Tente uma foto com resolução menor." });

        byte[] bytes;
        using (var ms = new MemoryStream((int)file.Length))
        {
            await file.CopyToAsync(ms);
            bytes = ms.ToArray();
        }

        // Tipo detectado pelos bytes, não pelo Content-Type do cliente (que
        // costuma vir como application/octet-stream).
        var mediaType = DetectarTipoImagem(bytes);
        if (mediaType == null)
            return BadRequest(new { message = "Formato não suportado. Envie uma foto JPEG, PNG ou WebP." });

        var r = await _ai.ReadReceiptAsync(groupId, bytes, mediaType);
        return r.Status switch
        {
            LeituraCupomStatus.Ok => Ok(r.Leitura),
            LeituraCupomStatus.Indisponivel => StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Leitura de cupom indisponível no momento." }),
            LeituraCupomStatus.Ilegivel => UnprocessableEntity(
                new { message = "Não consegui ler um valor nesse cupom. Tente outra foto, com boa luz e o total visível." }),
            _ => StatusCode(StatusCodes.Status502BadGateway,
                new { message = "Não foi possível ler o cupom agora. Tente de novo em instantes." })
        };
    }

    private static string? DetectarTipoImagem(byte[] b)
    {
        if (b.Length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return "image/jpeg";
        if (b.Length >= 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47
            && b[4] == 0x0D && b[5] == 0x0A && b[6] == 0x1A && b[7] == 0x0A) return "image/png";
        if (b.Length >= 12 && b[0] == (byte)'R' && b[1] == (byte)'I' && b[2] == (byte)'F' && b[3] == (byte)'F'
            && b[8] == (byte)'W' && b[9] == (byte)'E' && b[10] == (byte)'B' && b[11] == (byte)'P') return "image/webp";
        return null;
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
