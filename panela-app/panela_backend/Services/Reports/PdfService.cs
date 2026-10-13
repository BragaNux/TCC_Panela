using System.Globalization;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Ai;
using Panela.Api.Services.Shared;

namespace Panela.Api.Services.Reports;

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
        var grupo = await _db.Groups
            .Include(g => g.Creator)
            .Include(g => g.Members.Where(m => m.Status == MemberStatus.Active))
            .ThenInclude(m => m.User)
            .Include(g => g.Expenses)
            .ThenInclude(e => e.Payer)
            .Include(g => g.Expenses)
            .ThenInclude(e => e.Splits)
            .ThenInclude(s => s.Member)
            .FirstOrDefaultAsync(g => g.Id == groupId);

        if (grupo == null)
            throw new Exception("Grupo não encontrado");

        var resumoFinanceiro = await _calculationService.ObterResumoFinanceiroAsync(groupId);

        string aiSummary;
        try { aiSummary = PdfFormat.SanitizeAiText(await _aiService.SummarizeGroupAsync(groupId)); }
        catch { aiSummary = string.Empty; }

        var document = CreateGroupReportDocument(grupo, resumoFinanceiro, aiSummary);
        return document.GeneratePdf();
    }

    private IDocument CreateGroupReportDocument(Group grupo, ResumoFinanceiroDto resumo, string aiSummary)
    {
        var totalGasto = grupo.Expenses?.Sum(e => e.Amount) ?? 0;
        var numMembros = grupo.Members?.Count ?? 1;
        var numDespesas = grupo.Expenses?.Count ?? 0;
        var mediaPorPessoa = numMembros > 0 ? totalGasto / numMembros : 0;

        return Document.Create(container =>
        {
            container.Page(page =>
            {
                page.Size(PageSizes.A4);
                page.Margin(32);
                page.PageColor(Brand.White);
                page.DefaultTextStyle(x => x.FontSize(10.5f).FontColor(Brand.TextPrimary));

                page.Header().Element(header => header.GroupHeader(grupo));

                page.Content().PaddingTop(20).Column(column =>
                {
                    column.Spacing(20);

                    column.Item().Element(e => e.HeroStrip(totalGasto, numMembros, numDespesas, mediaPorPessoa));

                    if (!string.IsNullOrWhiteSpace(aiSummary))
                        column.Item().Element(e => e.AiSummaryBubble(aiSummary));

                    if (grupo.Expenses?.Any() == true)
                    {
                        column.Item().Column(col =>
                        {
                            col.Item().SectionTitle("Quem Gastou Mais");
                            col.Item().PaddingTop(10).Element(e => e.SpendingBarChart(grupo));
                        });
                    }

                    column.Item().Column(col =>
                    {
                        col.Item().SectionTitle("Informações do Grupo");
                        col.Item().PaddingTop(8).GroupInfo(grupo);
                    });

                    column.Item().Column(col =>
                    {
                        col.Item().SectionTitle("Membros e Saldos");
                        col.Item().PaddingTop(8).MembersList(grupo, resumo);
                    });

                    if (grupo.Expenses?.Any() == true)
                    {
                        column.Item().Column(col =>
                        {
                            col.Item().SectionTitle("Despesas Registradas");
                            col.Item().PaddingTop(8).ExpensesTable(grupo.Expenses);
                        });
                    }

                    if (resumo.TransacoesSimplificadas?.Any() == true)
                    {
                        column.Item().Column(col =>
                        {
                            col.Item().SectionTitle("Como Acertar as Contas");
                            col.Item().PaddingTop(12).Element(e => e.TransactionsTimeline(resumo.TransacoesSimplificadas));
                        });
                    }
                });

                page.Footer().Element(footer => footer.ReportFooter());
            });
        });
    }
}

/// Paleta de cores e tipografia padronizadas usadas em todos os relatórios PDF do Panela.
public static class Brand
{
    public const string Primary = "#059669";
    public const string PrimaryDark = "#047857";
    public const string PrimarySoft = "#ecfdf5";
    public const string PrimaryBorder = "#a7f3d0";

