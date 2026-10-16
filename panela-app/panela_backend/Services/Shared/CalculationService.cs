using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Reports;
using Panela.Api.Models.Groups;

namespace Panela.Api.Services.Shared;

public class CalculationService
{
    private readonly AppDbContext _db;
    
    public CalculationService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<Dictionary<Guid, decimal>> CalcularSaldosAsync(Guid groupId)
    {
        var expenses = await _db.Expenses
            .Where(e => e.GroupId == groupId)
            .Include(e => e.Splits)
            .ThenInclude(s => s.Member)
            .ToListAsync();

        var members = await _db.Members
            .Where(m => m.GroupId == groupId)
            .ToListAsync();

        var saldos = new Dictionary<Guid, decimal>();

        // Inicializar todos os usuários do grupo com saldo 0 (por UserId)
        foreach (var member in members)
        {
            saldos[member.UserId] = 0;
        }

        // Calcular saldos para cada despesa (chave por UserId)
        foreach (var expense in expenses)
        {
            // O pagador (UserId) recebe de volta o que pagou
            if (!saldos.ContainsKey(expense.PayerId)) saldos[expense.PayerId] = 0;
            saldos[expense.PayerId] += expense.Amount;

            // Cada participante (Member.UserId) deve pagar sua parte
            foreach (var split in expense.Splits)
            {
                var uid = split.Member.UserId;
                if (!saldos.ContainsKey(uid)) saldos[uid] = 0;
                saldos[uid] -= split.ShareValue;
            }
        }

        return saldos;
    }

    public List<TransacaoSimplificada> SimplificarTransacoes(Dictionary<Guid, decimal> saldos)
    {
        var transacoes = new List<TransacaoSimplificada>();
        
        // Separar devedores e credores
        var devedores = saldos.Where(kv => kv.Value < 0).OrderBy(kv => kv.Value).ToList();
        var credores = saldos.Where(kv => kv.Value > 0).OrderByDescending(kv => kv.Value).ToList();

        // Algoritmo guloso para simplificar transações
        while (devedores.Count > 0 && credores.Count > 0)
        {
            var maiorDevedor = devedores.First();
            var maiorCredor = credores.First();

            var valorTransacao = Math.Min(Math.Abs(maiorDevedor.Value), maiorCredor.Value);

            transacoes.Add(new TransacaoSimplificada
            {
                DevedorId = maiorDevedor.Key,
                CredorId = maiorCredor.Key,
                Valor = valorTransacao
            });

            // Atualizar saldos
            var novoSaldoDevedor = maiorDevedor.Value + valorTransacao;
            var novoSaldoCredor = maiorCredor.Value - valorTransacao;

            // Remover ou atualizar devedor
            devedores.RemoveAt(0);
            if (novoSaldoDevedor < 0)
            {
                devedores.Insert(0, new KeyValuePair<Guid, decimal>(maiorDevedor.Key, novoSaldoDevedor));
                devedores.Sort((a, b) => a.Value.CompareTo(b.Value));
            }

            // Remover ou atualizar credor
            credores.RemoveAt(0);
            if (novoSaldoCredor > 0)
            {
                credores.Insert(0, new KeyValuePair<Guid, decimal>(maiorCredor.Key, novoSaldoCredor));
                credores.Sort((a, b) => b.Value.CompareTo(a.Value));
            }
        }

        return transacoes;
    }

    public async Task<ResumoFinanceiroDto> ObterResumoFinanceiroAsync(Guid groupId)
    {
        var saldos = await CalcularSaldosAsync(groupId);
        var transacoes = SimplificarTransacoes(saldos);

        var membrosInfo = await _db.Members
            .Where(m => m.GroupId == groupId)
            .Include(m => m.User)
            .ToDictionaryAsync(m => m.UserId, m => m.User.Nome);

        var transacoesComNomes = transacoes.Select(t => new TransacaoSimplificadaDto(
            t.DevedorId,
            membrosInfo.GetValueOrDefault(t.DevedorId, "Desconhecido"),
            t.CredorId,
            membrosInfo.GetValueOrDefault(t.CredorId, "Desconhecido"),
            t.Valor
        )).ToList();

        var saldosComNomes = saldos.ToDictionary(
            kvp => kvp.Key,
            kvp => new SaldoInfoDto(
                kvp.Key,
                membrosInfo.GetValueOrDefault(kvp.Key, "Desconhecido"),
                kvp.Value
            )
        );

        return new ResumoFinanceiroDto(saldosComNomes, transacoesComNomes);
    }

