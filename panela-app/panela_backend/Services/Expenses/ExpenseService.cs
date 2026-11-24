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
        var d = await MontarDivisaoAsync(groupId, payerId, valor, splits, itemPlanejadoId, categoria);
        var e = new Expense {
            GroupId = groupId,
            PayerId = payerId,
            Descricao = descricao,
            Amount = valor,
            Date = data,
            PagadorNome = pagadorNome,
            ItemPlanejadoId = itemPlanejadoId,
            Categoria = d.Categoria
        };
        _db.Expenses.Add(e);
        await _db.SaveChangesAsync();
        AdicionarCotas(e.Id, d);
        await _db.SaveChangesAsync();
        var pagador = await _db.Users.FindAsync(payerId);
        var grupo = await _db.Groups.FindAsync(groupId);
        // Só avisa quem entrou na divisão: despesa "só minha" (ou que não
        // inclui alguém) não mexe no bolso dos outros.
        foreach (var m in d.Membros.Where(m => m.UserId != payerId && d.CotaPorUser.ContainsKey(m.UserId)))
        {
            var cotaMembro = d.CotaPorUser[m.UserId];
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
            await AvisarOrcamentoAsync(grupo, d.Reserva, valor, valor, d.Membros.Select(m => m.UserId).ToList());
        return e;
    }

    /// <summary>Uma despesa com as cotas (e o membro de cada cota), pra tela de detalhe/edição.</summary>
    public Task<Expense?> ObterAsync(Guid expenseId)
        => _db.Expenses.AsNoTracking()
            .Include(e => e.Splits).ThenInclude(s => s.Member)
            .FirstOrDefaultAsync(e => e.Id == expenseId);

    /// <summary>
    /// Edita uma despesa: troca descrição, valor, data (se vier), reserva,
    /// categoria e a divisão inteira, com as mesmas regras do criar. Quem
    /// pagou não muda. Devolve null se a despesa não existe; regra de negócio
    /// violada vira InvalidOperationException (400 no controller).
    /// </summary>
    public async Task<Expense?> AtualizarAsync(Guid expenseId, Guid editorId, string descricao, decimal valor, DateTime? data, List<SplitDto>? splits, Guid? itemPlanejadoId = null, string? categoria = null)
    {
        var e = await _db.Expenses.Include(x => x.Group).Include(x => x.Splits).FirstOrDefaultAsync(x => x.Id == expenseId);
        if (e == null) return null;
        if (e.Group.Finalizado) throw new InvalidOperationException("Não é possível editar despesas em grupo finalizado");
        // Acerto é pagamento entre duas pessoas, criado pelo "Já paguei"; o
        // caminho pra corrigir é desfazer e registrar de novo.
        if (EhAcerto(e.Descricao)) throw new InvalidOperationException("Acertos não podem ser editados. Apague e registre de novo.");
        // E o contrário: uma despesa não pode virar acerto (sairia do
        // orçamento e mudaria de tipo sem ninguém perceber).
        if (EhAcerto(descricao)) throw new InvalidOperationException("A descrição não pode começar com \"Acerto Pix\": esse nome é só dos acertos registrados no Início.");
        if (valor <= 0) throw new InvalidOperationException("Valor deve ser positivo");

        // Mesmo pagador de antes: é ele quem fica com o centavo da divisão igual.
        var d = await MontarDivisaoAsync(e.GroupId, e.PayerId, valor, splits, itemPlanejadoId, categoria);
        var valorAntes = e.Amount;
        var reservaAntes = e.ItemPlanejadoId;

        // Tudo num SaveChanges só: as cotas antigas saem e as novas entram
        // junto com os campos da despesa.
        _db.Splits.RemoveRange(e.Splits);
        e.Descricao = descricao;
        e.Amount = valor;
        if (data.HasValue) e.Date = data.Value;
        e.ItemPlanejadoId = itemPlanejadoId;
        e.Categoria = d.Categoria;
        AdicionarCotas(e.Id, d);
        await _db.SaveChangesAsync();

        // Avisa todo mundo da panela menos quem editou, inclusive quem saiu
        // da divisão (o saldo dele mudou também). Valor = a cota nova de cada
        // um; null pra quem não está mais na divisão.
        var editor = await _db.Users.FindAsync(editorId);
        var grupo = e.Group;
        foreach (var m in d.Membros.Where(m => m.UserId != editorId))
        {
            decimal? cota = d.CotaPorUser.TryGetValue(m.UserId, out var v) ? v : null;
            await _notifications.AddAsync(
                m.UserId,
                "expense_updated",
                $"Despesa editada em '{grupo.Nome}': {descricao}, por {editor?.Nome}",
                e.GroupId,
                valor: cota,
                grupoNome: grupo.Nome
            );
        }
        // Se a edição aumentou o gasto, pode cruzar um marco do orçamento.
        // Reserva trocada: a despesa inteira é novidade pra reserva nova.
        var acrescimoReserva = d.Reserva != null && d.Reserva.Id == reservaAntes ? valor - valorAntes : valor;
        await AvisarOrcamentoAsync(grupo, d.Reserva, acrescimoReserva, valor - valorAntes, d.Membros.Select(m => m.UserId).ToList());
        return e;
    }

    /// <summary>Reserva, categoria e cotas já validadas de uma despesa (criar e editar).</summary>
    private sealed record Divisao(
        ItemPlanejado? Reserva,
        string? Categoria,
        List<Member> Membros,
        List<(Member Membro, SplitMode Mode, decimal Cota)> Cotas,
        Dictionary<Guid, decimal> CotaPorUser);

    /// <summary>
    /// Regras de divisão comuns ao criar e ao editar. Valida tudo antes de
    /// gravar, pra não deixar despesa sem cotas (ou com cotas erradas) no banco.
    /// </summary>
    private async Task<Divisao> MontarDivisaoAsync(Guid groupId, Guid payerId, decimal valor, List<SplitDto>? splits, Guid? itemPlanejadoId, string? categoria)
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
        if (splits != null && splits.Count > 0 && splits.Any(s => !porUser.ContainsKey(s.UserId)))
            throw new InvalidOperationException("Participante não é membro ativo da panela");
        // Cota zerada ("0%" pra alguém) não é participação: sem isso a pessoa
        // contava no "dividido entre N" e na aproximação de impacto do app.
        if (splits != null && splits.Count > 0)
        {
            splits = splits.Where(s => s.ShareValue > 0).ToList();
            if (splits.Count == 0) throw new InvalidOperationException("A divisão precisa ter ao menos uma pessoa com valor");
            if (splits.Select(s => s.UserId).Distinct().Count() != splits.Count)
                throw new InvalidOperationException("A mesma pessoa aparece mais de uma vez na divisão");
            // As cotas entram direto nos saldos: se não fecharem com o total,
            // sobra ou falta dinheiro na panela. Pesa mais na edição, onde é
            // fácil mudar o valor e esquecer de refazer a divisão.
            var soma = splits.Sum(s => s.ShareValue);
            if (Math.Round(soma, 2) != Math.Round(valor, 2))
                throw new InvalidOperationException($"A divisão não fecha com o total: as partes somam {Formato.Reais(soma)} e a despesa é de {Formato.Reais(valor)}.");
        }

        // Cota de cada membro (por UserId), já em reais: vai na notificação
        // como "impacto financeiro" pra tela Novidades não precisar recalcular.
        var cotas = new List<(Member, SplitMode, decimal)>();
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
                cotas.Add((m, SplitMode.Equal, cota));
                cotaPorUser[m.UserId] = cota;
            }
        }
        else
        {
            foreach (var s in splits)
            {
                var mode = s.Mode?.ToLowerInvariant() switch
                {
                    "percentage" => SplitMode.Percentage,
                    "fixedamount" => SplitMode.FixedAmount,
                    _ => SplitMode.Equal
                };
                cotas.Add((porUser[s.UserId], mode, s.ShareValue));
                cotaPorUser[s.UserId] = s.ShareValue;
            }
        }
        return new Divisao(reserva, cat, membros, cotas, cotaPorUser);
    }

    private void AdicionarCotas(Guid expenseId, Divisao d)
    {
        foreach (var (membro, mode, cota) in d.Cotas)
            _db.Splits.Add(new Split { ExpenseId = expenseId, MemberId = membro.Id, Mode = mode, ShareValue = cota });
    }

    // Acerto registrado pelo Início ("Acerto Pix → Bruna") é pagamento entre
    // pessoas, não gasto: não entra na conta do orçamento.
    public static bool EhAcerto(string? descricao) => descricao?.TrimStart().StartsWith("Acerto Pix") == true;

    /// <summary>
    /// Alerta de orçamento: avisa a panela inteira quando a despesa nova faz a
    /// reserva vinculada (ou o orçamento da panela) cruzar 80% ou passar de
    /// 100% do previsto. Só no cruzamento, então cada marco avisa uma vez; e
    /// no máximo um aviso por despesa (o mais grave). Os acréscimos são o
    /// quanto o gasto subiu: no criar, o valor da despesa; na edição, a
    /// diferença (se diminuiu, nenhum marco é cruzado).
    /// </summary>
    private async Task AvisarOrcamentoAsync(Group grupo, ItemPlanejado? reserva, decimal acrescimoReserva, decimal acrescimoPanela, List<Guid> destinatarios)
    {
        var gastos = _db.Expenses.Where(x => x.GroupId == grupo.Id && !x.Descricao.StartsWith("Acerto Pix"));
        Marco? doItem = null;
        if (reserva != null && reserva.ValorPrevisto > 0)
        {
            var depois = await gastos.Where(x => x.ItemPlanejadoId == reserva.Id).SumAsync(x => (decimal?)x.Amount) ?? 0m;
            doItem = Cruzou(depois - acrescimoReserva, depois, reserva.ValorPrevisto);
        }

        var plano = await _db.PlanosEvento.AsNoTracking().FirstOrDefaultAsync(p => p.GroupId == grupo.Id);
        var teto = plano?.OrcamentoTotal
            ?? await _db.ItensPlanejados.Where(i => i.GroupId == grupo.Id).SumAsync(i => (decimal?)i.ValorPrevisto)
            ?? 0m;
        Marco? daPanela = null;
        if (teto > 0)
        {
            var depois = await gastos.SumAsync(x => (decimal?)x.Amount) ?? 0m;
            daPanela = Cruzou(depois - acrescimoPanela, depois, teto);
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