    public const string Ink = "#0f172a";
    public const string InkSoft = "#1e293b";

    public const string Blue = "#3b82f6";
    public const string Purple = "#7c3aed";
    public const string Amber = "#d97706";
    public const string Danger = "#dc2626";

    public const string TextPrimary = "#111827";
    public const string TextSecondary = "#4b5563";
    public const string TextMuted = "#9ca3af";
    public const string TextMutedDark = "#94a3b8";

    public const string Surface = "#f9fafb";
    public const string SurfaceAlt = "#f3f4f6";
    public const string Border = "#e5e7eb";
    public const string White = "#ffffff";
}

/// Formatação independente de culture do SO (containers Linux nem sempre têm dados de cultura pt-BR instalados,
/// o que faz decimal.ToString("C") cair no símbolo genérico "¤" em vez de "R$").
public static class PdfFormat
{
    public static string Money(decimal value)
    {
        var sign = value < 0 ? "-" : "";
        return $"{sign}R$ {Math.Abs(value).ToString("N2", CultureInfo.InvariantCulture)}";
    }

    private static readonly System.Text.RegularExpressions.Regex SurrogatePairs =
        new(@"\p{Cs}", System.Text.RegularExpressions.RegexOptions.Compiled);
    private static readonly System.Text.RegularExpressions.Regex MarkdownMarkers =
        new(@"^#+\s*|\*\*|__|^[-*]\s+", System.Text.RegularExpressions.RegexOptions.Compiled | System.Text.RegularExpressions.RegexOptions.Multiline);

    public static string SanitizeAiText(string text)
    {
        if (string.IsNullOrWhiteSpace(text)) return text;
        var noEmoji = SurrogatePairs.Replace(text, string.Empty);
        var noMarkdown = MarkdownMarkers.Replace(noEmoji, string.Empty);
        return noMarkdown.Trim();
    }
}

public static class GroupReportExtensions
{
    public static void GroupHeader(this IContainer container, Group grupo)
    {
        container.Column(outer =>
        {
            outer.Item().Background(Brand.Ink).Padding(22).Row(row =>
            {
                row.AutoItem().Width(46).Height(46).Background(Brand.Primary).AlignCenter().AlignMiddle()
                    .Text("P").FontSize(22).Bold().FontColor(Brand.White);

                row.ConstantItem(14);

                row.RelativeItem().Column(col =>
                {
                    col.Item().Text("RELATÓRIO DE RATEIO · PANELA").FontSize(8.5f).Bold().FontColor(Brand.Primary);
                    col.Item().PaddingTop(3).Text(grupo.Nome).FontSize(20).Bold().FontColor(Brand.White);
                    col.Item().PaddingTop(2).Text($"Código #{grupo.Id.ToString().Substring(0, 8).ToUpper()}").FontSize(8.5f).FontColor(Brand.TextMutedDark);
                });

                row.AutoItem().Column(col =>
                {
                    col.Item().AlignRight().Element(e => e.StatusPill(grupo.Finalizado));
                    col.Item().AlignRight().PaddingTop(8).Text($"{DateTime.Now:dd/MM/yyyy}").FontSize(11).Bold().FontColor(Brand.White);
                    col.Item().AlignRight().Text($"{DateTime.Now:HH:mm}").FontSize(8.5f).FontColor(Brand.TextMutedDark);
                });
            });

            outer.Item().Height(4).Background(Brand.Primary);
        });
    }

    public static void StatusPill(this IContainer container, bool finalizado)
    {
        var label = finalizado ? "FINALIZADO" : "ATIVO";
        container.Background(Brand.White).Padding(4).PaddingHorizontal(9)
            .Text(label).FontSize(8.5f).Bold().FontColor(finalizado ? Brand.TextSecondary : Brand.Primary);
    }