    public async Task<SaldoConsolidadoDto> ObterSaldoConsolidadoUsuarioAsync(Guid userId)
    {
        // Panelas encerradas também: encerrar congela os gastos, não quita as
        // dívidas. Antes quem encerrava com R$ 180 a receber via "Tudo em
        // dia" no Início. Panela já quitada não gera pendência.
        var groupIds = await _db.Members
            .Where(m => m.UserId == userId && m.Status == MemberStatus.Active)
            .Select(m => m.GroupId)
            .ToListAsync();

        var pendencias = new List<PendenciaDto>();
        decimal totalDevo = 0;
        decimal totalReceber = 0;

        foreach (var groupId in groupIds)
        {
            var saldos = await CalcularSaldosAsync(groupId);
            var transacoes = SimplificarTransacoes(saldos)
                .Where(t => t.DevedorId == userId || t.CredorId == userId)
                .ToList();

            if (transacoes.Count == 0) continue;

            var group = await _db.Groups.FindAsync(groupId);

            var contraparteIds = transacoes
                .Select(t => t.DevedorId == userId ? t.CredorId : t.DevedorId)
                .Distinct()
                .ToList();
            var contrapartes = await _db.Users
                .Where(u => contraparteIds.Contains(u.Id))
                .ToDictionaryAsync(u => u.Id, u => u);

            foreach (var t in transacoes)
            {
                var souDevedor = t.DevedorId == userId;
                var contraparteId = souDevedor ? t.CredorId : t.DevedorId;
                var contraparte = contrapartes.GetValueOrDefault(contraparteId);

                pendencias.Add(new PendenciaDto(
                    contraparteId,
                    contraparte?.Nome ?? "Desconhecido",
                    contraparte?.ChavePix,
                    t.Valor,
                    souDevedor ? "pagar" : "receber",
                    group?.Nome ?? "",
                    groupId
                ));

                if (souDevedor) totalDevo += t.Valor;
                else totalReceber += t.Valor;
            }
        }

        return new SaldoConsolidadoDto(totalReceber - totalDevo, totalDevo, totalReceber, pendencias);
    }

    public async Task<ProfileSummaryDto> ObterResumoPerfilUsuarioAsync(Guid userId)
    {
        // Panelas onde o usuário é membro ativo hoje (abertas e finalizadas contam,
        // mesmo critério usado em GroupService.ListarAsync / GET /api/groups)
        var groupIds = await _db.Members
            .Where(m => m.UserId == userId && m.Status == MemberStatus.Active)
            .Select(m => m.GroupId)
            .Distinct()
            .ToListAsync();

        var panelasCount = groupIds.Count;

        // "Movimentado" = soma direta de Expense.Amount de todas as despesas dessas
        // panelas (não por split, pra não contar a mesma despesa mais de uma vez).
        var totalMovimentado = groupIds.Count == 0
            ? 0m
            : await _db.Expenses
                .Where(e => groupIds.Contains(e.GroupId))
                .SumAsync(e => e.Amount);

        var amigosCount = await _db.Friendships
            .CountAsync(f => f.UserId1 == userId || f.UserId2 == userId);

        return new ProfileSummaryDto(panelasCount, amigosCount, totalMovimentado);
    }
}

public class TransacaoSimplificada
{
    public Guid DevedorId { get; set; }
    public Guid CredorId { get; set; }
    public decimal Valor { get; set; }
}

public record TransacaoSimplificadaDto(
    Guid DevedorId,
    string DevedorNome,
    Guid CredorId,
    string CredorNome,
    decimal Valor
);

public record SaldoInfoDto(
    Guid UserId,
    string UserNome,
    decimal Saldo
);

public record ResumoFinanceiroDto(
    Dictionary<Guid, SaldoInfoDto> Saldos,
    List<TransacaoSimplificadaDto> TransacoesSimplificadas
);
