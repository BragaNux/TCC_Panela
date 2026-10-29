using Panela.Api.Services.Ai;
using Panela.Api.Services.Notifications;
using Panela.Api.Services.Reports;
using Panela.Api.Services.Shared;

namespace Panela.Api.Tests;

/// <summary>Resumo de fechamento, textos de push e formatação de dinheiro.</summary>
public class EncerramentoEFormatoTests
{
    [Fact]
    public async Task Encerrar_manda_a_cada_um_total_parte_e_saldo()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Pizza", 90);

        var g = await c.Grupos.FinalizarAsync(c.Panela.Id);

        Assert.True(g!.Finalizado);
        var ana = c.NotificacoesDe(c.Ana).Single(n => n.Type == "group_finalized");
        var beto = c.NotificacoesDe(c.Beto).Single(n => n.Type == "group_finalized");
        var semNbsp = (string s) => s.Replace(' ', ' ');
        Assert.Contains("Gasto total de R$ 90,00", semNbsp(ana.Message));
        Assert.Contains("você tem R$ 60,00 a receber", semNbsp(ana.Message));
        Assert.Equal(60m, ana.Valor);
        Assert.Contains("você ainda deve R$ 30,00", semNbsp(beto.Message));
        Assert.Equal(-30m, beto.Valor);
    }

    [Fact]
    public async Task Encerrar_de_novo_nao_reenvia_o_resumo()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Pizza", 90);
        await c.Grupos.FinalizarAsync(c.Panela.Id);
        await c.Grupos.FinalizarAsync(c.Panela.Id);

        Assert.Single(c.NotificacoesDe(c.Beto), n => n.Type == "group_finalized");
    }

    [Fact]
    public async Task Acertos_nao_contam_para_poder_encerrar()
    {
        using var c = new Cenario();
        Assert.False(await c.Grupos.TemDespesasAsync(c.Panela.Id));
        await c.Gasto(c.Beto, "Acerto Pix → Ana Prado", 10, Cenario.Fixo((c.Ana, 10)));
        Assert.False(await c.Grupos.TemDespesasAsync(c.Panela.Id));
        await c.Gasto(c.Ana, "Pizza", 30);
        Assert.True(await c.Grupos.TemDespesasAsync(c.Panela.Id));
    }

    [Fact]
    public async Task Resumo_da_ia_de_panela_quite_nao_chama_a_ia()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Gasolina", 180, Cenario.Fixo((c.Ana, 180)));
        var anterior = Environment.GetEnvironmentVariable("ANTHROPIC_API_KEY");
        Environment.SetEnvironmentVariable("ANTHROPIC_API_KEY", "chave-de-teste");
        try
        {
            var ai = new AiService(c.Calc, new HttpClient(new FalhaSeChamado()), c.Db);
            Assert.Equal("Tudo certo: ninguém deve nada a ninguém nesta panela.", await ai.SummarizeGroupAsync(c.Panela.Id));
        }
        finally { Environment.SetEnvironmentVariable("ANTHROPIC_API_KEY", anterior); }
    }

    private sealed class FalhaSeChamado : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage r, CancellationToken ct)
            => throw new InvalidOperationException("A IA não devia ser chamada");
    }

    [Theory]
    [InlineData(0, "R$ 0,00")]
    [InlineData(1234.5, "R$ 1.234,50")]
    [InlineData(1000000, "R$ 1.000.000,00")]
    [InlineData(-45.1, "R$ 45,10")]
    public void Dinheiro_no_pdf_sempre_no_formato_brasileiro(double valor, string esperado)
    {
        Assert.Equal(esperado, PdfFormat.Money((decimal)valor));
    }

    [Fact]
    public void Sinal_tipografico_no_saldo()
    {
        Assert.Equal("+R$ 10,00", PdfFormat.Signed(10));
        Assert.Equal("−R$ 10,00", PdfFormat.Signed(-10));
        Assert.Equal("R$ 0,00", PdfFormat.Signed(0));
    }

    [Fact]
    public void Dinheiro_nas_notificacoes_usa_espaco_inseparavel()
    {
        Assert.Equal("R$ 1.234,50", Formato.Reais(1234.5m));
    }

    [Theory]
    [InlineData("Bolo e salgados", "comida")]
    [InlineData("Cerveja e gelo", "bebida")]
    [InlineData("Uber pra volta", "transporte")]
    [InlineData("Pousada", "hospedagem")]
    [InlineData("Decoração", null)]
    public void Categoria_pela_descricao_igual_ao_app(string descricao, string? esperado)
    {
        Assert.Equal(esperado, CategoriaInferida.Da(descricao));
    }

    [Fact]
    public void Push_de_despesa_tem_a_panela_no_titulo_e_a_cota_no_texto()
    {
        var (titulo, texto) = PushDispatcher.Compose("new_expense", "Nova despesa em 'Churrasco': Picanha por Ana Prado", 100m);
        Assert.Equal("Nova despesa em Churrasco", titulo);
        Assert.Equal("Picanha, paga por Ana Prado. Sua parte: R$ 100,00.", texto);
    }

    [Theory]
    [InlineData("group_invite", "Ana Prado convidou você para o grupo 'Churrasco'. Aceite ou recuse o convite.",
        "Convite para Churrasco", "Ana Prado chamou você pra panela. Toque pra entrar ou deixar pra depois.")]
    [InlineData("member_joined", "Beto Lima aceitou o convite e entrou no grupo 'Churrasco'.",
        "Gente nova em Churrasco", "Beto Lima entrou na panela.")]
    [InlineData("friend_request", "Você recebeu uma solicitação de amizade de Caio Rocha",
        "Pedido de amizade", "Caio Rocha quer adicionar você nos amigos do Panela.")]
    [InlineData("friend_request_accepted", "Caio Rocha aceitou sua solicitação de amizade",
        "Amizade aceita", "Agora você e Caio Rocha podem dividir panelas.")]
    public void Push_diz_o_assunto_no_titulo_e_quem_no_texto(string tipo, string mensagem, string titulo, string texto)
    {
        Assert.Equal((titulo, texto), PushDispatcher.Compose(tipo, mensagem, null));
    }

    [Fact]
    public void Push_que_nao_e_despesa_nao_ganha_sua_parte()
    {
        var (_, texto) = PushDispatcher.Compose("group_finalized", "A panela 'X' foi encerrada.", -30m);
        Assert.DoesNotContain("Sua parte", texto);
    }
}
