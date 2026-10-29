using System.Globalization;
using Regex = System.Text.RegularExpressions.Regex;
using RegexOptions = System.Text.RegularExpressions.RegexOptions;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Ai;
using Panela.Api.Services.Shared;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

namespace Panela.Api.Services.Reports;

/// <summary>
/// Relatório da panela em PDF (A4), compartilhável pelo app. Parcial
/// enquanto a panela está aberta; final depois de encerrada.
///
/// Ordem pensada pra quem recebe o arquivo no WhatsApp: primeiro o que
/// fazer (quanto gastaram e quem paga quem, com a chave Pix), depois o
/// porquê (quem pagou e quanto consumiu, para onde foi o dinheiro, o
/// planejado vs. realizado) e, no fim, a lista de despesas para conferir.
/// Acertos via Pix ("Acerto Pix → Bruna") são pagamento entre pessoas, não
/// gasto: ficam fora dos totais e aparecem numa lista própria.
///
/// Cores e regras do redesenho do app: verde só para "a receber" e marca,
/// vermelho-terra para "a pagar", barras neutras, roxo só no bloco de IA.
/// </summary>
public class PdfService
{
    private readonly AppDbContext _db;
    private readonly CalculationService _calculationService;
    private readonly AiService _aiService;

    public PdfService(AppDbContext db, CalculationService calculationService, AiService aiService)
    {
        _db = db;
        _calculationService = calculationService;
        _aiService = aiService;
        QuestPDF.Settings.License = LicenseType.Community;
    }

    public async Task<byte[]> GerarRelatorioGrupoAsync(Guid groupId)
    {
        var grupo = await _db.Groups.AsNoTracking()
            .Include(g => g.Creator)
            .Include(g => g.Members.Where(m => m.Status == MemberStatus.Active))
            .ThenInclude(m => m.User)
            .Include(g => g.Expenses)
            .ThenInclude(e => e.Splits)
            .ThenInclude(s => s.Member)
            .AsSplitQuery()
            .FirstOrDefaultAsync(g => g.Id == groupId)
            ?? throw new InvalidOperationException("Grupo não encontrado");

        var plano = await _db.PlanosEvento.AsNoTracking().FirstOrDefaultAsync(p => p.GroupId == groupId);
        var reservas = await _db.ItensPlanejados.AsNoTracking()
            .Where(i => i.GroupId == groupId)
            .OrderBy(i => i.Ordem).ThenBy(i => i.CriadoEm)
            .ToListAsync();
        var resumo = await _calculationService.ObterResumoFinanceiroAsync(groupId);

        // Panela quite: "Como fechar a conta" já diz isso, o bloco da IA só repetiria.
        string ia = string.Empty;
        if (resumo.Saldos.Values.Any(s => s.Saldo != 0))
        {
            try { ia = PdfFormat.SanitizeAiText(await _aiService.SummarizeGroupAsync(groupId)); }
            catch { ia = string.Empty; }
        }
        // Mensagem de erro da IA ("Erro na chamada da IA...") não vai pro relatório.
        if (ia.StartsWith("Erro", StringComparison.OrdinalIgnoreCase) || ia.StartsWith("Não foi possível")) ia = string.Empty;

        var dados = RelatorioDados.Montar(grupo, plano, reservas, resumo, ia);
        return Document.Create(c => Relatorio.Compor(c, dados)).GeneratePdf();
    }
}

/// <summary>Tudo que o relatório mostra, já calculado (o layout só desenha).</summary>
public sealed class RelatorioDados
{
    public required Group Grupo { get; init; }
    public required List<Expense> Gastos { get; init; }
    /// <summary>Categoria de cada gasto: a salva, a da reserva ou a da descrição.</summary>
    public required Dictionary<Guid, string> Categorias { get; init; }
    public required List<Expense> Acertos { get; init; }
    public required decimal Total { get; init; }
    public required int Pessoas { get; init; }
    public required List<LinhaMembro> Membros { get; init; }
    public required List<TransacaoSimplificadaDto> Transferencias { get; init; }
    public required Dictionary<Guid, string?> ChavesPix { get; init; }
    public required List<(string Categoria, decimal Valor)> PorCategoria { get; init; }
    public decimal? Orcamento { get; init; }
    public required List<(ItemPlanejado Item, decimal Realizado)> Reservas { get; init; }
    public string? Local { get; init; }
    public DateTime? DataPrevista { get; init; }
    public required string ResumoIa { get; init; }
    public required DateTime GeradoEm { get; init; }

