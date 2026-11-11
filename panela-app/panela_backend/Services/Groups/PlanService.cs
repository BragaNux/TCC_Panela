using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Groups;
using Panela.Api.Models.Groups;

namespace Panela.Api.Services.Groups;

/// <summary>
/// Planejamento prévio de uma panela (RF03): cabeçalho (data, local,
/// orçamento) + itens planejados ("envelopes") com responsável, e o
/// comparativo planejado vs. realizado a partir das despesas vinculadas.
/// Todo cálculo aqui é determinístico — a IA só sugere itens.
/// </summary>
public class PlanService
{
    // Conjunto fixo de categorias. As três primeiras batem com os chips que a
    // tela "Nova despesa" do Flutter já infere (churrasco/bebidas/mercado).
    public static readonly string[] CategoriasValidas =
    {
        "comida", "bebida", "mercado", "transporte", "hospedagem", "ingresso", "outros"
    };

    private readonly AppDbContext _db;
    public PlanService(AppDbContext db) { _db = db; }

    public Task<Group?> ObterGrupoAsync(Guid groupId)
        => _db.Groups.FindAsync(groupId).AsTask();

    public Task<bool> EhMembroAtivoAsync(Guid groupId, Guid userId)
        => _db.Members.AnyAsync(m => m.GroupId == groupId && m.UserId == userId && m.Status == MemberStatus.Active);

    // ----- Leitura -----

    public async Task<PlanoCompletoDto> ObterAsync(Guid groupId)
    {
        var plano = await _db.PlanosEvento.AsNoTracking().FirstOrDefaultAsync(p => p.GroupId == groupId);

        var itens = await _db.ItensPlanejados.AsNoTracking()
            .Where(i => i.GroupId == groupId)
            .Include(i => i.Responsavel)
            .OrderBy(i => i.Ordem).ThenBy(i => i.CriadoEm)
            .ToListAsync();

        // Realizado por envelope: SUM(Expense.Amount) WHERE ItemPlanejadoId = item.Id
        var realizadoPorItem = await _db.Expenses.AsNoTracking()
            .Where(e => e.GroupId == groupId && e.ItemPlanejadoId != null)
            .GroupBy(e => e.ItemPlanejadoId!.Value)
            .Select(g => new { ItemId = g.Key, Total = g.Sum(e => e.Amount), Qtd = g.Count() })
            .ToDictionaryAsync(x => x.ItemId, x => (x.Total, x.Qtd));

        // Total da panela: soma direta de Expense.Amount (mesmo critério de
        // CalculationService.ObterResumoPerfilUsuarioAsync — não por split).
        // Acerto via Pix ("Já paguei") é pagamento entre pessoas, não gasto:
        // fica fora, como no alerta de orçamento e no encerramento.
        var realizadoTotal = await _db.Expenses.AsNoTracking()
            .Where(e => e.GroupId == groupId && !e.Descricao.StartsWith("Acerto Pix"))
            .SumAsync(e => (decimal?)e.Amount) ?? 0m;

        var itensDto = itens.Select(i =>
        {
            realizadoPorItem.TryGetValue(i.Id, out var r);
            return MapItem(i, r.Total, r.Qtd);
        }).ToList();

        var somaItens = itensDto.Sum(i => i.ValorPrevisto);
        var realizadoVinculado = itensDto.Sum(i => i.ValorRealizado);
        var planejadoTotal = plano?.OrcamentoTotal ?? somaItens;

        var porCategoria = itensDto
            .GroupBy(i => i.Categoria)
            .Select(g => new CategoriaProgressoDto(g.Key, g.Sum(i => i.ValorPrevisto), g.Sum(i => i.ValorRealizado)))
            .OrderBy(c => Array.IndexOf(CategoriasValidas, c.Categoria))
            .ToList();

        return new PlanoCompletoDto(
            plano == null ? null : MapPlano(plano),
            itensDto,
            new ProgressoPlanoDto(planejadoTotal, somaItens, realizadoVinculado, realizadoTotal, porCategoria)
        );
    }

    // ----- Cabeçalho -----

