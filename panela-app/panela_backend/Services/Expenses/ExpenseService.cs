using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Expenses;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Notifications;

namespace Panela.Api.Services.Expenses;
public class ExpenseService
{
    private readonly AppDbContext _db;
    private readonly NotificationService _notifications;
    public ExpenseService(AppDbContext db, NotificationService notifications){ _db = db; _notifications = notifications; }
    public Task<Group?> ObterGrupoAsync(Guid groupId)
    {
        return _db.Groups.FindAsync(groupId).AsTask();
    }
    public async Task<Expense> CriarAsync(Guid groupId, Guid payerId, string descricao, decimal valor, DateTime data, string pagadorNome, List<SplitDto>? splits, Guid? itemPlanejadoId = null)
    {
        if (itemPlanejadoId.HasValue)
        {
            // O envelope precisa ser da mesma panela (RF03: planejado vs. realizado por item).
            var pertence = await _db.ItensPlanejados.AnyAsync(i => i.Id == itemPlanejadoId.Value && i.GroupId == groupId);
            if (!pertence) throw new InvalidOperationException("Item planejado não pertence a este grupo");
        }
        // Só membros ativos participam do rateio (convidados pendentes ainda não aceitaram).
        var membros = await _db.Members
            .Where(m => m.GroupId == groupId && m.Status == MemberStatus.Active)
            .ToListAsync();
        var porUser = membros.ToDictionary(m => m.UserId, m => m);
        // Valida antes de persistir, pra não deixar despesa sem cotas no banco.
        if (splits != null && splits.Count > 0 && splits.Any(s => !porUser.ContainsKey(s.UserId)))
            throw new InvalidOperationException("Participante não é membro ativo da panela");
        var e = new Expense {
            GroupId = groupId,
            PayerId = payerId,
            Descricao = descricao,
            Amount = valor,
            Date = data,
            PagadorNome = pagadorNome,
            ItemPlanejadoId = itemPlanejadoId
        };
        _db.Expenses.Add(e);
        await _db.SaveChangesAsync();
        // Cota de cada membro (por UserId), já em reais — vai na notificação
        // como "impacto financeiro" pra tela Novidades não precisar recalcular.
        var cotaPorUser = new Dictionary<Guid, decimal>();
        if (splits == null || splits.Count == 0)
        {
            var cota = valor / Math.Max(membros.Count, 1);
            foreach (var m in membros)
            {
                _db.Splits.Add(new Split { ExpenseId = e.Id, MemberId = m.Id, Mode = SplitMode.Equal, ShareValue = cota });
                cotaPorUser[m.UserId] = cota;
            }
        }
        else
        {
            foreach (var s in splits)
            {
                var membro = porUser[s.UserId];
                var mode = s.Mode?.ToLowerInvariant() switch
                {
                    "percentage" => SplitMode.Percentage,
                    "fixedamount" => SplitMode.FixedAmount,
                    _ => SplitMode.Equal
                };
                _db.Splits.Add(new Split { ExpenseId = e.Id, MemberId = membro.Id, Mode = mode, ShareValue = s.ShareValue });
                cotaPorUser[s.UserId] = s.ShareValue;
            }
        }
        await _db.SaveChangesAsync();
        var pagador = await _db.Users.FindAsync(payerId);
        var grupo = await _db.Groups.FindAsync(groupId);
        foreach (var m in membros.Where(m => m.UserId != payerId))
        {
            // Membro sem split nessa despesa (divisão customizada que não o
            // incluiu) recebe aviso sem valor: a parte dele não mudou.
            decimal? cotaMembro = cotaPorUser.TryGetValue(m.UserId, out var c) ? c : null;
            await _notifications.AddAsync(
                m.UserId,
                "new_expense",
                $"Nova despesa em '{grupo?.Nome}': {descricao} por {pagador?.Nome}",
                groupId,
                valor: cotaMembro,
                grupoNome: grupo?.Nome
            );
        }
        return e;
    }
    public Task<List<Expense>> ListarPorGrupoAsync(Guid groupId)
    {
        return _db.Expenses.Where(e => e.GroupId == groupId).Include(e => e.Payer).Include(e => e.Splits).ToListAsync();
    }

    public async Task<bool> RemoverAsync(Guid expenseId)
    {
        var e = await _db.Expenses.Include(x => x.Group).FirstOrDefaultAsync(x => x.Id == expenseId);
        if (e == null) return false;
        if (e.Group != null && e.Group.Finalizado) return false;
        _db.Expenses.Remove(e);
        await _db.SaveChangesAsync();
        return true;
    }
}