    public record LinhaMembro(string Nome, decimal Pagou, decimal Parte, decimal Saldo);

    public static RelatorioDados Montar(Group g, PlanoEvento? plano, List<ItemPlanejado> reservas, ResumoFinanceiroDto resumo, string ia)
    {
        var despesas = g.Expenses.ToList();
        var acertos = despesas.Where(EhAcerto).OrderBy(e => e.Date).ToList();
        var gastos = despesas.Where(e => !EhAcerto(e)).OrderBy(e => e.Date).ToList();
        var membros = g.Members.ToList();

        var linhas = membros.Select(m => new LinhaMembro(
                m.User?.Nome ?? "Sem nome",
                gastos.Where(e => e.PayerId == m.UserId).Sum(e => e.Amount),
                gastos.SelectMany(e => e.Splits).Where(s => s.MemberId == m.Id).Sum(s => s.ShareValue),
                Math.Round(resumo.Saldos.TryGetValue(m.UserId, out var s) ? s.Saldo : 0, 2)))
            .OrderByDescending(l => l.Saldo)
            .ToList();

        var categoriaReserva = reservas.ToDictionary(r => r.Id, r => r.Categoria);
        string CategoriaDe(Expense e) => e.Categoria
            ?? (e.ItemPlanejadoId is Guid id && categoriaReserva.TryGetValue(id, out var c) ? c : null)
            ?? CategoriaInferida.Da(e.Descricao)
            ?? "outros";
        var categorias = gastos.ToDictionary(e => e.Id, CategoriaDe);
        var porCategoria = gastos
            .GroupBy(e => categorias[e.Id])
            .Select(gr => (Categoria: gr.Key, Valor: gr.Sum(e => e.Amount)))
            .OrderByDescending(x => x.Valor)
            .ToList();

        var realizadoPorReserva = gastos.Where(e => e.ItemPlanejadoId != null)
            .GroupBy(e => e.ItemPlanejadoId!.Value)
            .ToDictionary(gr => gr.Key, gr => gr.Sum(e => e.Amount));

        var orcamento = plano?.OrcamentoTotal ?? (reservas.Count > 0 ? reservas.Sum(r => r.ValorPrevisto) : null);

        return new RelatorioDados
        {
            Grupo = g,
            Gastos = gastos,
            Categorias = categorias,
            Acertos = acertos,
            Total = gastos.Sum(e => e.Amount),
            Pessoas = Math.Max(membros.Count, 1),
            Membros = linhas,
            Transferencias = resumo.TransacoesSimplificadas ?? new(),
            ChavesPix = membros.ToDictionary(m => m.UserId, m => m.User?.ChavePix),
            PorCategoria = porCategoria,
            Orcamento = orcamento is > 0 ? orcamento : null,
            Reservas = reservas.Select(r => (r, realizadoPorReserva.GetValueOrDefault(r.Id))).ToList(),
            Local = plano?.Local,
            DataPrevista = plano?.DataPrevista,
            ResumoIa = ia,
            GeradoEm = DateTime.UtcNow,
        };
    }

    private static bool EhAcerto(Expense e) => e.Descricao.TrimStart().StartsWith("Acerto Pix");
}

/// <summary>Tokens do redesenho (design_handoff_panela_redesign/README.md).</summary>
public static class Brand
{
    public const string Ink = "#1b1d18";
    public const string Paper = "#f4f1ea";
    public const string Surface = "#fffefb";
    public const string SurfaceAlt = "#f0ede3";
    public const string Line = "#e2ded3";
    public const string Text = "#1b1d18";
    public const string TextBody = "#4b4e46";
    public const string TextMuted = "#85887d";
    public const string OnInk = "#f4f1ea";
    public const string MutedOnInk = "#8e9186";
    public const string Receber = "#0e6b4d";
    public const string ReceberBg = "#dfeee4";
    public const string Pagar = "#b0472a";
    public const string PagarBg = "#f7e4dc";
    public const string Ia = "#5c4bb5";
    public const string IaBg = "#e9e5f8";
    public const string Bar = "#4b4e46";
}

