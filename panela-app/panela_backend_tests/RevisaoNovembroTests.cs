using System.Net;
using System.Text;
using Panela.Api.Services.Ai;
using Panela.Api.Services.Groups;

namespace Panela.Api.Tests;

/// <summary>
/// Correções da revisão de 11/11/2026: o resumo da IA nunca mostra erro no
/// lugar do texto, e o realizado da aba Plano não conta o "Já paguei".
/// </summary>
public class RevisaoNovembroTests
{
    private static void EhResumoDoSistema(string r)
    {
        Assert.StartsWith("Recebem: Ana Prado", r);
        Assert.Contains("Pagam:", r);
        Assert.Contains("Beto Lima", r);
        Assert.Contains("Caio Reis", r);
        Assert.DoesNotContain("Erro", r);
    }

    private static async Task<string> ResumoCom(HttpResponseMessage resposta)
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Carne", 300);
        var anterior = Environment.GetEnvironmentVariable("ANTHROPIC_API_KEY");
        Environment.SetEnvironmentVariable("ANTHROPIC_API_KEY", "chave-de-teste");
        try
        {
            var ai = new AiService(c.Calc, new HttpClient(new Fixa(resposta)), c.Db);
            return await ai.SummarizeGroupAsync(c.Panela.Id);
        }
        finally { Environment.SetEnvironmentVariable("ANTHROPIC_API_KEY", anterior); }
    }

    private static HttpResponseMessage Json(HttpStatusCode status, string corpo)
        => new(status) { Content = new StringContent(corpo, Encoding.UTF8, "application/json") };

    [Fact]
    public async Task Resumo_usa_o_texto_do_sistema_quando_a_api_da_ia_falha()
    {
        var r = await ResumoCom(Json((HttpStatusCode)529, "{\"type\":\"error\"}"));
        EhResumoDoSistema(r);
    }

    [Fact]
    public async Task Resumo_usa_o_texto_do_sistema_quando_o_provedor_recusa()
    {
        var r = await ResumoCom(Json(HttpStatusCode.OK, "{\"content\":[],\"stop_reason\":\"refusal\"}"));
        EhResumoDoSistema(r);
    }

    [Fact]
    public async Task Resumo_cortado_pelo_limite_de_tokens_nao_aparece_pela_metade()
    {
        var r = await ResumoCom(Json(HttpStatusCode.OK,
            "{\"content\":[{\"type\":\"text\",\"text\":\"A Ana vai receber R$ 200,00 e o Beto e o\"}],\"stop_reason\":\"max_tokens\"}"));
        EhResumoDoSistema(r);
    }

    [Fact]
    public async Task Resumo_normal_da_ia_continua_saindo()
    {
        var r = await ResumoCom(Json(HttpStatusCode.OK,
            "{\"content\":[{\"type\":\"text\",\"text\":\"A Ana recebe R$ 200,00; Beto e Caio pagam R$ 100,00 cada.\"}],\"stop_reason\":\"end_turn\"}"));
        Assert.Equal("A Ana recebe R$ 200,00; Beto e Caio pagam R$ 100,00 cada.", r);
    }

    [Fact]
    public async Task Realizado_da_aba_plano_nao_conta_o_acerto_via_pix()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Carne", 300);
        await c.Gasto(c.Beto, "Acerto Pix → Ana Prado", 100, Cenario.Fixo((c.Ana, 100)));

        var plano = await new PlanService(c.Db).ObterAsync(c.Panela.Id);

        Assert.Equal(300m, plano.Progresso.RealizadoTotal);
    }

    private sealed class Fixa(HttpResponseMessage resposta) : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage r, CancellationToken ct)
            => Task.FromResult(resposta);
    }
}
