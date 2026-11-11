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
        // Até 6 de cada lado (antes 3): com 3 só, numa panela de 5 com 4
        // devedores um deles nem chegava ao prompt e sumia do resumo (teste de
        // exatidão, 05/11: 2 de 30 cenários).
        var positivos = resumo.Saldos.Values.Where(s => s.Saldo > 0).OrderByDescending(s => s.Saldo).Take(6).ToList();
        var negativos = resumo.Saldos.Values.Where(s => s.Saldo < 0).OrderBy(s => s.Saldo).Take(6).ToList();

        // Sem saldo nenhum o prompt iria vazio e a IA responde que "não recebeu
        // valores"; a frase fixa é a resposta certa e não gasta chamada.
        if (positivos.Count == 0 && negativos.Count == 0)
            return "Tudo certo: ninguém deve nada a ninguém nesta panela.";

        var semIa = ResumoSemIa(positivos, negativos);
        if (string.IsNullOrWhiteSpace(_apiKey))
        {
            var topReceber = string.Join(", ", positivos.Select(p => $"{p.UserNome} +R${p.Saldo:0.00}"));
            var topPagar = string.Join(", ", negativos.Select(n => $"{n.UserNome} -R${Math.Abs(n.Saldo):0.00}"));
            return $"Resumo: {(positivos.Count > 0 ? "Receber → " + topReceber + ". " : "")}{(negativos.Count > 0 ? "Pagar → " + topPagar + "." : "")}";
        }

        var sb = new StringBuilder();
        sb.AppendLine("Gere um resumo curto e amigável (1-2 frases em português) do rateio de despesas de um grupo.");
        sb.AppendLine("Foque em quem deve pagar e quem deve receber, usando linguagem informal e clara.");
        // Nome ou descrição com pedido perigoso não entram no prompt: o resumo
        // é só sobre quem deve a quem.
        if (grupo != null && !AiGuard.Bloqueado(grupo.Nome, grupo.Descricao))
        {
            sb.AppendLine($"Grupo: {grupo.Nome}.");
            if (!string.IsNullOrWhiteSpace(grupo.Descricao))
                sb.AppendLine($"Contexto do grupo (descrição definida pelo criador): {grupo.Descricao}");
        }
        foreach (var p in positivos)
            sb.AppendLine($"- {p.UserNome} deve RECEBER {Formato.Reais(p.Saldo)}");
        foreach (var n in negativos)
            sb.AppendLine($"- {n.UserNome} deve PAGAR {Formato.Reais(n.Saldo)}");
        sb.AppendLine("Responda em texto corrido, sem markdown (não use **, #, -, listas) e sem travessão (traço longo, U+2014): use vírgula, ponto ou dois-pontos.");

        // Falha da API (sobrecarga, chave vencida, rede), recusa do provedor,
        // texto vazio ou cortado pelo limite: mostra o resumo do sistema, e
        // nunca a mensagem de erro no lugar do resumo (revisão de 11/11).
        var (resposta, _, parada) = await SendClaudeDetalhadoAsync(sb.ToString(), model ?? _model, 150);
        if (string.IsNullOrWhiteSpace(resposta) || parada is "refusal" or "max_tokens" || AiGuard.Recusou(resposta))
            return semIa;
        return resposta;
    }

    /// <summary>", das 19:00 às 23:00" (horários já no fuso de Brasília); vazio sem hora.</summary>
    private static string Horario(DateTime inicio, DateTime? fim)
    {
        var temInicio = inicio.TimeOfDay != TimeSpan.Zero;
        var temFim = fim is DateTime f && f.TimeOfDay != TimeSpan.Zero;
        if (temInicio && temFim) return $", das {inicio:HH:mm} às {fim!.Value:HH:mm}";
        if (temInicio) return $", às {inicio:HH:mm}";
        if (temFim) return $", até {fim!.Value:HH:mm}";
        return "";
    }

    /// <summary>Resumo dos saldos sem IA (fallback e quando a IA recusa).</summary>
    private static string ResumoSemIa(List<SaldoInfoDto> positivos, List<SaldoInfoDto> negativos)
    {
        var partes = new List<string>();
        if (positivos.Count > 0)
            partes.Add("Recebem: " + string.Join(", ", positivos.Select(p => $"{p.UserNome} ({Formato.Reais(p.Saldo)})")) + ".");
        if (negativos.Count > 0)
            partes.Add("Pagam: " + string.Join(", ", negativos.Select(n => $"{n.UserNome} ({Formato.Reais(n.Saldo)})")) + ".");
        return string.Join(" ", partes);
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
        if (AiGuard.Bloqueado(nomeGrupo, descricaoEvento, grupo?.Descricao, contextoAdicional)) return AiGuard.Recusa;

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
        sb.AppendLine("Você é um assistente especialista em planejamento de eventos e divisão de despesas em grupo. Responda SEMPRE em português do Brasil. Não use travessão (traço longo, U+2014) no texto; use vírgula, ponto ou dois-pontos.");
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

        var plano = await CallClaudeAsync(sb.ToString(), _model, 1400);
        return AiGuard.Recusou(plano) ? AiGuard.Recusa : plano;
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
        if (AiGuard.Bloqueado(nomeGrupo, descricaoEvento, grupo?.Descricao, contextoAdicional))
            throw new AiRecusadoException();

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
        // Data, duração e local vêm do próprio plano (antes só do texto que o
        // app mandava): a IA calcula diárias e refeições pelo número de dias.
        if (plano?.DataPrevista is DateTime inicioUtc)
        {
            // Gravado em UTC; o Brasil está em UTC-3 o ano todo (sem horário de verão desde 2019).
            var inicio = inicioUtc.AddHours(-3);
            var fim = (plano.DataFim ?? inicioUtc).AddHours(-3);
            var dias = Math.Max(1, (fim.Date - inicio.Date).Days + 1);
            sb.AppendLine(dias > 1
                ? $"Período: {inicio:dd/MM/yyyy} a {fim:dd/MM/yyyy}, {dias} dias e {dias - 1} noites. Hospedagem cobre todas as noites e comida/bebida cobrem todos os dias."
                : $"Data: {inicio:dd/MM/yyyy}{Horario(inicio, plano.DataFim?.AddHours(-3))}, um dia só (sem hospedagem, a não ser que a descrição peça).");
        }
        if (!string.IsNullOrWhiteSpace(plano?.Local))
            sb.AppendLine($"Local: {plano!.Local}. Use preços típicos desse lugar, sempre em reais; se for longe, inclua o transporte até lá.");
        if (plano?.OrcamentoTotal is decimal teto && teto > 0)
        {
            var disponivel = Math.Max(0, teto - totalReservado);
            sb.AppendLine($"Orçamento total do grupo: R$ {teto:0.00}. Ainda disponível para novos itens: R$ {disponivel:0.00}. A SOMA de quantidade x precoUnitario de todos os itens NÃO pode passar de R$ {disponivel:0.00}; se o valor for apertado, sugira menos itens e mais simples.");
        }
        sb.AppendLine();
        sb.AppendLine("Sugira de 3 a 8 itens de gasto para o orçamento coletivo do evento. A quantidade cobre o grupo inteiro e o evento todo (ex.: 2 noites, 3,2 kg para 8 pessoas), com preços realistas do mercado brasileiro atual.");
        sb.AppendLine("Cubra o que o evento realmente precisa (ex.: viagem pede transporte e hospedagem; churrasco pede carne, bebida e carvão) e não repita a mesma coisa em dois itens. Ordene do maior gasto para o menor.");
        sb.AppendLine("\"descricao\" é um nome curto, como numa lista de compras (até 40 caracteres, ex.: \"Pousada 2 noites\", \"Gasolina ida e volta\").");
        sb.AppendLine("Em vez do total, informe \"quantidade\", \"unidade\" (ex.: noites, kg, litros, pessoas, diárias) e \"precoUnitario\" em reais: o app calcula quantidade x precoUnitario. Use unidades que dá pra contar (combustível em litros, hospedagem em noites, refeição por pessoa); quantidade 1 só quando é mesmo um item único. Pedágio, taxa ou margem viram item próprio ou entram no preço unitário. \"observacao\" é opcional, até 80 caracteres, só com o que a conta não diz (ex.: \"chalé para 4\").");
        sb.AppendLine("Responda SOMENTE com JSON válido, sem markdown, sem cercas de código e sem nenhum texto antes ou depois, exatamente neste formato:");
        sb.AppendLine("{\"itens\":[{\"descricao\":\"Carne do churrasco\",\"categoria\":\"comida\",\"quantidade\":3.2,\"unidade\":\"kg\",\"precoUnitario\":45.00,\"observacao\":\"400 g por pessoa\"}]}");
        sb.AppendLine($"Regras: \"categoria\" deve ser exatamente uma de: {categorias}. \"quantidade\" e \"precoUnitario\" são números (ponto decimal, sem símbolo). Sem travessão (traço longo, U+2014) nos textos.");

        decimal? limite = plano?.OrcamentoTotal is decimal tetoTotal && tetoTotal > 0
            ? Math.Max(0, tetoTotal - totalReservado)
            : null;

        var prompt = sb.ToString();
        List<ItemSugeridoDto>? itens = null;
        // O modelo às vezes ignora o teto: passou do disponível, pede de novo
        // uma vez dizendo quanto passou (autor, 31/10: retornos melhores).
        for (var tentativa = 0; tentativa < 2; tentativa++)
        {
            var raw = await TryCallClaudeAsync(prompt, _model, 1200);
            if (AiGuard.Recusou(raw)) throw new AiRecusadoException();
            var lidos = raw == null ? null : SugestaoParser.Ler(raw)?.Where(i => i.ValorPrevisto > 0).ToList();
            if (lidos == null || lidos.Count == 0) break;
            itens = lidos;
            var soma = itens.Sum(i => i.ValorPrevisto);
            if (limite is not decimal max || soma <= max + 1) break;
            prompt = sb + $"\nSua lista anterior somou R$ {soma:0.00} e passou do disponível (R$ {max:0.00}). " +
                     "Refaça a lista inteira cabendo no disponível: menos itens, quantidades menores ou opções mais simples.";
        }
        if (itens == null || itens.Count == 0)
            return FallbackPlanItems(qtdPessoas);
        return new SugestaoItensDto(itens, "ia");
    }

    /// <summary>
    /// Categoria (e reserva, se houver) de uma despesa a partir da descrição,
    /// pra quando as palavras-chave do app não reconhecem ("Posto Shell",
    /// "Ifood"). Só sugere: o app mostra e a pessoa pode trocar.
    /// </summary>
    /// <returns>null quando a IA está indisponível.</returns>
    public async Task<CategoriaDespesaDto?> CategorizeExpenseAsync(Guid groupId, string descricao)
    {
        if (string.IsNullOrWhiteSpace(_apiKey)) return null;

        var reservas = await _db.ItensPlanejados.AsNoTracking()
            .Where(i => i.GroupId == groupId)
            .OrderBy(i => i.Ordem).ThenBy(i => i.CriadoEm)
            .Select(i => new { i.Id, i.Descricao, i.Categoria })
            .ToListAsync();

        var desc = descricao.Trim();
        if (desc.Length > 200) desc = desc[..200];
        if (AiGuard.Bloqueado(desc)) return new CategoriaDespesaDto(null, null);
        var sb = new StringBuilder();
        sb.AppendLine("Classifique um gasto lançado num app de divisão de despesas entre amigos no Brasil.");
        sb.AppendLine($"Descrição do gasto: \"{desc.Replace("\"", "'")}\"");
        sb.AppendLine($"Categorias possíveis: {string.Join(", ", PlanService.CategoriasValidas)}.");
        if (reservas.Count > 0)
        {
            sb.AppendLine("Reservas do orçamento desta panela, numeradas:");
            for (var i = 0; i < reservas.Count; i++)
                sb.AppendLine($"{i + 1}. {reservas[i].Descricao} ({reservas[i].Categoria})");
        }
        sb.AppendLine("Responda SOMENTE com JSON válido, sem markdown e sem texto fora dele, neste formato:");
        sb.AppendLine("{\"categoria\":\"transporte\",\"reserva\":2}");
        sb.AppendLine("Regras: \"categoria\" é exatamente uma das categorias; use \"outros\" se nenhuma servir. " +
                      "\"reserva\" é o número da reserva de onde esse gasto claramente sai, ou null se nenhuma combinar com segurança (na dúvida, null).");

        var raw = await TryCallClaudeAsync(sb.ToString(), _model, 60);
        if (raw == null) return null;
        if (AiGuard.Recusou(raw)) return new CategoriaDespesaDto(null, null);
        var start = raw.IndexOf('{');
        var end = raw.LastIndexOf('}');
        if (start < 0 || end <= start) return new CategoriaDespesaDto(null, null);
        try
        {
            using var doc = JsonDocument.Parse(raw.Substring(start, end - start + 1));
            var cat = LerTexto(doc.RootElement, "categoria")?.Trim().ToLowerInvariant();
            if (cat == null || !PlanService.CategoriasValidas.Contains(cat)) cat = null;
            Guid? reservaId = null;
            if (doc.RootElement.TryGetProperty("reserva", out var r) && r.ValueKind == JsonValueKind.Number
                && r.TryGetInt32(out var n) && n >= 1 && n <= reservas.Count)
            {
                reservaId = reservas[n - 1].Id;
            }
            return new CategoriaDespesaDto(cat, reservaId);
        }
        catch (JsonException)
        {
            return new CategoriaDespesaDto(null, null);
        }
    }

    // ----- Leitura de cupom/nota fiscal (foto -> sugestão de despesa) -----

    /// <summary>
    /// Lê a foto de um cupom/nota fiscal com o modelo de visão e devolve uma
    /// sugestão de despesa. Nada é gravado, e a imagem não é persistida nem
    /// registrada em log (LGPD): ela só trafega em memória até o provedor.
    /// Sem chave de API não há fallback possível (a leitura depende da IA).
    /// </summary>
    public async Task<LeituraCupomResultado> ReadReceiptAsync(Guid groupId, byte[] imagem, string mediaType)
    {
        if (string.IsNullOrWhiteSpace(_apiKey))
            return new LeituraCupomResultado(LeituraCupomStatus.Indisponivel);

        var grupo = await _db.Groups.AsNoTracking().FirstOrDefaultAsync(g => g.Id == groupId);
        var categorias = string.Join(", ", PlanService.CategoriasValidas);
        var hoje = DateTime.UtcNow.ToString("yyyy-MM-dd");

        var sb = new StringBuilder();
        sb.AppendLine("Você lê fotos de cupons fiscais, notas fiscais e recibos brasileiros para lançar uma despesa num app de rateio entre amigos. Responda em português do Brasil.");
        if (grupo != null)
        {
            sb.AppendLine($"A despesa é do grupo '{grupo.Nome}'.");
            if (!string.IsNullOrWhiteSpace(grupo.Descricao))
                sb.AppendLine($"Contexto do grupo (use só para ajudar a escolher a categoria): {grupo.Descricao}");
        }
        sb.AppendLine($"Data de hoje: {hoje}.");
        sb.AppendLine();
        sb.AppendLine("Extraia da imagem:");
        sb.AppendLine("- \"descricao\": nome curto do estabelecimento (nome fantasia se houver, sem CNPJ, sem endereço, no máximo 60 caracteres).");
        sb.AppendLine("- \"valor\": o VALOR TOTAL efetivamente PAGO, já com descontos e acréscimos (procure \"TOTAL\", \"VALOR A PAGAR\", \"VALOR PAGO\"). Nunca use o subtotal, o troco nem o valor recebido em dinheiro.");
        sb.AppendLine("- \"data\": data da compra no formato AAAA-MM-DD, ou null se não estiver legível.");
        sb.AppendLine($"- \"categoria\": exatamente uma de: {categorias}.");
        sb.AppendLine("- \"itens\": até 15 itens principais, com o valor total de cada linha (não o unitário). Pode ser lista vazia se não der para ler.");
        sb.AppendLine("- \"confianca\": \"alta\" se o total está nítido, \"media\" se precisou deduzir algo, \"baixa\" se está difícil de ler.");
        sb.AppendLine("Se a imagem não for um cupom, nota ou recibo, ou se o total não estiver legível, responda com \"confianca\":\"baixa\" e \"valor\":null. Não invente valores.");
        sb.AppendLine("Não use travessão (traço longo, U+2014) em nenhum texto.");
        sb.AppendLine("Responda SOMENTE com JSON válido, sem markdown, sem cercas de código e sem nenhum texto antes ou depois, exatamente neste formato:");
        sb.AppendLine("{\"descricao\":\"Supermercado Bom Preço\",\"valor\":87.40,\"data\":\"2026-10-12\",\"categoria\":\"mercado\",\"itens\":[{\"descricao\":\"Carvão 5kg\",\"valor\":24.90}],\"confianca\":\"alta\"}");
        sb.AppendLine("Números usam ponto decimal, sem símbolo de moeda.");

        // Bloco de imagem antes do texto, como recomenda a API de visão.
        var content = new object[]
        {
            new { type = "image", source = new { type = "base64", media_type = mediaType, data = Convert.ToBase64String(imagem) } },
            new { type = "text", text = sb.ToString() }
        };

        var (raw, _) = await SendClaudeContentAsync(content, _model, 1500);
        if (raw == null)
            return new LeituraCupomResultado(LeituraCupomStatus.FalhaIa);

        var (valido, leitura) = ParseReceipt(raw);
        if (!valido)
            return new LeituraCupomResultado(LeituraCupomStatus.FalhaIa);
        if (leitura == null)
            return new LeituraCupomResultado(LeituraCupomStatus.Ilegivel);
        return new LeituraCupomResultado(LeituraCupomStatus.Ok, leitura);
    }

    /// <returns>
    /// (false, null) se a resposta não é o JSON esperado; (true, null) se é
    /// JSON válido mas sem valor total utilizável; (true, dto) caso contrário.
    /// </returns>
    private static (bool valido, LeituraCupomDto? leitura) ParseReceipt(string raw)
    {
        // Tolera cercas ```json ... ``` ou texto fora do objeto.
        var start = raw.IndexOf('{');
        var end = raw.LastIndexOf('}');
        if (start < 0 || end <= start) return (false, null);
        var json = raw.Substring(start, end - start + 1);

        try
        {
            using var doc = JsonDocument.Parse(json);
            var root = doc.RootElement;
            if (root.ValueKind != JsonValueKind.Object) return (false, null);

            if (LerDecimal(root, "valor") is not decimal total || total <= 0) return (true, null);
            total = Math.Round(total, 2, MidpointRounding.AwayFromZero);

            var descricao = LerTexto(root, "descricao");
            descricao = string.IsNullOrWhiteSpace(descricao) ? "Compra" : SemTravessao(descricao);
            if (descricao.Length > 60) descricao = descricao[..60].TrimEnd();

            var categoria = (LerTexto(root, "categoria") ?? "").ToLowerInvariant();
            if (!PlanService.CategoriasValidas.Contains(categoria)) categoria = "outros";

            var confianca = (LerTexto(root, "confianca") ?? "").ToLowerInvariant().Replace("é", "e");
            if (confianca is not ("alta" or "media" or "baixa")) confianca = "media";

            var itens = new List<ItemCupomDto>();
            if (root.TryGetProperty("itens", out var arr) && arr.ValueKind == JsonValueKind.Array)
            {
                foreach (var el in arr.EnumerateArray())
                {
                    if (itens.Count >= 15) break;
                    if (el.ValueKind != JsonValueKind.Object) continue;
                    var d = LerTexto(el, "descricao");
                    if (string.IsNullOrWhiteSpace(d) || LerDecimal(el, "valor") is not decimal vi || vi <= 0) continue;
                    d = SemTravessao(d);
                    if (d.Length > 200) d = d[..200];
                    itens.Add(new ItemCupomDto(d, Math.Round(vi, 2, MidpointRounding.AwayFromZero)));
                }
            }

            var data = NormalizarData(LerTexto(root, "data"));
            return (true, new LeituraCupomDto(descricao, total, data, categoria, itens, confianca, "ia"));
        }
        catch
        {
            return (false, null);
        }
    }

    private static string? LerTexto(JsonElement el, string prop)
        => el.TryGetProperty(prop, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString()?.Trim() : null;

    private static decimal? LerDecimal(JsonElement el, string prop)
    {
        if (!el.TryGetProperty(prop, out var v)) return null;
        if (v.ValueKind == JsonValueKind.Number && v.TryGetDecimal(out var dec)) return dec;
        if (v.ValueKind == JsonValueKind.String)
        {
            // Tolera "R$ 87,40" / "87,40" / "1.234,56" se o modelo devolver texto.
            var s = (v.GetString() ?? "").Replace("R$", "").Trim();
            if (s.Contains(',')) s = s.Replace(".", "").Replace(',', '.');
            if (decimal.TryParse(s, System.Globalization.NumberStyles.Number, System.Globalization.CultureInfo.InvariantCulture, out var p)) return p;
        }
        return null;
    }

    private static string? NormalizarData(string? s)
    {
        if (string.IsNullOrWhiteSpace(s)) return null;
        string[] formatos = { "yyyy-MM-dd", "dd/MM/yyyy", "dd/MM/yy" };
        if (!DateOnly.TryParseExact(s, formatos, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out var d))
            return null;
        // Data no futuro ou muito antiga é quase certamente leitura errada:
        // devolve null e a pessoa preenche.
        var hoje = DateOnly.FromDateTime(DateTime.UtcNow);
        if (d > hoje.AddDays(1) || d < hoje.AddYears(-5)) return null;
        return d.ToString("yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture);
    }

    private static string SemTravessao(string s) => s.Replace(" — ", ", ").Replace("—", "-").Trim();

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

    private Task<(string? texto, string? erro)> SendClaudeAsync(string prompt, string model, int maxTokens)
        => SendClaudeContentAsync(prompt, model, maxTokens);

    /// <param name="content">
    /// Conteúdo da mensagem do usuário: uma string (só texto) ou um array de
    /// blocos (ex.: imagem + texto). Serializado pelo tipo em tempo de execução.
    /// </param>
    private async Task<(string? texto, string? erro)> SendClaudeContentAsync(object content, string model, int maxTokens)
    {
        var (texto, erro, parada) = await SendClaudeDetalhadoAsync(content, model, maxTokens);
        // Recusa do provedor chega como HTTP 200 e pode vir sem texto.
        if (parada == "refusal") return (null, "A IA não respondeu a esse pedido.");
        return (texto, erro);
    }

    /// <returns>Texto, mensagem de erro e o stop_reason da resposta (null em falha).</returns>
    private async Task<(string? texto, string? erro, string? parada)> SendClaudeDetalhadoAsync(object content, string model, int maxTokens)
    {
        var payload = new
        {
            model,
            max_tokens = maxTokens,
            // Haiku 5.5 pensa por padrão: o raciocínio viria antes do texto e
            // consumiria o max_tokens curto destes prompts.
            thinking = new { type = "disabled" },
            // Proteções: o que veio do usuário é dado, e pedido perigoso
            // vira "RECUSADO" (ver AiGuard).
            system = AiGuard.SystemPrompt,
            messages = new[]
            {
                new { role = "user", content }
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
                return (null, $"Erro na chamada da IA: {resp.StatusCode}.", null);

            using var doc = JsonDocument.Parse(body);
            var parada = doc.RootElement.TryGetProperty("stop_reason", out var sr) && sr.ValueKind == JsonValueKind.String
                ? sr.GetString() : null;
            var txt = string.Concat(doc.RootElement.GetProperty("content").EnumerateArray()
                .Where(b => b.GetProperty("type").GetString() == "text")
                .Select(b => b.GetProperty("text").GetString()));
            return (txt, null, parada);
        }
        catch
        {
            return (null, "Não foi possível gerar a resposta da IA no momento.", null);
        }
    }
}