/// <summary>
/// Formatação sem depender da cultura do sistema (container Linux pode não
/// ter dados de pt-BR): sempre "R$ 1.234,56".
/// </summary>
public static class PdfFormat
{
    public static string Money(decimal value)
    {
        var n = Math.Abs(value).ToString("N2", CultureInfo.InvariantCulture)
            .Replace(",", "#").Replace(".", ",").Replace("#", ".");
        return $"R$ {n}";
    }

    /// <summary>"+R$ 10,00", "−R$ 10,00" (sinal tipográfico) ou "R$ 0,00".</summary>
    public static string Signed(decimal value) =>
        value > 0 ? $"+{Money(value)}" : value < 0 ? $"−{Money(value)}" : Money(0);

    private static readonly TimeZoneInfo Brasilia = FindBrasilia();

    private static TimeZoneInfo FindBrasilia()
    {
        foreach (var id in new[] { "America/Sao_Paulo", "E. South America Standard Time" })
        {
            try { return TimeZoneInfo.FindSystemTimeZoneById(id); } catch { }
        }
        return TimeZoneInfo.CreateCustomTimeZone("BRT", TimeSpan.FromHours(-3), "BRT", "BRT");
    }

    public static DateTime Local(DateTime utc) =>
        TimeZoneInfo.ConvertTimeFromUtc(DateTime.SpecifyKind(utc, DateTimeKind.Utc), Brasilia);

    public static string Date(DateTime utc) => Local(utc).ToString("dd/MM/yyyy");

    private static readonly string[] Meses =
        { "jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez" };

    public static string ShortDate(DateTime utc)
    {
        var d = Local(utc);
        return $"{d.Day} {Meses[d.Month - 1]}";
    }

    public static string Categoria(string key) => key switch
    {
        "comida" => "Comida",
        "bebida" => "Bebida",
        "mercado" => "Mercado",
        "transporte" => "Transporte",
        "hospedagem" => "Hospedagem",
        "ingresso" => "Ingresso",
        _ => "Outros",
    };

    private static readonly Regex SurrogatePairs = new(@"\p{Cs}", RegexOptions.Compiled);
    private static readonly Regex MarkdownMarkers = new(@"^#+\s*|\*\*|__|^[-*]\s+", RegexOptions.Compiled | RegexOptions.Multiline);

    public static string SanitizeAiText(string text)
    {
        if (string.IsNullOrWhiteSpace(text)) return text;
        var noEmoji = SurrogatePairs.Replace(text, string.Empty);
        return MarkdownMarkers.Replace(noEmoji, string.Empty).Replace(" — ", ", ").Replace("—", "-").Trim();
    }
}

internal static class Relatorio
{
    /// <summary>Logo do Panela (panela-logo.png embutido no assembly).</summary>
    private static readonly byte[]? Logo = CarregarLogo();

    private static byte[]? CarregarLogo()
    {
        using var s = typeof(Relatorio).Assembly.GetManifestResourceStream("panela-logo.png");
        if (s == null) return null;
        using var ms = new MemoryStream();
        s.CopyTo(ms);
        return ms.ToArray();
    }

    public static void Compor(IDocumentContainer container, RelatorioDados d)
    {
        container.Page(page =>
        {
            page.Size(PageSizes.A4);
            page.Margin(0);
            page.PageColor(Brand.Surface);
            page.DefaultTextStyle(x => x.FontSize(10).FontColor(Brand.Text).LineHeight(1.25f));

            // Faixa escura só na primeira página; as outras começam direto no conteúdo.
            page.Header().ShowOnce().Element(h => Cabecalho(h, d));
            page.Content().PaddingHorizontal(36).PaddingTop(22).PaddingBottom(10).Column(col =>
            {
                col.Spacing(22);
                // Blocos curtos não se partem entre páginas (ShowEntire).
                col.Item().ShowEntire().Element(e => Herois(e, d));
                col.Item().ShowEntire().Element(e => Acerto(e, d));
                if (!string.IsNullOrWhiteSpace(d.ResumoIa)) col.Item().ShowEntire().Element(e => BlocoIa(e, d.ResumoIa));
                col.Item().ShowEntire().Element(e => Pessoas(e, d));
                if (d.PorCategoria.Count > 0) col.Item().ShowEntire().Element(e => Categorias(e, d));
                if (d.Reservas.Count > 0 || d.Orcamento != null) col.Item().ShowEntire().Element(e => Planejamento(e, d));
                if (d.Gastos.Count > 0) col.Item().Element(e => Despesas(e, d));
                if (d.Acertos.Count > 0) col.Item().Element(e => Acertos(e, d));
            });
            page.Footer().PaddingHorizontal(36).PaddingBottom(18).Element(f => Rodape(f, d));
        });
    }

