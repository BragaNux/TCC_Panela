using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Notifications;

namespace Panela.Api.Services.Groups;
public class GroupService
{
    private readonly AppDbContext _db;
    private readonly NotificationService _notifications;
    public GroupService(AppDbContext db, NotificationService notifications){ _db = db; _notifications = notifications; }

    public async Task<Group> CriarAsync(Guid creatorId, string nome, string descricao)
    {
        var g = new Group {
            Nome = nome,
            Descricao = descricao,
            CreatorId = creatorId,
            Finalizado = false,
            CreatedAt = DateTime.UtcNow
        };
        _db.Groups.Add(g);
        _db.Members.Add(new Member { Group = g, UserId = creatorId, Status = MemberStatus.Active });
        await _db.SaveChangesAsync();
        return g;
    }

    public Task<List<Group>> ListarAsync(Guid userId)
    {
        return _db.Members
            .Where(m => m.UserId == userId && m.Status == MemberStatus.Active)
            .Select(m => m.Group!)
            .ToListAsync();
    }

    public async Task<Group?> ObterAsync(Guid id)
    {
        return await _db.Groups
            .Include(g => g.Members.Where(m => m.Status == MemberStatus.Active))
            .ThenInclude(m => m.User)
            .Include(g => g.Expenses)
            .ThenInclude(e => e.Payer)
            .FirstOrDefaultAsync(g => g.Id == id);
    }

    /// <summary>
    /// Membros visíveis na aba "Pessoas": ativos e convidados (Pending).
    /// Inactive fica de fora. Consulta <c>Members</c> direto em vez de
    /// <see cref="ObterAsync"/>, que filtra só Active e é usado por outros
    /// fluxos (PDF, IA, cálculo) que dependem desse comportamento.
    /// Devolve null se a panela não existe.
    /// </summary>
    public async Task<List<Member>?> ListarMembrosAsync(Guid groupId)
    {
        var existe = await _db.Groups.AnyAsync(g => g.Id == groupId);
        if (!existe) return null;
        return await _db.Members
            .Where(m => m.GroupId == groupId && (m.Status == MemberStatus.Active || m.Status == MemberStatus.Pending))
            .Include(m => m.User)
            .OrderBy(m => m.Status == MemberStatus.Active ? 0 : 1)
            .ThenBy(m => m.JoinedAt)
            .ToListAsync();
    }

    public async Task EntrarAsync(Guid groupId, Guid userId)
    {
        var existe = await _db.Members.FirstOrDefaultAsync(m => m.GroupId == groupId && m.UserId == userId);
        if (existe != null) return;
        _db.Members.Add(new Member { GroupId = groupId, UserId = userId, Status = MemberStatus.Active });
        await _db.SaveChangesAsync();
    }

    public async Task<Group?> AtualizarAsync(Guid groupId, string nome, string descricao)
    {
        var g = await _db.Groups.FindAsync(groupId);
        if (g == null) return null;
        g.Nome = nome;
        g.Descricao = descricao;
        await _db.SaveChangesAsync();
        return g;
    }

    public async Task<bool> RemoverAsync(Guid groupId)
    {
        var g = await _db.Groups.FindAsync(groupId);
        if (g == null) return false;
        _db.Groups.Remove(g);
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task ConvidarMembroAsync(Guid groupId, Guid userId, Guid requesterId)
    {
        var g = await _db.Groups.FindAsync(groupId);
        if (g == null) return;
        if (g.Finalizado) throw new InvalidOperationException("Grupo finalizado");

        var usuarioExiste = await _db.Users.AnyAsync(u => u.Id == userId);
        if (!usuarioExiste) return;

        var existe = await _db.Members.FirstOrDefaultAsync(m => m.GroupId == groupId && m.UserId == userId);
        if (existe != null) return;

        var requester = await _db.Users.FindAsync(requesterId);
        var requesterNome = requester?.Nome ?? "Alguém";

        _db.Members.Add(new Member { GroupId = groupId, UserId = userId, Status = MemberStatus.Pending });
        await _db.SaveChangesAsync();

        await _notifications.AddAsync(
            userId,
            "group_invite",
            $"{requesterNome} convidou você para o grupo '{g.Nome}'. Aceite ou recuse o convite.",
            groupId,
            grupoNome: g.Nome
        );
    }

    // Mantém compatibilidade: adiciona direto como Active (usado internamente quando necessário)
    public async Task AdicionarMembroAsync(Guid groupId, Guid userId)
    {
        var g = await _db.Groups.FindAsync(groupId);
        if (g == null) return;
        if (g.Finalizado) throw new InvalidOperationException("Grupo finalizado");
        var usuarioExiste = await _db.Users.AnyAsync(u => u.Id == userId);
        if (!usuarioExiste) return;
        var existe = await _db.Members.FirstOrDefaultAsync(m => m.GroupId == groupId && m.UserId == userId);
        if (existe != null) return;
        _db.Members.Add(new Member { GroupId = groupId, UserId = userId, Status = MemberStatus.Active });
        await _db.SaveChangesAsync();
    }

    public async Task<bool> AceitarConviteAsync(Guid groupId, Guid userId)
    {
        var membro = await _db.Members.FirstOrDefaultAsync(m => m.GroupId == groupId && m.UserId == userId && m.Status == MemberStatus.Pending);
        if (membro == null) return false;
        membro.Status = MemberStatus.Active;
        await _db.SaveChangesAsync();

        var g = await _db.Groups.FindAsync(groupId);
        if (g != null)
        {
            var user = await _db.Users.FindAsync(userId);
            var membrosAtivos = await _db.Members.Where(m => m.GroupId == groupId && m.Status == MemberStatus.Active && m.UserId != userId).Select(m => m.UserId).ToListAsync();
            foreach (var uid in membrosAtivos)
                await _notifications.AddAsync(uid, "member_joined", $"{user?.Nome ?? "Um usuário"} aceitou o convite e entrou no grupo '{g.Nome}'.", groupId, grupoNome: g.Nome);
        }
        return true;
    }

    public async Task<bool> RecusarConviteAsync(Guid groupId, Guid userId)
    {
        var membro = await _db.Members.FirstOrDefaultAsync(m => m.GroupId == groupId && m.UserId == userId && m.Status == MemberStatus.Pending);
        if (membro == null) return false;
        _db.Members.Remove(membro);
        await _db.SaveChangesAsync();
        return true;
    }

    public async Task<Group?> FinalizarAsync(Guid groupId)
    {
        var g = await _db.Groups.FindAsync(groupId);
        if (g == null) return null;
        if (g.Finalizado) return g;

        g.Finalizado = true;
        g.FinalizadoEm = DateTime.UtcNow;

        await _db.SaveChangesAsync();
        var membros = await _db.Members.Where(m => m.GroupId == groupId && m.Status == MemberStatus.Active).Select(m => m.UserId).ToListAsync();
        foreach (var uid in membros)
        {
            await _notifications.AddAsync(uid, "group_finalized", $"Grupo '{g.Nome}' foi finalizado", groupId, grupoNome: g.Nome);
        }
        return g;
    }
}