    public static void ReportFooter(this IContainer container)
    {
        container.Column(col =>
        {
            col.Item().Height(2).Background(Brand.Primary);
            col.Item().PaddingTop(8).Row(row =>
            {
                row.RelativeItem().Text(t =>
                {
                    t.Span("PANELA").FontSize(9).Bold().FontColor(Brand.Primary);
                    t.Span("  ·  App de Rateio de Despesas").FontSize(9).FontColor(Brand.TextMuted);
                });
                row.AutoItem().Text(x =>
                {
                    x.Span("Página ").FontSize(9).FontColor(Brand.TextMuted);
                    x.CurrentPageNumber().FontSize(9).FontColor(Brand.TextMuted);
                    x.Span(" de ").FontSize(9).FontColor(Brand.TextMuted);
                    x.TotalPages().FontSize(9).FontColor(Brand.TextMuted);
                });
            });
        });
    }

    public static void HeroStrip(this IContainer container, decimal totalGasto, int numMembros, int numDespesas, decimal mediaPorPessoa)
    {
        container.Background(Brand.PrimarySoft).Padding(18).Row(row =>
        {
            row.RelativeItem(2).Column(col =>
            {
                col.Item().Text("TOTAL MOVIMENTADO NO GRUPO").FontSize(8.5f).Bold().FontColor(Brand.PrimaryDark);
                col.Item().PaddingTop(3).Text(PdfFormat.Money(totalGasto)).FontSize(27).Bold().FontColor(Brand.PrimaryDark);
            });

            row.ConstantItem(1).Height(48).Background(Brand.PrimaryBorder);
            row.ConstantItem(18);

            row.RelativeItem(1).Element(e => e.HeroMetric("MEMBROS", numMembros.ToString()));
            row.RelativeItem(1).Element(e => e.HeroMetric("DESPESAS", numDespesas.ToString()));
            row.RelativeItem(1).Element(e => e.HeroMetric("MÉDIA/PESSOA", PdfFormat.Money(mediaPorPessoa)));
        });
    }

    public static void HeroMetric(this IContainer container, string label, string value)
    {
        container.Column(col =>
        {
            col.Item().AlignCenter().Text(value).FontSize(15).Bold().FontColor(Brand.TextPrimary);
            col.Item().AlignCenter().PaddingTop(3).Text(label).FontSize(7.5f).Bold().FontColor(Brand.TextMuted);
        });
    }

    public static void AiSummaryBubble(this IContainer container, string content)
    {
        container.Row(row =>
        {
            row.AutoItem().Width(34).Height(34).Background(Brand.Purple).AlignCenter().AlignMiddle()
                .Text("IA").FontSize(11).Bold().FontColor(Brand.White);

            row.ConstantItem(10);

            row.RelativeItem().Background(Brand.Surface).BorderLeft(3).BorderColor(Brand.Purple).Padding(14).Column(col =>
            {
                col.Item().Text("Resumo Inteligente").FontSize(10.5f).Bold().FontColor(Brand.Purple);
                col.Item().PaddingTop(5).Text(content).FontSize(10.5f).FontColor(Brand.TextPrimary).LineHeight(1.4f).Italic();
            });
        });
    }

    public static void SectionTitle(this IContainer container, string title)
    {
        container
            .BorderBottom(2).BorderColor(Brand.Primary)
            .PaddingBottom(4)
            .Text(title).FontSize(13).Bold().FontColor(Brand.TextPrimary);
    }

    public static void SpendingBarChart(this IContainer container, Group grupo)
    {
        var totals = (grupo.Members ?? new List<Member>())
            .Select(m => new
            {
                Nome = m.User?.Nome ?? "Não informado",
                Total = grupo.Expenses?.Where(e => e.PayerId == m.UserId).Sum(e => e.Amount) ?? 0
            })
            .OrderByDescending(x => x.Total)
            .ToList();

        var max = totals.Count > 0 ? totals.Max(x => x.Total) : 0;
        const float maxBarWidth = 270f;

        container.Column(col =>
        {
            col.Spacing(10);
            foreach (var t in totals)
            {
                var barWidth = max > 0 ? Math.Max((float)(t.Total / max) * maxBarWidth, 4f) : 4f;

                col.Item().Row(row =>
                {
                    row.ConstantItem(95).Text(t.Nome).FontSize(9.5f).FontColor(Brand.TextSecondary);

                    row.RelativeItem().Height(14).Background(Brand.SurfaceAlt).Row(barRow =>
                    {
                        barRow.ConstantItem(barWidth).Height(14).Background(Brand.Primary);
                        barRow.RelativeItem();
                    });

                    row.ConstantItem(10);
                    row.ConstantItem(70).AlignRight().Text(PdfFormat.Money(t.Total)).FontSize(9.5f).Bold().FontColor(Brand.TextPrimary);
                });
            }
        });
    }

