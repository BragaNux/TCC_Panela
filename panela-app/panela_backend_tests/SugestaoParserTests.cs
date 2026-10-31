using Panela.Api.Services.Ai;
using Xunit;

namespace Panela.Api.Tests;

public class SugestaoParserTests
{
    [Fact]
    public void Total_e_conta_saem_de_quantidade_x_preco()
    {
        var itens = SugestaoParser.Ler("""
            {"itens":[{"descricao":"Pousada 2 noites","categoria":"hospedagem","quantidade":2,"unidade":"noites","precoUnitario":550,"observacao":"chalé para 4"}]}
            """)!;
        var i = Assert.Single(itens);
        Assert.Equal(1100m, i.ValorPrevisto);
        Assert.Equal("2 noites x R$ 550,00 = R$ 1.100,00. Chalé para 4.", i.Justificativa.Replace(' ', ' '));
    }

    [Fact]
    public void Quantidade_quebrada_e_cercas_de_codigo()
    {
        var itens = SugestaoParser.Ler("""
            ```json
            {"itens":[{"descricao":"Carne","categoria":"comida","quantidade":3.2,"unidade":"kg","precoUnitario":"45.5"}]}
            ```
            """)!;
        var i = Assert.Single(itens);
        Assert.Equal(145.6m, i.ValorPrevisto);
        Assert.StartsWith("3,2 kg x R$ 45,50", i.Justificativa.Replace(' ', ' '));
    }

    [Fact]
    public void Formato_antigo_segue_valendo_e_categoria_invalida_vira_outros()
    {
        var itens = SugestaoParser.Ler("""
            {"itens":[{"descricao":"Decoração","categoria":"festa","valorPrevisto":80,"justificativa":"balões e toalhas"}]}
            """)!;
        var i = Assert.Single(itens);
        Assert.Equal("outros", i.Categoria);
        Assert.Equal(80m, i.ValorPrevisto);
        Assert.Equal("balões e toalhas", i.Justificativa);
    }

    [Theory]
    [InlineData("sem json nenhum")]
    [InlineData("{\"outra\":1}")]
    [InlineData("{\"itens\": [ quebrado ")]
    public void Resposta_ruim_devolve_nulo(string raw) => Assert.Null(SugestaoParser.Ler(raw));

    [Fact]
    public void Uma_unidade_so_mostra_a_observacao()
    {
        var i = Assert.Single(SugestaoParser.Ler("""
            {"itens":[{"descricao":"Aluguel do salão","categoria":"outros","quantidade":1,"unidade":"diária","precoUnitario":600,"observacao":"salão de festas do condomínio"}]}
            """)!);
        Assert.Equal(600m, i.ValorPrevisto);
        Assert.Equal("Salão de festas do condomínio.", i.Justificativa);
    }
}
