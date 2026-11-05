using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Auth;
using Panela.Api.Models.Groups;

namespace Panela.Api.Controllers.Auth;

[ApiController]
[Route("api/users")]
[Authorize]
public class UsersController : ControllerBase
{
    private readonly AppDbContext _db;
    public UsersController(AppDbContext db){ _db = db; }

    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    // GET /api/users/search saiu (pente fino, 02/11): o app não usava mais e
    // ele devolvia e-mail e chave Pix de qualquer pessoa a partir do e-mail,
    // passando por cima da regra do /lookup e do /card.

    /// <summary>
    /// "Adicionar amigo" busca a pessoa antes de convidar (autor, 31/10): mostra
    /// foto, nome e a relação com quem busca, sem expor a chave Pix de quem
    /// ainda não é amigo nem divide panela.
    /// </summary>
    [HttpGet("lookup")]
    [EnableRateLimiting("lookup")]
    public async Task<ActionResult<PessoaDto>> Lookup([FromQuery] string email)
    {
        var e = (email ?? "").Trim().ToLower();
        if (e.Length == 0 || !e.Contains('@')) return BadRequest(new { message = "Informe um e-mail válido" });
        var user = await _db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Email.ToLower() == e);
        if (user == null) return NotFound(new { message = "Ninguém com esse e-mail usa o Panela ainda" });
        return Ok(await MontarAsync(user.Id, user.Nome, user.Email, user.ChavePix, user.CreatedAt));
    }

    /// <summary>
    /// Perfil de uma pessoa que aparece no app (amigo, convite ou alguém de uma
    /// panela em comum). Quem não tem relação nenhuma com você dá 404.
    /// </summary>
    [HttpGet("{id:guid}/card")]
    public async Task<ActionResult<PessoaDto>> Card([FromRoute] Guid id)
    {
        var user = await _db.Users.AsNoTracking().FirstOrDefaultAsync(u => u.Id == id);
        if (user == null) return NotFound(new { message = "Pessoa não encontrada" });
        var pessoa = await MontarAsync(user.Id, user.Nome, user.Email, user.ChavePix, user.CreatedAt);
        if (pessoa.Relacao == "nenhum" && pessoa.PanelasJuntas == 0 && !await DividePanelaAsync(id))
            return NotFound(new { message = "Pessoa não encontrada" });
        return Ok(pessoa);
    }

    private async Task<bool> DividePanelaAsync(Guid outro)
    {
        var minhas = _db.Members.Where(m => m.UserId == UserId).Select(m => m.GroupId);
        return await _db.Members.AnyAsync(m => m.UserId == outro && minhas.Contains(m.GroupId));
    }

    private async Task<PessoaDto> MontarAsync(Guid id, string nome, string email, string? chavePix, DateTime criadoEm)
    {
        var eu = UserId;
        if (id == eu)
            return new PessoaDto(id, nome, email, "voce", null, 0, null, chavePix, criadoEm);

        var amizade = await _db.Friendships.AsNoTracking().FirstOrDefaultAsync(f =>
            (f.UserId1 == eu && f.UserId2 == id) || (f.UserId1 == id && f.UserId2 == eu));
        var pedido = amizade != null ? null : await _db.FriendRequests.AsNoTracking().FirstOrDefaultAsync(r =>
            r.Status == "pendente" &&
            ((r.RemetenteId == eu && r.DestinatarioId == id) || (r.RemetenteId == id && r.DestinatarioId == eu)));

        var relacao = amizade != null ? "amigo"
            : pedido == null ? "nenhum"
            : pedido.RemetenteId == eu ? "enviado" : "recebido";

        // Panelas em que os dois estão ativos.
        var minhas = _db.Members.Where(m => m.UserId == eu && m.Status == MemberStatus.Active).Select(m => m.GroupId);
        var juntas = await _db.Members.CountAsync(m =>
            m.UserId == id && m.Status == MemberStatus.Active && minhas.Contains(m.GroupId));

        // Pix só pra quem pode precisar pagar: amigo ou alguém de panela em comum.
        var pix = amizade != null || juntas > 0 ? chavePix : null;
        return new PessoaDto(id, nome, email, relacao, pedido?.Id, juntas, amizade?.CreatedAt, pix, criadoEm);
    }
}
