using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.DTOs.Ai;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Groups;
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
        _model = Environment.GetEnvironmentVariable("ANTHROPIC_MODEL") is { Length: > 0 } m ? m : DefaultModel;
    }

    // Modelo mais barato da geração atual; textos curtos não precisam de mais.
    private const string DefaultModel = "claude-haiku-5-5";
    private readonly string _model;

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
        sb.AppendLine("Responda em texto corrido, sem markdown (não use **, #, -, listas) e sem travessão (—): use vírgula, ponto ou dois-pontos.");

        return await CallClaudeAsync(sb.ToString(), model ?? _model, 150);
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
        sb.AppendLine("Você é um assistente especialista em planejamento de eventos e divisão de despesas em grupo. Responda SEMPRE em português do Brasil. Não use travessão (—) no texto; use vírgula, ponto ou dois-pontos.");
        sb.AppendLine($"O grupo '{nomeGrupo}' está planejando o seguinte evento: {descricaoEvento}");
        sb.AppendLine($"Número de participantes: {qtdPessoas} pessoas.");

        if (!string.IsNullOrWhiteSpace(grupo?.Descricao))
        {
            sb.AppendLine($"Descrição do grupo definida pelo criador (use como contexto real para o plano; pode conter detalhes como objetivo, prazo, local, quantidade de dias, etc.): {grupo!.Descricao}");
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
        sb.AppendLine("🛒 LISTA DE COMPRAS: itens com quantidade estimada para o número de pessoas E preço unitário/total estimado em R$ (preços realistas de supermercado brasileiro).");
        sb.AppendLine("💰 ORÇAMENTO: custo total estimado do evento e valor que cada pessoa deve contribuir (total dividido pelo número de participantes).");
        if (nomesMembros.Count > 0)
            sb.AppendLine("📋 DISTRIBUIÇÃO DE TAREFAS: atribua de forma equilibrada cada compra/tarefa a um dos membros reais listados acima, pelo nome.");
        else
            sb.AppendLine("📋 DISTRIBUIÇÃO DE TAREFAS: sugira como dividir as compras e tarefas entre os participantes.");
        sb.AppendLine("💡 DICAS: 2 a 3 dicas práticas e específicas para esse tipo de evento dar certo.");
        sb.AppendLine();
        sb.AppendLine("Seja específico com quantidades e preços (ex: 2,5kg de picanha a R$55/kg = R$137,50). Não invente nomes de pessoas: use somente os nomes reais informados.");
        sb.AppendLine("Use emojis nos títulos das seções para ficar visual, mas seja direto e objetivo no conteúdo.");
        sb.AppendLine("Não use markdown (não use **, #, sublinhados); para listas, comece cada linha com '- '.");

        return await CallClaudeAsync(sb.ToString(), _model, 1400);
    }

    /// <summary>
    /// RF03 — sugestão ESTRUTURADA de itens planejados ("envelopes") para o
    /// planejamento prévio. Diferente de <see cref="PlanEventAsync"/> (texto
    /// livre), aqui o modelo devolve JSON estrito que o cliente pode aceitar
    /// via POST /api/groups/{id}/plan/items/bulk. Nada é gravado aqui.
    /// Sem chave de API, ou se o modelo não devolver JSON válido, cai num
    /// fallback determinístico por número de pessoas (fonte = "fallback").
    /// </summary>
    public async Task<SugestaoItensDto> SuggestPlanItemsAsync(Guid groupId, string descricaoEvento, int? numeroPessoas = null, string? contextoAdicional = null)
    {
        var grupo = await _db.Groups
            .Include(g => g.Members.Where(m => m.Status == MemberStatus.Active))
            .FirstOrDefaultAsync(g => g.Id == groupId);

        var qtdPessoas = Math.Max(1, numeroPessoas ?? grupo?.Members.Count ?? 1);
        var nomeGrupo = grupo?.Nome ?? "Grupo";

        if (string.IsNullOrWhiteSpace(_apiKey))
            return FallbackPlanItems(qtdPessoas);

        var categorias = string.Join(", ", PlanService.CategoriasValidas);
        var sb = new StringBuilder();
        sb.AppendLine("Você é um assistente de planejamento de eventos em grupo no Brasil. Responda em português do Brasil.");
        sb.AppendLine($"O grupo '{nomeGrupo}' está planejando o seguinte evento: {descricaoEvento}");
        sb.AppendLine($"Número de participantes: {qtdPessoas} pessoas.");
        if (!string.IsNullOrWhiteSpace(grupo?.Descricao))
            sb.AppendLine($"Descrição do grupo definida pelo criador (contexto real): {grupo!.Descricao}");
        if (!string.IsNullOrWhiteSpace(contextoAdicional))
            sb.AppendLine($"Informações adicionais: {contextoAdicional}");

        // Sem o teto e o que já foi reservado, a IA sugeria valores muito acima
        // do orçamento definido pelo grupo e repetia envelopes existentes.
        var plano = await _db.PlanosEvento.AsNoTracking().FirstOrDefaultAsync(p => p.GroupId == groupId);
        var reservados = await _db.ItensPlanejados.AsNoTracking()
            .Where(i => i.GroupId == groupId)
            .Select(i => new { i.Descricao, i.ValorPrevisto })
            .ToListAsync();
        var totalReservado = reservados.Sum(i => i.ValorPrevisto);
        if (reservados.Count > 0)
            sb.AppendLine("Itens já reservados (não repita): " +
                string.Join("; ", reservados.Select(i => $"{i.Descricao} R$ {i.ValorPrevisto:0.00}")) + ".");
        if (plano?.OrcamentoTotal is decimal teto && teto > 0)
        {
            var disponivel = Math.Max(0, teto - totalReservado);
            sb.AppendLine($"Orçamento total do grupo: R$ {teto:0.00}. Ainda disponível para novos itens: R$ {disponivel:0.00}. A SOMA dos valorPrevisto sugeridos NÃO pode passar de R$ {disponivel:0.00}; se o valor for apertado, sugira menos itens e mais simples.");
        }
        sb.AppendLine();
        sb.AppendLine("Sugira de 3 a 8 itens de gasto para o orçamento coletivo do evento. \"valorPrevisto\" é o valor TOTAL do item para o grupo inteiro em reais (BRL), nunca preço unitário, por pessoa ou por km, usando preços realistas do mercado brasileiro atual.");
        sb.AppendLine("Responda SOMENTE com JSON válido, sem markdown, sem cercas de código e sem nenhum texto antes ou depois, exatamente neste formato:");
        sb.AppendLine("{\"itens\":[{\"descricao\":\"Carne para o churrasco\",\"categoria\":\"comida\",\"valorPrevisto\":350.00,\"justificativa\":\"~400g por pessoa a R$ 45/kg\"}]}");
        sb.AppendLine($"Regras: \"categoria\" deve ser exatamente uma de: {categorias}. \"valorPrevisto\" é número (ponto decimal, sem símbolo). \"descricao\" tem no máximo 200 caracteres. \"justificativa\" é uma frase curta explicando a estimativa, sem travessão (—).");

        var raw = await TryCallClaudeAsync(sb.ToString(), _model, 1200);
        var itens = raw == null ? null : ParsePlanItems(raw);
        if (itens == null || itens.Count == 0)
            return FallbackPlanItems(qtdPessoas);
        return new SugestaoItensDto(itens, "ia");
    }

    private static List<ItemSugeridoDto>? ParsePlanItems(string raw)
    {
        // Tolera cercas ```json ... ``` ou texto fora do objeto.
        var start = raw.IndexOf('{');
        var end = raw.LastIndexOf('}');
        if (start < 0 || end <= start) return null;
        var json = raw.Substring(start, end - start + 1);

        try
        {
            using var doc = JsonDocument.Parse(json);
            if (!doc.RootElement.TryGetProperty("itens", out var arr) || arr.ValueKind != JsonValueKind.Array)
                return null;

            var lista = new List<ItemSugeridoDto>();
            foreach (var el in arr.EnumerateArray())
            {
                if (el.ValueKind != JsonValueKind.Object) continue;
                var descricao = el.TryGetProperty("descricao", out var d) && d.ValueKind == JsonValueKind.String ? d.GetString()?.Trim() : null;
                if (string.IsNullOrWhiteSpace(descricao)) continue;
                if (descricao.Length > 200) descricao = descricao[..200];

                var categoria = el.TryGetProperty("categoria", out var c) && c.ValueKind == JsonValueKind.String ? (c.GetString() ?? "").Trim().ToLowerInvariant() : "outros";
                if (!PlanService.CategoriasValidas.Contains(categoria)) categoria = "outros";

                decimal valor = 0m;
                if (el.TryGetProperty("valorPrevisto", out var v))
                {
                    if (v.ValueKind == JsonValueKind.Number && v.TryGetDecimal(out var dec)) valor = dec;
                    else if (v.ValueKind == JsonValueKind.String && decimal.TryParse(v.GetString(), System.Globalization.NumberStyles.Any, System.Globalization.CultureInfo.InvariantCulture, out var parsed)) valor = parsed;
                }
                if (valor < 0) valor = 0m;
                valor = Math.Round(valor, 2);

                var just = el.TryGetProperty("justificativa", out var j) && j.ValueKind == JsonValueKind.String ? (j.GetString() ?? "").Trim() : "";

                lista.Add(new ItemSugeridoDto(descricao, categoria, valor, just));
            }
            return lista;
        }
        catch
        {
            return null;
        }
    }

    // Lista determinística por número de pessoas — permite testar o fluxo do
    // RF03 (sugerir → aceitar em lote) sem chave de IA. Valores per capita
    // são estimativas simples, não pretendem ser precisos.
    private static SugestaoItensDto FallbackPlanItems(int pessoas)
    {
        static ItemSugeridoDto Item(string descricao, string categoria, decimal perCapita, int n)
            => new(descricao, categoria, Math.Round(perCapita * n, 2), $"Estimativa de R$ {perCapita:0.00} por pessoa para {n} pessoa(s)");

        var itens = new List<ItemSugeridoDto>
        {
            Item("Comida e ingredientes principais", "comida", 45m, pessoas),
            Item("Bebidas", "bebida", 25m, pessoas),
            Item("Descartáveis, gelo e itens de mercado", "mercado", 8m, pessoas),
            Item("Transporte e combustível", "transporte", 15m, pessoas),
            Item("Reserva para imprevistos", "outros", 5m, pessoas)
        };
        return new SugestaoItensDto(itens, "fallback");
    }

    // Comportamento original (texto livre): em falha devolve uma mensagem
    // legível em vez de lançar — os endpoints de resumo/plano em texto
    // dependem disso.
    private async Task<string> CallClaudeAsync(string prompt, string model, int maxTokens)
    {
        var (txt, erro) = await SendClaudeAsync(prompt, model, maxTokens);
        return txt ?? erro ?? "Não foi possível gerar a resposta da IA no momento.";
    }

    /// <returns>Texto da resposta, ou null em qualquer falha (HTTP, rede, parse).</returns>
    private async Task<string?> TryCallClaudeAsync(string prompt, string model, int maxTokens)
    {
        var (txt, _) = await SendClaudeAsync(prompt, model, maxTokens);
        return txt;
    }

    private async Task<(string? texto, string? erro)> SendClaudeAsync(string prompt, string model, int maxTokens)
    {
        var payload = new
        {
            model,
            max_tokens = maxTokens,
            // Haiku 5.5 pensa por padrão: o raciocínio viria antes do texto e
            // consumiria o max_tokens curto destes prompts.
            thinking = new { type = "disabled" },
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
                return (null, $"Erro na chamada da IA: {resp.StatusCode}.");

            using var doc = JsonDocument.Parse(body);
            var txt = string.Concat(doc.RootElement.GetProperty("content").EnumerateArray()
                .Where(b => b.GetProperty("type").GetString() == "text")
                .Select(b => b.GetProperty("text").GetString()));
            return (txt, null);
        }
        catch
        {
            return (null, "Não foi possível gerar a resposta da IA no momento.");
        }
    }
}