    private static void Cabecalho(IContainer c, RelatorioDados d)
    {
        var g = d.Grupo;
        c.Background(Brand.Ink).PaddingHorizontal(36).PaddingVertical(24).Column(col =>
        {
            // Marca: logo + "Panela" + o que é o documento; à direita, o estado.
            col.Item().Row(row =>
            {
                if (Logo != null)
                {
                    row.ConstantItem(38).AlignMiddle().Image(Logo).FitWidth();
                    row.ConstantItem(10);
                }
                row.RelativeItem().AlignMiddle().Column(marca =>
                {
                    marca.Item().Text("Panela").FontSize(15).Bold().FontColor(Brand.OnInk);
                    marca.Item().Text("Relatório da panela").FontSize(8.5f).FontColor(Brand.MutedOnInk);
                });
                var status = g.Finalizado
                    ? $"Encerrada em {(g.FinalizadoEm is DateTime f ? PdfFormat.Date(f) : "-")}"
                    : "Parcial · Panela aberta";
                row.AutoItem().AlignMiddle().Background(g.Finalizado ? "#2b2e27" : "#163a2c")
                    .Border(1).BorderColor(g.Finalizado ? "#3c4036" : Brand.Receber)
                    .PaddingVertical(5).PaddingHorizontal(11)
                    .Text(status).FontSize(8.5f).Bold().FontColor(g.Finalizado ? Brand.OnInk : "#7fc0a3");
            });
            col.Item().PaddingTop(18).LineHorizontal(1).LineColor("#33362f");
            col.Item().PaddingTop(16).Text(g.Nome).FontSize(24).Bold().FontColor(Brand.OnInk);

            var info = new List<string>();
            if (d.Gastos.Count > 0)
            {
                var ini = d.Gastos.Min(e => e.Date);
                var fim = d.Gastos.Max(e => e.Date);
                info.Add(PdfFormat.Date(ini) == PdfFormat.Date(fim)
                    ? PdfFormat.Date(ini)
                    : $"{PdfFormat.Date(ini)} a {PdfFormat.Date(fim)}");
            }
            if (!string.IsNullOrWhiteSpace(d.Local)) info.Add(d.Local!);
            info.Add(d.Pessoas == 1 ? "1 pessoa" : $"{d.Pessoas} pessoas");
            col.Item().PaddingTop(4).Text(string.Join("  ·  ", info)).FontSize(9.5f).FontColor(Brand.MutedOnInk);
        });
    }

    private static void Herois(IContainer c, RelatorioDados d)
    {
        c.Row(row =>
        {
            row.Spacing(10);
            row.RelativeItem(4).Element(e => Heroi(e, "GASTO TOTAL", PdfFormat.Money(d.Total),
                d.Gastos.Count == 1 ? "1 despesa" : $"{d.Gastos.Count} despesas", destaque: true));
            row.RelativeItem(3).Element(e => Heroi(e, "MÉDIA POR PESSOA", PdfFormat.Money(d.Total / d.Pessoas),
                "Quanto cada um gastaria dividindo igual"));
            if (d.Orcamento is decimal o)
            {
                var pct = (int)Math.Round(d.Total / o * 100);
                var estourou = d.Total > o;
                row.RelativeItem(3).Element(e => Heroi(e, "DO ORÇAMENTO", $"{pct}%",
                    $"{PdfFormat.Money(d.Total)} de {PdfFormat.Money(o)}", alerta: estourou));
            }
        });
    }

    private static void Heroi(IContainer c, string rotulo, string valor, string sub, bool destaque = false, bool alerta = false)
    {
        c.Background(destaque ? Brand.Ink : Brand.Paper).Border(1).BorderColor(destaque ? Brand.Ink : Brand.Line)
            .Padding(14).Column(col =>
            {
                col.Item().Text(rotulo).FontSize(7.5f).Bold().LetterSpacing(0.06f)
                    .FontColor(destaque ? Brand.MutedOnInk : Brand.TextMuted);
                col.Item().PaddingTop(4).Text(valor).FontSize(destaque ? 22 : 17).Bold()
                    .FontColor(destaque ? Brand.OnInk : alerta ? Brand.Pagar : Brand.Text);
                col.Item().PaddingTop(2).Text(sub).FontSize(8.5f)
                    .FontColor(destaque ? Brand.MutedOnInk : alerta ? Brand.Pagar : Brand.TextMuted);
            });
    }