    public static void GroupInfo(this IContainer container, Group grupo)
    {
        container.Background(Brand.Surface).Padding(2).Table(table =>
        {
            table.ColumnsDefinition(columns =>
            {
                columns.ConstantColumn(140);
                columns.RelativeColumn();
            });

            void AddRow(string label, string value)
            {
                table.Cell().Element(LabelStyle).Text(label).FontSize(10).SemiBold().FontColor(Brand.TextSecondary);
                table.Cell().Element(ValueStyle).Text(value).FontSize(10).FontColor(Brand.TextPrimary);
            }

            AddRow("Nome do Grupo:", grupo.Nome);
            AddRow("Status:", grupo.Finalizado ? "Finalizado" : "Ativo");
            AddRow("Criado por:", grupo.Creator?.Nome ?? "Não informado");
            AddRow("Data de Criação:", grupo.CriadoEm.ToString("dd/MM/yyyy"));
            if (!string.IsNullOrWhiteSpace(grupo.Descricao))
                AddRow("Descrição:", grupo.Descricao);
            if (grupo.Finalizado && grupo.FinalizadoEm.HasValue)
                AddRow("Finalizado em:", grupo.FinalizadoEm.Value.ToString("dd/MM/yyyy"));
        });

        static IContainer LabelStyle(IContainer c) => c.Padding(8).BorderBottom(1).BorderColor(Brand.Border);
        static IContainer ValueStyle(IContainer c) => c.Padding(8).BorderBottom(1).BorderColor(Brand.Border);
    }

    public static void MembersList(this IContainer container, Group grupo, ResumoFinanceiroDto resumoFinanceiro)
    {
        container.Table(table =>
        {
            table.ColumnsDefinition(columns =>
            {
                columns.RelativeColumn(3);
                columns.RelativeColumn(2);
                columns.RelativeColumn(2);
                columns.RelativeColumn(2);
            });

            table.Header(header =>
            {
                header.Cell().Element(HeaderStyle).Text("Membro").FontSize(9.5f).Bold().FontColor(Brand.White);
                header.Cell().Element(HeaderStyle).Text("Função").FontSize(9.5f).Bold().FontColor(Brand.White);
                header.Cell().Element(HeaderStyle).Text("Total Pago").FontSize(9.5f).Bold().FontColor(Brand.White);
                header.Cell().Element(HeaderStyle).Text("Saldo").FontSize(9.5f).Bold().FontColor(Brand.White);

                static IContainer HeaderStyle(IContainer c) =>
                    c.Padding(8).Background(Brand.Ink);
            });

            bool alt = false;
            foreach (var membro in grupo.Members ?? new List<Member>())
            {
                var saldo = resumoFinanceiro.Saldos.TryGetValue(membro.UserId, out var s) ? s.Saldo : 0;
                var totalPago = grupo.Expenses?.Where(e => e.PayerId == membro.UserId).Sum(e => e.Amount) ?? 0;
                var bgColor = alt ? Brand.SurfaceAlt : Brand.White;
                alt = !alt;

                table.Cell().Background(bgColor).Padding(8).Row(r =>
                {
                    r.AutoItem().Width(8).Height(8).Background(saldo >= 0 ? Brand.Primary : Brand.Danger);
                    r.ConstantItem(6);
                    r.RelativeItem().Text(membro.User?.Nome ?? "Não informado").FontSize(10).FontColor(Brand.TextPrimary);
                });
                table.Cell().Background(bgColor).Padding(8).Text(membro.UserId == grupo.CreatorId ? "Admin" : "Membro").FontSize(10).FontColor(Brand.TextSecondary);
                table.Cell().Background(bgColor).Padding(8).Text(PdfFormat.Money(totalPago)).FontSize(10).FontColor(Brand.TextPrimary);
                table.Cell().Background(bgColor).Padding(8).Text(t =>
                {
                    var cor = saldo >= 0 ? Brand.Primary : Brand.Danger;
                    t.Span($"{(saldo >= 0 ? "+" : "")}{PdfFormat.Money(saldo)}").FontSize(10).FontColor(cor).Bold();
                });
            }
        });
    }

