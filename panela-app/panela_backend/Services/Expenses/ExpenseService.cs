using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Expenses;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Notifications;
using Panela.Api.Services.Shared;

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
    public async Task<Expense> CriarAsync(Guid groupId, Guid payerId, string descricao, decimal valor, DateTime data, string pagadorNome, List<SplitDto>? splits, Guid? itemPlanejadoId = null, string? categoria = null)
    {
        ItemPlanejado? reserva = null;
        if (itemPlanejadoId.HasValue)
        {
            // A reserva precisa ser da mesma panela (RF03: planejado vs. realizado por item).
            reserva = await _db.ItensPlanejados.FirstOrDefaultAsync(i => i.Id == itemPlanejadoId.Value && i.GroupId == groupId);
            if (reserva == null) throw new InvalidOperationException("Item planejado não pertence a este grupo");
        }
        var cat = categoria?.Trim().ToLowerInvariant();
        if (cat == null || !PlanService.CategoriasValidas.Contains(cat)) cat = reserva?.Categoria;
        // Só membros ativos participam do rateio (convidados pendentes ainda não aceitaram).
        var membros = await _db.Members
            .Where(m => m.GroupId == groupId && m.Status == MemberStatus.Active)
            .ToListAsync();
        var porUser = membros.ToDictionary(m => m.UserId, m => m);
        // Valida antes de persistir, pra não deixar despesa sem cotas no banco.
        if (splits != null && splits.Count > 0 && splits.Any(s => !porUser.ContainsKey(s.UserId)))
            throw new InvalidOperationException("Participante não é membro ativo da panela");
        // Cota zerada ("0%" pra alguém) não é participação: sem isso a pessoa
        // contava no "dividido entre N" e na aproximação de impacto do app.
        if (splits != null && splits.Count > 0)
        {
            splits = splits.Where(s => s.ShareValue > 0).ToList();
            if (splits.Count == 0) throw new InvalidOperationException("A divisão precisa ter ao menos uma pessoa com valor");
        }
        var e = new Expense {
            GroupId = groupId,
            PayerId = payerId,
            Descricao = descricao,
            Amount = valor,
            Date = data,
            PagadorNome = pagadorNome,
            ItemPlanejadoId = itemPlanejadoId,
            Categoria = cat
        };
        _db.Expenses.Add(e);
        await _db.SaveChangesAsync();
        // Cota de cada membro (por UserId), já em reais — vai na notificação
        // como "impacto financeiro" pra tela Novidades não precisar recalcular.
        var cotaPorUser = new Dictionary<Guid, decimal>();
        if (splits == null || splits.Count == 0)
        {
            // Divisão igual em centavos: a cota é gravada com 2 casas, então
            // R$ 100 / 3 virava 33,33 x 3 = 99,99 e um centavo sumia dos saldos
            // (teste FT-07). O resto vai um centavo por pessoa, começando por
            // quem pagou: a soma das cotas sempre fecha com o total.
            var ordem = membros.OrderByDescending(m => m.UserId == payerId).ThenBy(m => m.JoinedAt).ToList();
            var totalCentavos = (long)Math.Round(valor * 100, MidpointRounding.AwayFromZero);
            var n = Math.Max(ordem.Count, 1);
            for (var i = 0; i < ordem.Count; i++)
            {
                var m = ordem[i];
                var cota = (totalCentavos / n + (i < totalCentavos % n ? 1 : 0)) / 100m;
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
        // Só avisa quem entrou na divisão: despesa "só minha" (ou que não
        // inclui alguém) não mexe no bolso dos outros.
        foreach (var m in membros.Where(m => m.UserId != payerId && cotaPorUser.ContainsKey(m.UserId)))
        {
            var cotaMembro = cotaPorUser[m.UserId];
            await _notifications.AddAsync(
                m.UserId,
                "new_expense",
                $"Nova despesa em '{grupo?.Nome}': {descricao} por {pagador?.Nome}",
                groupId,
                valor: cotaMembro,
                grupoNome: grupo?.Nome
            );
        }
        if (grupo != null && !EhAcerto(descricao))
            await AvisarOrcamentoAsync(grupo, reserva, valor, membros.Select(m => m.UserId).ToList());
        return e;
    }

    // Acerto registrado pelo Início ("Acerto Pix → Bruna") é pagamento entre
    // pessoas, não gasto: não entra na conta do orçamento.
    private static bool EhAcerto(string descricao) => descricao.TrimStart().StartsWith("Acerto Pix");

    /// <summary>
    /// Alerta de orçamento: avisa a panela inteira quando a despesa nova faz a
    /// reserva vinculada (ou o orçamento da panela) cruzar 80% ou passar de
    /// 100% do previsto. Só no cruzamento, então cada marco avisa uma vez; e
    /// no máximo um aviso por despesa (o mais grave).
    /// </summary>
    private async Task AvisarOrcamentoAsync(Group grupo, ItemPlanejado? reserva, decimal valor, List<Guid> destinatarios)
    {
        var gastos = _db.Expenses.Where(x => x.GroupId == grupo.Id && !x.Descricao.StartsWith("Acerto Pix"));
        Marco? doItem = null;
        if (reserva != null && reserva.ValorPrevisto > 0)
        {
            var depois = await gastos.Where(x => x.ItemPlanejadoId == reserva.Id).SumAsync(x => (decimal?)x.Amount) ?? 0m;
            doItem = Cruzou(depois - valor, depois, reserva.ValorPrevisto);
        }

        var plano = await _db.PlanosEvento.AsNoTracking().FirstOrDefaultAsync(p => p.GroupId == grupo.Id);
        var teto = plano?.OrcamentoTotal
            ?? await _db.ItensPlanejados.Where(i => i.GroupId == grupo.Id).SumAsync(i => (decimal?)i.ValorPrevisto)
            ?? 0m;
        Marco? daPanela = null;
        if (teto > 0)
        {
            var depois = await gastos.SumAsync(x => (decimal?)x.Amount) ?? 0m;
            daPanela = Cruzou(depois - valor, depois, teto);
        }

        string? titulo = null, mensagem = null;
        if (daPanela is { Estourou: true } p1)
        {
            titulo = "Orçamento estourado";
            mensagem = $"O orçamento da panela '{grupo.Nome}' passou do previsto: {Formato.Reais(p1.Depois)} de {Formato.Reais(teto)}.";
        }
        else if (doItem is { Estourou: true } i1)
        {
            titulo = "Reserva estourada";
            mensagem = $"A reserva '{reserva!.Descricao}' da panela '{grupo.Nome}' passou do previsto: {Formato.Reais(i1.Depois)} de {Formato.Reais(reserva.ValorPrevisto)}.";
        }
        else if (daPanela is Marco p2)
        {
            titulo = "Orçamento quase no limite";
            mensagem = $"O orçamento da panela '{grupo.Nome}' chegou a {p2.Percentual}%: {Formato.Reais(p2.Depois)} de {Formato.Reais(teto)}.";
        }
        else if (doItem is Marco i2)
        {
            titulo = "Reserva quase no limite";
            mensagem = $"A reserva '{reserva!.Descricao}' da panela '{grupo.Nome}' chegou a {i2.Percentual}%: {Formato.Reais(i2.Depois)} de {Formato.Reais(reserva.ValorPrevisto)}.";
        }
        if (mensagem == null) return;

        // No push as aspas sobram (na tela elas viram negrito).
        var pushBody = System.Text.RegularExpressions.Regex.Replace(mensagem, "'([^']*)'", "$1");
        // Inclui quem pagou: é ele quem acabou de estourar, e o aviso fica nas
        // Novidades de todo mundo.
        foreach (var uid in destinatarios)
        {
            await _notifications.AddAsync(uid, "budget_alert", mensagem, grupo.Id, grupoNome: grupo.Nome, pushTitle: titulo, pushBody: pushBody);
        }
    }

    private record Marco(decimal Depois, int Percentual, bool Estourou);

    // 80% e 100% são os marcos; a despesa precisa atravessar um deles.
    private static Marco? Cruzou(decimal antes, decimal depois, decimal previsto)
    {
        var percentual = (int)Math.Floor(depois / previsto * 100);
        if (antes <= previsto && depois > previsto) return new Marco(depois, percentual, true);
        var limite = previsto * 0.8m;
        if (antes < limite && depois >= limite && depois <= previsto) return new Marco(depois, percentual, false);
        return null;
    }
    public Task<List<Expense>> ListarPorGrupoAsync(Guid groupId)
    {
        return _db.Expenses.Where(e => e.GroupId == groupId).Include(e => e.Payer).Include(e => e.Splits).ThenInclude(s => s.Member).ToListAsync();
    }

    public Task<Guid?> GrupoDaDespesaAsync(Guid expenseId)
        => _db.Expenses.Where(e => e.Id == expenseId).Select(e => (Guid?)e.GroupId).FirstOrDefaultAsync();

    public async Task<bool> RemoverAsync(Guid expenseId)
    {
        var e = await _db.Expenses.Include(x => x.Group).FirstOrDefaultAsync(x => x.Id == expenseId);
        if (e == null) return false;
        // Encerrada: só o acerto pode ser desfeito (o "Desfazer" do "Já paguei").
        if (e.Group != null && e.Group.Finalizado && !EhAcerto(e.Descricao)) return false;
        _db.Expenses.Remove(e);
        await _db.SaveChangesAsync();
        return true;
    }
}