    private static void Secao(IContainer c, string titulo, string? sub, Action<IContainer> corpo)
    {
        c.Column(col =>
        {
            // Filete verde marca o início de cada seção.
            col.Item().Row(row =>
            {
                row.ConstantItem(3).Background(Brand.Receber);
                row.ConstantItem(9);
                row.RelativeItem().Column(t =>
                {
                    t.Item().Text(titulo).FontSize(13).Bold().FontColor(Brand.Text);
                    if (sub != null) t.Item().PaddingTop(1).Text(sub).FontSize(9).FontColor(Brand.TextMuted);
                });
            });
            col.Item().PaddingTop(11).Element(corpo);
        });
    }

    private static void Acerto(IContainer c, RelatorioDados d)
    {
        var ts = d.Transferencias;
        Secao(c, "Como fechar a conta",
            ts.Count == 0 ? null : ts.Count == 1
                ? "Uma transferência deixa todo mundo quite."
                : $"{ts.Count} transferências deixam todo mundo quite (o mínimo para zerar a panela).",
            body =>
            {
                if (ts.Count == 0)
                {
                    body.Background(Brand.ReceberBg).Padding(14)
                        .Text("Ninguém deve ninguém. A panela está quite.").FontSize(11).Bold().FontColor(Brand.Receber);
                    return;
                }
                body.Column(col =>
                {
                    col.Spacing(6);
                    foreach (var t in ts)
                    {
                        var pix = d.ChavesPix.GetValueOrDefault(t.CredorId);
                        col.Item().Border(1).BorderColor(Brand.Line).Background(Brand.Paper).Padding(12).Row(row =>
                        {
                            row.RelativeItem().Column(inner =>
                            {
                                inner.Item().Text(x =>
                                {
                                    x.Span(t.DevedorNome).Bold();
                                    x.Span("  paga para  ").FontColor(Brand.TextMuted).FontSize(9);
                                    x.Span(t.CredorNome).Bold();
                                });
                                if (!string.IsNullOrWhiteSpace(pix))
                                    inner.Item().PaddingTop(2).Text($"Chave Pix de {t.CredorNome}: {pix}").FontSize(8.5f).FontColor(Brand.TextBody);
                            });
                            row.AutoItem().AlignMiddle().Text(PdfFormat.Money(t.Valor)).FontSize(13).Bold().FontColor(Brand.Text);
                        });
                    }
                });
            });
    }

    private static void BlocoIa(IContainer c, string texto)
    {
        c.Background(Brand.IaBg).BorderLeft(3).BorderColor(Brand.Ia).Padding(14).Column(col =>
        {
            col.Item().Text("Em poucas palavras").FontSize(10).Bold().FontColor(Brand.Ia);
            col.Item().PaddingTop(4).Text(texto).FontSize(10).FontColor(Brand.Text).LineHeight(1.4f);
            col.Item().PaddingTop(6).Text("Texto gerado por IA. Os valores exatos estão nas tabelas deste relatório.")
                .FontSize(7.5f).FontColor(Brand.TextMuted);
        });
    }

    private static void Pessoas(IContainer c, RelatorioDados d)
    {
        Secao(c, "Quem pagou e quem consumiu",
            "Pagou: o que saiu do bolso. Parte: a cota nas despesas. Saldo: pagou menos a parte, já contando acertos.",
            body => body.Table(table =>
            {
                table.ColumnsDefinition(cols =>
                {
                    cols.RelativeColumn(4);
                    cols.RelativeColumn(2);
                    cols.RelativeColumn(2);
                    cols.RelativeColumn(3);
                });
                table.Header(h =>
                {
                    Cabeca(h.Cell(), "Pessoa");
                    Cabeca(h.Cell(), "Pagou", direita: true);
                    Cabeca(h.Cell(), "Parte", direita: true);
                    Cabeca(h.Cell(), "Saldo", direita: true);
                });
                for (var i = 0; i < d.Membros.Count; i++)
                {
                    var m = d.Membros[i];
                    var listra = i % 2 == 1;
                    Celula(table.Cell(), listra).Text(m.Nome).SemiBold();
                    Celula(table.Cell(), listra).AlignRight().Text(PdfFormat.Money(m.Pagou));
                    Celula(table.Cell(), listra).AlignRight().Text(PdfFormat.Money(m.Parte));
                    Celula(table.Cell(), listra).AlignRight().Text(t =>
                    {
                        if (m.Saldo == 0)
                        {
                            t.Span("Quite").FontColor(Brand.TextMuted);
                            return;
                        }
                        t.Span(PdfFormat.Signed(m.Saldo)).Bold().FontColor(m.Saldo > 0 ? Brand.Receber : Brand.Pagar);
                        t.Span(m.Saldo > 0 ? "  A receber" : "  A pagar").FontSize(8).FontColor(Brand.TextMuted);
                    });
                }
            }));
    }

