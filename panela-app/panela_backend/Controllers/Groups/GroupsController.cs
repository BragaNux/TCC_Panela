using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Groups;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Reports;

namespace Panela.Api.Controllers.Groups;
[ApiController]
[Route("api/groups")]
[Authorize]
public class GroupsController : ControllerBase
{
    private readonly GroupService _groups;
    public GroupsController(GroupService groups){ _groups = groups; }
    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    [HttpPost]
    public async Task<ActionResult<GrupoDto>> Criar([FromBody] CriarGrupoDto dto)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(dto.Nome)) return BadRequest("Nome obrigatório");
            var descricao = string.IsNullOrWhiteSpace(dto.Descricao) ? string.Empty : dto.Descricao;
            var g = await _groups.CriarAsync(UserId, dto.Nome, descricao);
            if (dto.MembrosUserIds != null)
            {
                foreach (var uid in dto.MembrosUserIds)
                {
                    if (uid != UserId)
                        await _groups.ConvidarMembroAsync(g.Id, uid, UserId);
                }
            }
            return Ok(new GrupoDto(g.Id, g.Nome, g.Descricao ?? string.Empty, g.CreatorId, g.Finalizado, g.FinalizadoEm, g.CriadoEm));
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }

    [HttpGet]
    public async Task<ActionResult> Listar()
    {
        var lista = await _groups.ListarAsync(UserId);
        return Ok(lista.Select(g => new GrupoDto(g.Id, g.Nome, g.Descricao ?? string.Empty, g.CreatorId, g.Finalizado, g.FinalizadoEm, g.CriadoEm)));
    }

    // Permissões (testes PB-01 a PB-04 de avaliacao/testes-funcionais): antes
    // qualquer usuário logado com o id da panela lia, alterava, entrava e
    // excluía. Agora: ler = membro ou convidado; alterar e convidar = membro
    // ativo; excluir = quem criou; entrar = só com convite.
    private ObjectResult NaoMembro() => StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });

    [HttpGet("{id}")]
    public async Task<ActionResult> Obter([FromRoute] Guid id)
    {
        if (!await _groups.EhMembroOuConvidadoAsync(id, UserId)) return NaoMembro();
        var g = await _groups.ObterAsync(id);
        if (g == null) return NotFound();
        return Ok(new GrupoDto(g.Id, g.Nome, g.Descricao ?? string.Empty, g.CreatorId, g.Finalizado, g.FinalizadoEm, g.CriadoEm));
    }

    [HttpPut("{id}")]
    public async Task<ActionResult<GrupoDto>> Atualizar([FromRoute] Guid id, [FromBody] AtualizarGrupoDto dto)
    {
        if (!await _groups.EhMembroAtivoAsync(id, UserId)) return NaoMembro();
        if (string.IsNullOrWhiteSpace(dto.Nome)) return BadRequest("Nome obrigatório");
        var descricao = string.IsNullOrWhiteSpace(dto.Descricao) ? string.Empty : dto.Descricao;
        var g = await _groups.AtualizarAsync(id, dto.Nome, descricao);
        if (g == null) return NotFound();
        return Ok(new GrupoDto(g.Id, g.Nome, g.Descricao ?? string.Empty, g.CreatorId, g.Finalizado, g.FinalizadoEm, g.CriadoEm));
    }

    [HttpDelete("{id}")]
    public async Task<ActionResult> Remover([FromRoute] Guid id)
    {
        var atual = await _groups.ObterAsync(id);
        if (atual == null) return NotFound();
        if (atual.CreatorId != UserId)
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Só quem criou a panela pode excluí-la." });
        var ok = await _groups.RemoverAsync(id);
        if (!ok) return NotFound();
        return NoContent();
    }

    [HttpPost("{id}/join")]
    public async Task<ActionResult> Entrar([FromRoute] Guid id)
    {
        // Só com convite: "entrar" vira aceitar o convite pendente. Antes
        // qualquer um virava membro ativo de qualquer panela.
        if (!await _groups.AceitarConviteAsync(id, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você precisa de um convite para entrar nesta panela." });
        return NoContent();
    }

    [HttpPost("{id}/members")]
    public async Task<ActionResult> AdicionarMembro([FromRoute] Guid id, [FromBody] AdicionarMembroDto dto)
    {
        var g = await _groups.ObterAsync(id);
        if (g == null) return NotFound();
        if (!await _groups.EhMembroAtivoAsync(id, UserId)) return NaoMembro();
        if (g.Finalizado) return BadRequest(new { message = "Não é possível adicionar membros em grupo finalizado" });
        try
        {
            await _groups.ConvidarMembroAsync(id, dto.UserId, UserId);
            return Ok(new { message = "Convite enviado com sucesso" });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpGet("{id}/members")]
    public async Task<ActionResult> Membros([FromRoute] Guid id)
    {
        // Inclui convidados pendentes (status 0) além dos ativos (status 1),
        // ativos primeiro — o cliente decide como exibir via `status`.
        if (!await _groups.EhMembroOuConvidadoAsync(id, UserId)) return NaoMembro();
        var membros = await _groups.ListarMembrosAsync(id);
        if (membros == null) return NotFound();
        return Ok(membros.Select(m => new { m.UserId, Nome = m.User!.Nome, Email = m.User!.Email, ChavePix = m.User!.ChavePix, m.Status, m.JoinedAt }));
    }

    [HttpPost("{id}/invite/accept")]
    public async Task<ActionResult> AceitarConvite([FromRoute] Guid id)
    {
        var ok = await _groups.AceitarConviteAsync(id, UserId);
        if (!ok) return NotFound(new { message = "Convite não encontrado" });
        return Ok(new { message = "Convite aceito com sucesso" });
    }

    [HttpPost("{id}/invite/decline")]
    public async Task<ActionResult> RecusarConvite([FromRoute] Guid id)
    {
        var ok = await _groups.RecusarConviteAsync(id, UserId);
        if (!ok) return NotFound(new { message = "Convite não encontrado" });
        return Ok(new { message = "Convite recusado" });
    }

    /// <summary>
    /// Encerra a panela: só quem criou, e só com ao menos uma despesa. Antes
    /// qualquer usuário logado que soubesse o id encerrava a panela de outros.
    /// </summary>
    [HttpPut("{id}/finalize")]
    public async Task<ActionResult<GrupoDto>> Finalizar([FromRoute] Guid id)
    {
        var atual = await _groups.ObterAsync(id);
        if (atual == null) return NotFound(new { message = "Panela não encontrada" });
        if (atual.CreatorId != UserId)
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Só quem criou a panela pode encerrá-la." });
        if (!atual.Finalizado && !await _groups.TemDespesasAsync(id))
            return BadRequest(new { message = "Lance ao menos uma despesa antes de encerrar a panela." });
        var g = await _groups.FinalizarAsync(id);
        if (g == null) return NotFound();
        return Ok(new GrupoDto(g.Id, g.Nome, g.Descricao ?? string.Empty, g.CreatorId, g.Finalizado, g.FinalizadoEm, g.CriadoEm));
    }

    [HttpGet("{id}/pdf")]
    public async Task<ActionResult> GerarPdf([FromRoute] Guid id)
    {
        if (!await _groups.EhMembroAtivoAsync(id, UserId))
            return StatusCode(StatusCodes.Status403Forbidden, new { message = "Você não é membro desta panela" });
        var pdf = HttpContext.RequestServices.GetRequiredService<PdfService>();
        var bytes = await pdf.GerarRelatorioGrupoAsync(id);
        return File(bytes, "application/pdf", $"relatorio-grupo-{id}.pdf");
    }
}