    public async Task<PlanoCompletoDto> UpsertPlanoAsync(Guid groupId, AtualizarPlanoDto dto)
    {
        if (dto.Local != null && dto.Local.Trim().Length > 200)
            throw new InvalidOperationException("Local deve ter no máximo 200 caracteres");
        if (dto.OrcamentoTotal.HasValue && dto.OrcamentoTotal.Value < 0)
            throw new InvalidOperationException("Orçamento total não pode ser negativo");
        if (dto.DataFim.HasValue && !dto.DataPrevista.HasValue)
            throw new InvalidOperationException("Informe a data de início junto com a de término");
        // No horário de Brasília (UTC-3, sem horário de verão): o fim pode ser no
        // mesmo dia (ex.: das 19h às 23h), só não antes do início.
        if (dto.DataFim.HasValue && dto.DataPrevista.HasValue && NormalizarUtc(dto.DataFim)!.Value.AddHours(-3).Date < NormalizarUtc(dto.DataPrevista)!.Value.AddHours(-3).Date)
            throw new InvalidOperationException("A data de término não pode ser antes do início");
        if (dto.DataFim.HasValue && dto.DataPrevista.HasValue && NormalizarUtc(dto.DataFim)!.Value.AddHours(-3).TimeOfDay != TimeSpan.Zero
            && NormalizarUtc(dto.DataFim)!.Value <= NormalizarUtc(dto.DataPrevista)!.Value)
            throw new InvalidOperationException("O fim tem que ser depois do início");

        var plano = await _db.PlanosEvento.FirstOrDefaultAsync(p => p.GroupId == groupId);
        if (plano == null)
        {
            plano = new PlanoEvento { GroupId = groupId, CriadoEm = DateTime.UtcNow };
            _db.PlanosEvento.Add(plano);
        }

        plano.DataPrevista = NormalizarUtc(dto.DataPrevista);
        plano.DataFim = NormalizarUtc(dto.DataFim);
        plano.Local = string.IsNullOrWhiteSpace(dto.Local) ? null : dto.Local.Trim();
        plano.OrcamentoTotal = dto.OrcamentoTotal;
        plano.AtualizadoEm = DateTime.UtcNow;

        await _db.SaveChangesAsync();
        return await ObterAsync(groupId);
    }

    // ----- Itens -----

    public async Task<ItemPlanejadoDto> CriarItemAsync(Guid groupId, ItemPlanejadoInputDto dto)
    {
        var (descricao, categoria) = await ValidarItemAsync(groupId, dto);
        var ordem = await ProximaOrdemAsync(groupId);

        var item = new ItemPlanejado
        {
            GroupId = groupId,
            Descricao = descricao,
            Categoria = categoria,
            ValorPrevisto = dto.ValorPrevisto,
            ResponsavelUserId = dto.ResponsavelUserId,
            Ordem = ordem,
            CriadoEm = DateTime.UtcNow
        };
        _db.ItensPlanejados.Add(item);
        await _db.SaveChangesAsync();

        return await ObterItemAsync(item.Id) ?? MapItem(item, 0m, 0);
    }

    public async Task<List<ItemPlanejadoDto>> CriarItensEmLoteAsync(Guid groupId, List<ItemPlanejadoInputDto> itens)
    {
        if (itens.Count == 0) throw new InvalidOperationException("Informe ao menos um item");

        // Valida tudo antes de gravar qualquer coisa (lote é atômico).
        var validados = new List<(string descricao, string categoria, ItemPlanejadoInputDto dto)>();
        foreach (var dto in itens)
        {
            var (d, c) = await ValidarItemAsync(groupId, dto);
            validados.Add((d, c, dto));
        }

        var ordem = await ProximaOrdemAsync(groupId);
        var agora = DateTime.UtcNow;
        var novos = validados.Select((v, idx) => new ItemPlanejado
        {
            GroupId = groupId,
            Descricao = v.descricao,
            Categoria = v.categoria,
            ValorPrevisto = v.dto.ValorPrevisto,
            ResponsavelUserId = v.dto.ResponsavelUserId,
            Ordem = ordem + idx,
            CriadoEm = agora
        }).ToList();

        _db.ItensPlanejados.AddRange(novos);
        await _db.SaveChangesAsync();

        var ids = novos.Select(n => n.Id).ToList();
        var criados = await _db.ItensPlanejados.AsNoTracking()
            .Where(i => ids.Contains(i.Id))
            .Include(i => i.Responsavel)
            .OrderBy(i => i.Ordem)
            .ToListAsync();
        return criados.Select(i => MapItem(i, 0m, 0)).ToList();
    }