    private static void Categorias(IContainer c, RelatorioDados d)
    {
        var max = d.PorCategoria.Max(x => x.Valor);
        Secao(c, "Para onde foi o dinheiro", null, body => body.Column(col =>
        {
            col.Spacing(7);
            foreach (var (cat, valor) in d.PorCategoria)
            {
                var pct = d.Total > 0 ? (int)Math.Round(valor / d.Total * 100) : 0;
                col.Item().Row(row =>
                {
                    row.ConstantItem(90).Text(PdfFormat.Categoria(cat)).FontColor(Brand.TextBody);
                    row.RelativeItem().AlignMiddle().Element(e => Barra(e, max > 0 ? (float)(valor / max) : 0, Brand.Bar));
                    row.ConstantItem(10);
                    row.ConstantItem(78).AlignRight().Text(PdfFormat.Money(valor)).Bold();
                    row.ConstantItem(38).AlignRight().Text($"{pct}%").FontColor(Brand.TextMuted);
                });
            }
        }));
    }

    private static void Planejamento(IContainer c, RelatorioDados d)
    {
        Secao(c, "Planejado e realizado",
            d.Orcamento is decimal o
                ? $"Orçamento de {PdfFormat.Money(o)}; gasto {PdfFormat.Money(d.Total)} ({(d.Total > o ? "acima" : "dentro")} do previsto)."
                : null,
            body => body.Column(col =>
            {
                col.Spacing(8);
                foreach (var (item, realizado) in d.Reservas)
                {
                    var previsto = item.ValorPrevisto;
                    var estourou = previsto > 0 && realizado > previsto;
                    col.Item().Row(row =>
                    {
                        row.RelativeItem(4).Column(inner =>
                        {
                            inner.Item().Text(item.Descricao).Bold();
                            inner.Item().PaddingTop(3).Element(e => Barra(e,
                                previsto > 0 ? (float)Math.Min(realizado / previsto, 1) : 0,
                                estourou ? Brand.Pagar : Brand.Bar));
                        });
                        row.ConstantItem(14);
                        row.RelativeItem(2).AlignRight().AlignMiddle().Text(t =>
                        {
                            t.Span(PdfFormat.Money(realizado)).Bold().FontColor(estourou ? Brand.Pagar : Brand.Text);
                            t.Span($" de {PdfFormat.Money(previsto)}").FontSize(9).FontColor(Brand.TextMuted);
                        });
                    });
                }
                if (d.Reservas.Count > 0)
                {
                    var semReserva = d.Gastos.Where(e => e.ItemPlanejadoId == null).Sum(e => e.Amount);
                    if (semReserva > 0)
                        col.Item().Text($"{PdfFormat.Money(semReserva)} foram gastos sem descontar de uma reserva.")
                            .FontSize(8.5f).FontColor(Brand.TextMuted);
                }
            }));
    }

