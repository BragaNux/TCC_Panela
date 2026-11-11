using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Ai;
using Panela.Api.Services.Ai;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Shared;

namespace Panela.Api.Controllers.Ai;

[ApiController]
[Route("api/ai")]
[Authorize]
// Cada chamada custa: limite por pessoa (pente fino de segurança, 02/11).
[EnableRateLimiting("ai")]
public class AiController : ControllerBase
{
    private readonly AiService _ai;
    private readonly PlanService _plan;
    private readonly AppDbContext _db;
    public AiController(AiService ai, PlanService plan, AppDbContext db){ _ai = ai; _plan = plan; _db = db; }
    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    // ---- Consentimento para a IA (LGPD, art. 33, VIII) ----------------------
    // Os recursos de IA mandam dados da panela para a Anthropic, nos EUA. O
    // aceite geral dos Termos não basta para essa transferência: a lei pede
    // consentimento específico e em destaque. O app pergunta no primeiro uso,
    // grava aqui e a pessoa pode revogar no Perfil (revisão do TCC, 05/11).

    public record ConsentimentoIaDto(DateTime? AceitoEm);

    [HttpGet("consent")]
    public async Task<ActionResult<ConsentimentoIaDto>> GetConsent()
    {
        var em = await _db.Users.Where(u => u.Id == UserId).Select(u => u.ConsentimentoIaEm).FirstOrDefaultAsync();
        return Ok(new ConsentimentoIaDto(em));
    }

    [HttpPost("consent")]
    public async Task<ActionResult<ConsentimentoIaDto>> GiveConsent()
    {
        var user = await _db.Users.FirstOrDefaultAsync(u => u.Id == UserId);
        if (user == null) return Unauthorized();
        user.ConsentimentoIaEm ??= DateTime.UtcNow;
        await _db.SaveChangesAsync();
        return Ok(new ConsentimentoIaDto(user.ConsentimentoIaEm));
    }

    [HttpDelete("consent")]
    public async Task<ActionResult<ConsentimentoIaDto>> RevokeConsent()
    {
        var user = await _db.Users.FirstOrDefaultAsync(u => u.Id == UserId);
        if (user == null) return Unauthorized();
        user.ConsentimentoIaEm = null;
        await _db.SaveChangesAsync();
        return Ok(new ConsentimentoIaDto(null));
    }

    /// <summary>428 com <c>code = consentimento_ia</c> quando a pessoa não
    /// permitiu a IA (ou revogou); nada sai para a Anthropic.</summary>
    private async Task<ActionResult?> ExigeConsentimentoAsync()
    {
        var em = await _db.Users.Where(u => u.Id == UserId).Select(u => u.ConsentimentoIaEm).FirstOrDefaultAsync();
        if (em != null) return null;
        return StatusCode(StatusCodes.Status428PreconditionRequired, new
        {
            code = "consentimento_ia",
            message = "Para usar a IA, permita o envio dos dados da panela ao serviço de IA (Perfil > Uso de IA).",
        });
    }

    // Sem o antigo ?model=: o app escolhia o modelo e qualquer membro podia
    // pedir um bem mais caro que o padrão (pente fino, 02/11).
    [HttpGet("group/{groupId}/summary")]
    public async Task<ActionResult> Summarize([FromRoute] Guid groupId)
    {
        if (await ExigeConsentimentoAsync() is { } semConsentimento) return semConsentimento;
        // O resumo descreve quem deve a quem: só membros (teste PB-01).
        if (!await _plan.EhMembroAtivoAsync(groupId, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });
        var s = await _ai.SummarizeGroupAsync(groupId);
        return Ok(new { summary = s });
    }

    // Limites de tamanho: o limite de taxa conta pedidos, não tokens, e sem
    // isso um texto enorme sairia caro na chave da IA (revisão de 11/11).
    public record PlanEventDto(
        [System.ComponentModel.DataAnnotations.StringLength(500, ErrorMessage = "A descrição do evento pode ter no máximo 500 caracteres.")] string DescricaoEvento,
        [System.ComponentModel.DataAnnotations.Range(1, 1000, ErrorMessage = "O número de pessoas vai de 1 a 1000.")] int? NumeroPessoas,
        [System.ComponentModel.DataAnnotations.StringLength(2000, ErrorMessage = "O contexto pode ter no máximo 2000 caracteres.")] string? ContextoAdicional);

    [HttpPost("group/{groupId}/plan")]
    public async Task<ActionResult> PlanEvent([FromRoute] Guid groupId, [FromBody] PlanEventDto dto)
    {
        if (await ExigeConsentimentoAsync() is { } semConsentimento) return semConsentimento;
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
        if (await ExigeConsentimentoAsync() is { } semConsentimento) return semConsentimento;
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
        if (await ExigeConsentimentoAsync() is { } semConsentimento) return semConsentimento;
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
        if (await ExigeConsentimentoAsync() is { } semConsentimento) return semConsentimento;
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

    private static string? DetectarTipoImagem(byte[] b) => ImagemUpload.Tipo(b);

}