    public static void ExpensesTable(this IContainer container, ICollection<Expense> expenses)
    {
        container.Table(table =>
        {
            table.ColumnsDefinition(columns =>
            {
                columns.RelativeColumn(3);
                columns.RelativeColumn(2);
                columns.RelativeColumn(2);
                columns.RelativeColumn(2);
            });

            table.Header(header =>
            {
                header.Cell().Element(HeaderStyle).Text("Descrição").FontSize(9.5f).Bold().FontColor(Brand.White);
                header.Cell().Element(HeaderStyle).Text("Valor").FontSize(9.5f).Bold().FontColor(Brand.White);
                header.Cell().Element(HeaderStyle).Text("Pago por").FontSize(9.5f).Bold().FontColor(Brand.White);
                header.Cell().Element(HeaderStyle).Text("Data").FontSize(9.5f).Bold().FontColor(Brand.White);

                static IContainer HeaderStyle(IContainer c) =>
                    c.Padding(8).Background(Brand.Ink);
            });

            bool alt = false;
            foreach (var despesa in expenses.OrderByDescending(e => e.Date))
            {
                var bg = alt ? Brand.SurfaceAlt : Brand.White;
                alt = !alt;

                table.Cell().Background(bg).Padding(8).Text(despesa.Descricao).FontSize(10).FontColor(Brand.TextPrimary);
                table.Cell().Background(bg).Padding(8).Text(t =>
                    t.Span(PdfFormat.Money(despesa.Amount)).FontSize(10).FontColor(Brand.PrimaryDark).Bold());
                table.Cell().Background(bg).Padding(8).Text(despesa.PagadorNome).FontSize(10).FontColor(Brand.TextSecondary);
                table.Cell().Background(bg).Padding(8).Text(despesa.Date.ToString("dd/MM/yyyy")).FontSize(10).FontColor(Brand.TextSecondary);
            }
        });
    }

    public static void TransactionsTimeline(this IContainer container, List<TransacaoSimplificadaDto> transactions)
    {
        container.Column(column =>
        {
            for (int i = 0; i < transactions.Count; i++)
            {
                var t = transactions[i];
                var isLast = i == transactions.Count - 1;

                column.Item().Row(row =>
                {
                    row.ConstantItem(30).Column(badgeCol =>
                    {
                        badgeCol.Item().Width(24).Height(24).Background(Brand.Primary).AlignCenter().AlignMiddle()
                            .Text((i + 1).ToString()).FontSize(10.5f).Bold().FontColor(Brand.White);

                        if (!isLast)
                        {
                            badgeCol.Item().Height(18).Row(lineRow =>
                            {
                                lineRow.RelativeItem();
                                lineRow.ConstantItem(2).Height(18).Background(Brand.Border);
                                lineRow.RelativeItem();
                            });
                        }
                    });

                    row.ConstantItem(10);

                    row.RelativeItem().PaddingBottom(isLast ? 0 : 10).Background(Brand.Surface).Padding(12).Row(inner =>
                    {
                        inner.RelativeItem().Text(t2 =>
                        {
                            t2.Span(t.DevedorNome).FontSize(11).Bold().FontColor(Brand.TextPrimary);
                            t2.Span("  paga  ").FontSize(9).FontColor(Brand.TextMuted);
                            t2.Span(t.CredorNome).FontSize(11).Bold().FontColor(Brand.TextPrimary);
                        });

                        inner.AutoItem().AlignMiddle().Text(PdfFormat.Money(t.Valor)).FontSize(13).Bold().FontColor(Brand.Primary);
                    });
                });
            }
        });
    }
}