    private static void Despesas(IContainer c, RelatorioDados d)
    {
        Secao(c, "Despesas", "Em ordem de data. Divisão: quantas pessoas entraram na conta.", body => body.Table(table =>
        {
            table.ColumnsDefinition(cols =>
            {
                cols.ConstantColumn(48);
                cols.RelativeColumn(5);
                cols.RelativeColumn(2);
                cols.RelativeColumn(3);
                cols.RelativeColumn(2);
                cols.RelativeColumn(2);
            });
            table.Header(h =>
            {
                Cabeca(h.Cell(), "Data");
                Cabeca(h.Cell(), "Descrição");
                Cabeca(h.Cell(), "Categoria");
                Cabeca(h.Cell(), "Pago por");
                Cabeca(h.Cell(), "Divisão", direita: true);
                Cabeca(h.Cell(), "Valor", direita: true);
            });
            for (var i = 0; i < d.Gastos.Count; i++)
            {
                var e = d.Gastos[i];
                var listra = i % 2 == 1;
                var n = e.Splits.Count(s => s.ShareValue > 0);
                Celula(table.Cell(), listra).Text(PdfFormat.ShortDate(e.Date)).FontColor(Brand.TextMuted);
                Celula(table.Cell(), listra).Text(e.Descricao);
                Celula(table.Cell(), listra).Text(PdfFormat.Categoria(d.Categorias[e.Id])).FontColor(Brand.TextBody);
                Celula(table.Cell(), listra).Text(e.PagadorNome).FontColor(Brand.TextBody);
                Celula(table.Cell(), listra).AlignRight().Text(n <= 1 ? "Individual" : $"{n} pessoas").FontColor(Brand.TextMuted);
                Celula(table.Cell(), listra).AlignRight().Text(PdfFormat.Money(e.Amount)).Bold();
            }
        }));
    }

    private static void Acertos(IContainer c, RelatorioDados d)
    {
        Secao(c, "Acertos já registrados", "Pagamentos entre pessoas: contam no saldo, não no gasto.", body => body.Column(col =>
        {
            col.Spacing(4);
            foreach (var e in d.Acertos)
            {
                col.Item().Row(row =>
                {
                    row.ConstantItem(48).Text(PdfFormat.ShortDate(e.Date)).FontColor(Brand.TextMuted);
                    // A fonte do PDF não tem a seta "→" da descrição do acerto.
                    var para = e.Descricao.Contains('→') ? e.Descricao[(e.Descricao.IndexOf('→') + 1)..].Trim() : null;
                    row.RelativeItem().Text(para != null ? $"{e.PagadorNome} pagou {para} via Pix" : $"{e.PagadorNome}: {e.Descricao}").FontColor(Brand.TextBody);
                    row.AutoItem().Text(PdfFormat.Money(e.Amount)).Bold();
                });
            }
        }));
    }

    private static void Rodape(IContainer c, RelatorioDados d)
    {
        c.BorderTop(1).BorderColor(Brand.Line).PaddingTop(8).Row(row =>
        {
            if (Logo != null)
            {
                row.ConstantItem(16).AlignMiddle().Image(Logo).FitWidth();
                row.ConstantItem(6);
            }
            row.RelativeItem().AlignMiddle().Text(t =>
            {
                t.Span("Panela").Bold().FontSize(8.5f).FontColor(Brand.Receber);
                t.Span($"  ·  Gerado em {PdfFormat.Date(d.GeradoEm)} às {PdfFormat.Local(d.GeradoEm):HH:mm}").FontSize(8.5f).FontColor(Brand.TextMuted);
            });
            row.AutoItem().AlignMiddle().Text(x =>
            {
                x.Span("Página ").FontSize(8.5f).FontColor(Brand.TextMuted);
                x.CurrentPageNumber().FontSize(8.5f).FontColor(Brand.TextMuted);
                x.Span(" de ").FontSize(8.5f).FontColor(Brand.TextMuted);
                x.TotalPages().FontSize(8.5f).FontColor(Brand.TextMuted);
            });
        });
    }

    private static void Barra(IContainer c, float fracao, string cor)
    {
        c.Height(7).Background(Brand.SurfaceAlt).Row(r =>
        {
            var f = Math.Clamp(fracao, 0f, 1f);
            if (f > 0) r.RelativeItem(f).Background(cor);
            if (f < 1) r.RelativeItem(1 - f);
        });
    }

    // A borda vem antes do alinhamento: alinhar primeiro encolhia a célula e a
    // linha do cabeçalho ficava só embaixo do texto.
    private static void Cabeca(IContainer c, string texto, bool direita = false)
    {
        var cel = c.Background(Brand.SurfaceAlt).PaddingVertical(6).PaddingHorizontal(6);
        (direita ? cel.AlignRight() : cel).Text(texto.ToUpperInvariant()).FontSize(7.5f).Bold().LetterSpacing(0.06f).FontColor(Brand.TextBody);
    }

    /// <summary>Célula de tabela; com <paramref name="listra"/> pinta a linha alternada.</summary>
    private static IContainer Celula(IContainer c, bool listra = false) =>
        c.Background(listra ? Brand.Paper : Brand.Surface).BorderBottom(1).BorderColor(Brand.Line)
            .PaddingVertical(7).PaddingHorizontal(6);
}
