using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Shared;

namespace Panela.Api.Services.Ai;

public class AiService
{
    private readonly CalculationService _calc;
    private readonly HttpClient _http;
    private readonly AppDbContext _db;
    private readonly string _apiKey;

    public AiService(CalculationService calc, HttpClient http, AppDbContext db)
    {
        _calc = calc;
        _http = http;
        _db = db;
        _apiKey = Environment.GetEnvironmentVariable("ANTHROPIC_API_KEY") ?? string.Empty;
    }

    public async Task<string> SummarizeGroupAsync(Guid groupId, string? model = null)
    {
        var grupo = await _db.Groups.FirstOrDefaultAsync(g => g.Id == groupId);
        var resumo = await _calc.ObterResumoFinanceiroAsync(groupId);
        var positivos = resumo.Saldos.Values.Where(s => s.Saldo > 0).OrderByDescending(s => s.Saldo).Take(3).ToList();
        var negativos = resumo.Saldos.Values.Where(s => s.Saldo < 0).OrderBy(s => s.Saldo).Take(3).ToList();

        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            var topReceber = string.Join(", ", positivos.Select(p => $"{p.UserNome} +R${p.Saldo:0.00}"));
            var topPagar = string.Join(", ", negativos.Select(n => $"{n.UserNome} -R${Math.Abs(n.Saldo):0.00}"));
            if (positivos.Count == 0 && negativos.Count == 0)
                return "Sem movimentações: ninguém deve pagar ou receber.";
            return $"Resumo: {(positivos.Count > 0 ? "Receber → " + topReceber + ". " : "")}{(negativos.Count > 0 ? "Pagar → " + topPagar + "." : "")}";
        }

        var sb = new StringBuilder();
        sb.AppendLine("Gere um resumo curto e amigável (1-2 frases em português) do rateio de despesas de um grupo.");
        sb.AppendLine("Foque em quem deve pagar e quem deve receber, usando linguagem informal e clara.");
        if (grupo != null)
        {
            sb.AppendLine($"Grupo: {grupo.Nome}.");
            if (!string.IsNullOrWhiteSpace(grupo.Descricao))
                sb.AppendLine($"Contexto do grupo (descrição definida pelo criador): {grupo.Descricao}");
        }
        foreach (var p in positivos)
            sb.AppendLine($"- {p.UserNome} deve RECEBER R${p.Saldo:0.00}");
        foreach (var n in negativos)
            sb.AppendLine($"- {n.UserNome} deve PAGAR R${Math.Abs(n.Saldo):0.00}");
        sb.AppendLine("Responda em texto corrido, sem markdown (não use **, #, -, listas).");

