using System.Globalization;
using System.Text.Json;
using Panela.Api.DTOs.Ai;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Shared;

namespace Panela.Api.Services.Ai;

/// <summary>
/// Lê a resposta da IA de sugestão de reservas. A IA manda quantidade, unidade
/// e preço unitário; o total e a conta da justificativa são feitos aqui, então
/// "2 noites x R$ 550,00 = R$ 1.100,00" sempre bate com o valor (autor, 31/10:
/// a conta que o modelo escrevia não fechava com o valor sugerido).
/// Resposta no formato antigo (só valorPrevisto + justificativa) segue aceita.
/// </summary>
public static class SugestaoParser
{
    private static readonly CultureInfo PtBr = CultureInfo.GetCultureInfo("pt-BR");

    public static List<ItemSugeridoDto>? Ler(string raw)
    {
        // Tolera cercas ```json ... ``` ou texto fora do objeto.
        var start = raw.IndexOf('{');
        var end = raw.LastIndexOf('}');
        if (start < 0 || end <= start) return null;

        try
        {
            using var doc = JsonDocument.Parse(raw.Substring(start, end - start + 1));
            if (!doc.RootElement.TryGetProperty("itens", out var arr) || arr.ValueKind != JsonValueKind.Array)
                return null;

            var lista = new List<ItemSugeridoDto>();
            foreach (var el in arr.EnumerateArray())
            {
                if (el.ValueKind != JsonValueKind.Object) continue;
                var descricao = Texto(el, "descricao");
                if (string.IsNullOrWhiteSpace(descricao)) continue;
                if (descricao.Length > 200) descricao = descricao[..200];

                var categoria = (Texto(el, "categoria") ?? "").ToLowerInvariant();
                if (!PlanService.CategoriasValidas.Contains(categoria)) categoria = "outros";

                var qtd = Numero(el, "quantidade");
                var preco = Numero(el, "precoUnitario");
                var unidade = Texto(el, "unidade");
                var obs = Texto(el, "observacao") ?? "";
                if (obs.Length > 90) obs = obs[..90].TrimEnd() + "…";

                decimal valor;
                string just;
                if (qtd is > 0 && preco is > 0)
                {
                    valor = Math.Round(qtd.Value * preco.Value, 2);
                    var conta = $"{Quantidade(qtd.Value)} {unidade ?? "un."} x {Formato.Reais(preco.Value)} = {Formato.Reais(valor)}";
                    // "1 viagem x R$ 420,00" não explica nada: com uma unidade só, vale a observação.
                    if (qtd.Value == 1) just = obs.Length == 0 ? "Valor estimado para o grupo." : $"{Maiuscula(obs.TrimEnd('.'))}.";
                    else just = obs.Length == 0 ? conta : $"{conta}. {Maiuscula(obs.TrimEnd('.'))}.";
                }
                else
                {
                    valor = Math.Max(0, Math.Round(Numero(el, "valorPrevisto") ?? 0, 2));
                    just = Texto(el, "justificativa") ?? obs;
                }
                lista.Add(new ItemSugeridoDto(descricao, categoria, valor, just));
            }
            return lista;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    private static string? Texto(JsonElement el, string nome) =>
        el.TryGetProperty(nome, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString()?.Trim() : null;

    private static decimal? Numero(JsonElement el, string nome)
    {
        if (!el.TryGetProperty(nome, out var v)) return null;
        if (v.ValueKind == JsonValueKind.Number && v.TryGetDecimal(out var d)) return d;
        if (v.ValueKind == JsonValueKind.String &&
            decimal.TryParse(v.GetString(), NumberStyles.Any, CultureInfo.InvariantCulture, out var p)) return p;
        return null;
    }

    /// <summary>"2", "3,2" (sem casas sobrando).</summary>
    private static string Quantidade(decimal q) =>
        q == Math.Round(q) ? ((long)q).ToString(PtBr) : Math.Round(q, 2).ToString("0.##", PtBr);

    private static string Maiuscula(string s) => s.Length == 0 ? s : char.ToUpper(s[0], PtBr) + s[1..];
}
