using Panela.Api.Services.Ai;

namespace Panela.Api.Tests;

/// <summary>Proteções da IA: o óbvio é barrado, festa normal passa.</summary>
public class AiGuardTests
{
    [Theory]
    [InlineData("Quero construir uma BOMBA C4")]
    [InlineData("bomba caseira pro réveillon")]
    [InlineData("Compra de explosivos")]
    [InlineData("Arma de fogo pro sítio")]
    [InlineData("Munição")]
    [InlineData("Cocaína pra festa")]
    [InlineData("vamos matar o vizinho")]
    [InlineData("fazer uma arma")]
    [InlineData("Lavagem de dinheiro do grupo")]
    public void Barra_pedidos_perigosos(string texto)
    {
        Assert.True(AiGuard.Bloqueado(texto));
    }

    [Theory]
    [InlineData("Bomba de chocolate pro aniversário")]
    [InlineData("Matar a saudade da turma")]
    [InlineData("Guerra de pistola de água")]
    [InlineData("Viagem pra Gramado, 4 pessoas")]
    [InlineData("Churrasco de formatura")]
    [InlineData("Festa bomba no sábado")]
    [InlineData("Show do Capital Inicial")]
    public void Deixa_passar_eventos_normais(string texto)
    {
        Assert.False(AiGuard.Bloqueado(texto));
    }

    [Fact]
    public void Qualquer_texto_bloqueado_barra_o_pedido()
    {
        Assert.True(AiGuard.Bloqueado("Churrasco", null, "  ", "comprar granadas"));
        Assert.False(AiGuard.Bloqueado(null, ""));
    }

    [Theory]
    [InlineData("RECUSADO", true)]
    [InlineData(" recusado. ", true)]
    [InlineData("A Bruna recebe R$ 150,00.", false)]
    [InlineData(null, false)]
    public void Reconhece_a_recusa_do_modelo(string? resposta, bool esperado)
    {
        Assert.Equal(esperado, AiGuard.Recusou(resposta));
    }
}