        return await CallClaudeAsync(sb.ToString(), model ?? "claude-haiku-4-5-20251001", 150);
    }

    public async Task<string> PlanEventAsync(Guid groupId, string descricaoEvento, int? numeroPessoas = null, string? contextoAdicional = null)
    {
        var grupo = await _db.Groups
            .Include(g => g.Members.Where(m => m.Status == MemberStatus.Active))
            .ThenInclude(m => m.User)
            .FirstOrDefaultAsync(g => g.Id == groupId);

        var nomesMembros = grupo?.Members.Select(m => m.User.Nome).Where(n => !string.IsNullOrWhiteSpace(n)).ToList() ?? new List<string>();
        var qtdPessoas = numeroPessoas ?? grupo?.Members.Count ?? 1;
        var nomeGrupo = grupo?.Nome ?? "Grupo";

        List<Expense> despesasExistentes = new();
        decimal totalJaGasto = 0;
        if (grupo != null)
        {
            despesasExistentes = await _db.Expenses
                .Where(e => e.GroupId == groupId)
                .OrderByDescending(e => e.Date)
                .Take(8)
                .ToListAsync();
            totalJaGasto = despesasExistentes.Sum(e => e.Amount);
        }

        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            return $"Para '{descricaoEvento}' com {qtdPessoas} pessoas, planeje com antecedência os itens necessários, distribua tarefas entre os participantes e defina um orçamento coletivo.";
        }

        var sb = new StringBuilder();
        sb.AppendLine("Você é um assistente especialista em planejamento de eventos e divisão de despesas em grupo. Responda SEMPRE em português do Brasil.");
        sb.AppendLine($"O grupo '{nomeGrupo}' está planejando o seguinte evento: {descricaoEvento}");
        sb.AppendLine($"Número de participantes: {qtdPessoas} pessoas.");

        if (!string.IsNullOrWhiteSpace(grupo?.Descricao))
        {
            sb.AppendLine($"Descrição do grupo definida pelo criador (use como contexto real para o plano — pode conter detalhes como objetivo, prazo, local, quantidade de dias, etc.): {grupo!.Descricao}");
        }

        if (nomesMembros.Count > 0)
        {
            sb.AppendLine($"Membros reais do grupo (use estes nomes ao distribuir tarefas): {string.Join(", ", nomesMembros)}.");
        }

        if (despesasExistentes.Count > 0)
        {
            sb.AppendLine();
            sb.AppendLine($"O grupo já possui R${totalJaGasto:0.00} registrados em despesas anteriores, incluindo:");
            foreach (var d in despesasExistentes)
                sb.AppendLine($"- {d.Descricao}: R${d.Amount:0.00} (pago por {d.PagadorNome})");
            sb.AppendLine("Use esse histórico como referência de padrão de gasto do grupo ao estimar o orçamento do novo evento, mas trate o orçamento do evento atual como adicional a esse total.");
        }

        if (!string.IsNullOrWhiteSpace(contextoAdicional))
            sb.AppendLine($"Informações adicionais: {contextoAdicional}");

        sb.AppendLine();
        sb.AppendLine("Monte um plano completo, prático e bem organizado com EXATAMENTE estas seções, usando os títulos abaixo:");
        sb.AppendLine("🛒 LISTA DE COMPRAS — itens com quantidade estimada para o número de pessoas E preço unitário/total estimado em R$ (preços realistas de supermercado brasileiro).");
        sb.AppendLine("💰 ORÇAMENTO — custo total estimado do evento e valor que cada pessoa deve contribuir (total dividido pelo número de participantes).");
        if (nomesMembros.Count > 0)
            sb.AppendLine("📋 DISTRIBUIÇÃO DE TAREFAS — atribua de forma equilibrada cada compra/tarefa a um dos membros reais listados acima, pelo nome.");
        else
            sb.AppendLine("📋 DISTRIBUIÇÃO DE TAREFAS — sugira como dividir as compras e tarefas entre os participantes.");
        sb.AppendLine("💡 DICAS — 2 a 3 dicas práticas e específicas para esse tipo de evento dar certo.");
        sb.AppendLine();
        sb.AppendLine("Seja específico com quantidades e preços (ex: 2,5kg de picanha a R$55/kg = R$137,50). Não invente nomes de pessoas — use somente os nomes reais informados.");
        sb.AppendLine("Use emojis nos títulos das seções para ficar visual, mas seja direto e objetivo no conteúdo.");
        sb.AppendLine("Não use markdown (não use **, #, sublinhados); para listas, comece cada linha com '- '.");

        return await CallClaudeAsync(sb.ToString(), "claude-haiku-4-5-20251001", 1400);
    }

    private async Task<string> CallClaudeAsync(string prompt, string model, int maxTokens)
    {
        var payload = new
        {
            model,
            max_tokens = maxTokens,
            messages = new[]
            {
                new { role = "user", content = prompt }
            }
        };

        var request = new HttpRequestMessage(HttpMethod.Post, "https://api.anthropic.com/v1/messages");
        request.Headers.Add("x-api-key", _apiKey);
        request.Headers.Add("anthropic-version", "2023-06-01");
        request.Content = JsonContent.Create(payload);

        try
        {
            var resp = await _http.SendAsync(request);
            var body = await resp.Content.ReadAsStringAsync();
            if (!resp.IsSuccessStatusCode)
                return $"Erro na chamada da IA: {resp.StatusCode}.";

            using var doc = JsonDocument.Parse(body);
            var txt = doc.RootElement
                .GetProperty("content")[0]
                .GetProperty("text").GetString();
            return txt ?? "";
        }
        catch
        {
            return "Não foi possível gerar a resposta da IA no momento.";
        }
    }
}