    /// <returns>null se o item não existe (ou não é desta panela).</returns>
    public async Task<ItemPlanejadoDto?> AtualizarItemAsync(Guid groupId, Guid itemId, ItemPlanejadoInputDto dto)
    {
        var item = await _db.ItensPlanejados.FirstOrDefaultAsync(i => i.Id == itemId && i.GroupId == groupId);
        if (item == null) return null;

        var (descricao, categoria) = await ValidarItemAsync(groupId, dto);
        item.Descricao = descricao;
        item.Categoria = categoria;
        item.ValorPrevisto = dto.ValorPrevisto;
        item.ResponsavelUserId = dto.ResponsavelUserId;
        await _db.SaveChangesAsync();

        return await ObterItemAsync(item.Id);
    }

    /// <returns>false se o item não existe (ou não é desta panela).</returns>
    public async Task<bool> RemoverItemAsync(Guid groupId, Guid itemId)
    {
        var item = await _db.ItensPlanejados.FirstOrDefaultAsync(i => i.Id == itemId && i.GroupId == groupId);
        if (item == null) return false;
        // Despesas vinculadas continuam existindo; o FK é ON DELETE SET NULL.
        _db.ItensPlanejados.Remove(item);
        await _db.SaveChangesAsync();
        return true;
    }

    // ----- Internos -----

    private async Task<ItemPlanejadoDto?> ObterItemAsync(Guid itemId)
    {
        var item = await _db.ItensPlanejados.AsNoTracking()
            .Include(i => i.Responsavel)
            .FirstOrDefaultAsync(i => i.Id == itemId);
        if (item == null) return null;

        var agg = await _db.Expenses.AsNoTracking()
            .Where(e => e.ItemPlanejadoId == itemId)
            .GroupBy(e => e.ItemPlanejadoId)
            .Select(g => new { Total = g.Sum(e => e.Amount), Qtd = g.Count() })
            .FirstOrDefaultAsync();

        return MapItem(item, agg?.Total ?? 0m, agg?.Qtd ?? 0);
    }

    private async Task<(string descricao, string categoria)> ValidarItemAsync(Guid groupId, ItemPlanejadoInputDto dto)
    {
        var descricao = (dto.Descricao ?? "").Trim();
        if (descricao.Length == 0) throw new InvalidOperationException("Descrição do item é obrigatória");
        if (descricao.Length > 200) throw new InvalidOperationException("Descrição do item deve ter no máximo 200 caracteres");

        var categoria = (dto.Categoria ?? "").Trim().ToLowerInvariant();
        if (!CategoriasValidas.Contains(categoria))
            throw new InvalidOperationException($"Categoria inválida. Use uma de: {string.Join(", ", CategoriasValidas)}");

        if (dto.ValorPrevisto < 0) throw new InvalidOperationException("Valor previsto não pode ser negativo");

        if (dto.ResponsavelUserId.HasValue)
        {
            var ehMembro = await EhMembroAtivoAsync(groupId, dto.ResponsavelUserId.Value);
            if (!ehMembro) throw new InvalidOperationException("Responsável precisa ser membro ativo da panela");
        }

        return (descricao, categoria);
    }

    private async Task<int> ProximaOrdemAsync(Guid groupId)
    {
        var max = await _db.ItensPlanejados.Where(i => i.GroupId == groupId).MaxAsync(i => (int?)i.Ordem);
        return (max ?? -1) + 1;
    }

    private static PlanoDto MapPlano(PlanoEvento p)
        => new(p.DataPrevista, p.Local, p.OrcamentoTotal, p.AtualizadoEm, p.DataFim);

    private static ItemPlanejadoDto MapItem(ItemPlanejado i, decimal realizado, int qtd)
        => new(i.Id, i.Descricao, i.Categoria, i.ValorPrevisto, i.ResponsavelUserId, i.Responsavel?.Nome, realizado, qtd, i.Ordem);

    // Npgsql só aceita DateTime com Kind=Utc em "timestamp with time zone".
    // Se o cliente mandar sem offset (Kind=Unspecified) assumimos UTC.
    private static DateTime? NormalizarUtc(DateTime? dt)
    {
        if (!dt.HasValue) return null;
        return dt.Value.Kind switch
        {
            DateTimeKind.Utc => dt.Value,
            DateTimeKind.Local => dt.Value.ToUniversalTime(),
            _ => DateTime.SpecifyKind(dt.Value, DateTimeKind.Utc)
        };
    }
}
