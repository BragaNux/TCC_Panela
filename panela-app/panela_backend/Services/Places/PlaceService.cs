using System.Text.Json;
using Microsoft.Extensions.Caching.Memory;
using Panela.Api.DTOs.Places;

namespace Panela.Api.Services.Places;

/// <summary>
/// Sugestões de lugar pro "Local" do evento, a partir do OpenStreetMap via
/// Photon (photon.komoot.io), que é feito pra busca enquanto se digita (o
/// Nominatim público proíbe esse uso). O app nunca fala direto com o
/// Photon: a busca passa por aqui, então o IP do celular não sai pra fora e
/// a mesma busca não é repetida (cache de 12 h). O serviço público pede uso
/// "justo"; o app já espera a pessoa parar de digitar antes de buscar.
///
/// Falha ou demora (5 s) devolve lista vazia: o campo continua aceitando o
/// que a pessoa digitou.
/// </summary>
public class PlaceService
{
    public const string HttpClientName = "photon";

    // Antes a busca era presa ao Brasil (bbox) e viagem pro exterior não
    // achava nada (autor, 31/10). Agora é mundial com preferência pelo Brasil:
    // o Photon puxa pra perto deste ponto (centro do país), então "Centro"
    // continua dando o centro de uma cidade brasileira, mas "Toronto" acha o
    // Canadá.
    private const string BiasBrasil = "&lat=-15.8&lon=-47.9&location_bias_scale=0.3&zoom=4";

    private readonly IHttpClientFactory _http;
    private readonly IMemoryCache _cache;
    private readonly ILogger<PlaceService> _log;

    public PlaceService(IHttpClientFactory http, IMemoryCache cache, ILogger<PlaceService> log)
    {
        _http = http;
        _cache = cache;
        _log = log;
    }

    public async Task<List<PlaceSuggestionDto>> SearchAsync(string query, CancellationToken ct)
    {
        var q = query.Trim();
        var key = "place:" + q.ToLowerInvariant();
        if (_cache.TryGetValue(key, out List<PlaceSuggestionDto>? cached) && cached != null) return cached;

        List<PlaceSuggestionDto> result;
        try
        {
            var client = _http.CreateClient(HttpClientName);
            var url = $"api/?q={Uri.EscapeDataString(q)}&limit=8{BiasBrasil}";
            using var resp = await client.GetAsync(url, ct);
            if (!resp.IsSuccessStatusCode)
            {
                _log.LogWarning("Photon respondeu {status} para a busca de lugar.", resp.StatusCode);
                return new List<PlaceSuggestionDto>();
            }
            using var doc = JsonDocument.Parse(await resp.Content.ReadAsStringAsync(ct));
            result = Parse(doc.RootElement);
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or JsonException)
        {
            _log.LogWarning("Busca de lugar indisponível: {msg}", ex.Message);
            return new List<PlaceSuggestionDto>();
        }

        _cache.Set(key, result, TimeSpan.FromHours(12));
        return result;
    }

    private static List<PlaceSuggestionDto> Parse(JsonElement root)
    {
        var list = new List<PlaceSuggestionDto>();
        if (!root.TryGetProperty("features", out var features) || features.ValueKind != JsonValueKind.Array) return list;

        foreach (var f in features.EnumerateArray())
        {
            if (!f.TryGetProperty("properties", out var p)) continue;
            var name = Prop(p, "name");
            var street = Prop(p, "street");
            var number = Prop(p, "housenumber");
            var district = Prop(p, "district");
            var city = Prop(p, "city");
            var state = Prop(p, "state");
            // Fora do Brasil o país entra no detalhe ("Toronto, Ontário, Canadá").
            var country = Prop(p, "countrycode") is "BR" ? null : Prop(p, "country");

            var address = street == null ? null : number == null ? street : $"{street}, {number}";
            var nome = name ?? address;
            if (nome == null) continue;

            var detalhe = new List<string>();
            if (name != null && address != null) detalhe.Add(address);
            foreach (var part in new[] { district, city, state, country })
            {
                if (part != null && part != nome && !detalhe.Contains(part)) detalhe.Add(part);
            }

            var texto = city != null && city != nome ? $"{nome}, {city}" : nome;
            if (list.Any(s => s.Texto == texto)) continue;
            list.Add(new PlaceSuggestionDto(nome, detalhe.Count == 0 ? null : string.Join(", ", detalhe), texto));
            if (list.Count == 6) break;
        }
        return list;
    }

    private static string? Prop(JsonElement p, string name) =>
        p.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.String && v.GetString() is { Length: > 0 } s ? s : null;
}
