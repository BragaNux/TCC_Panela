namespace Panela.Api.Tests;

/// <summary>Saldos e acerto sugerido (o núcleo do rateio).</summary>
public class CalculoTests
{
    [Fact]
    public async Task Saldos_conferidos_a_mao()
    {
        using var c = new Cenario();
        // Ana paga 300 dividido igual; Beto paga 90 em 30 + 30 + 30; Caio paga
        // 50 só dele. Esperado: Ana +170, Beto -40, Caio -130.
        await c.Gasto(c.Ana, "Picanha", 300);
        await c.Gasto(c.Beto, "Cerveja", 90, Cenario.Fixo((c.Ana, 30), (c.Beto, 30), (c.Caio, 30)));
        await c.Gasto(c.Caio, "Gelo", 50, Cenario.Fixo((c.Caio, 50)));

        var saldos = await c.Calc.CalcularSaldosAsync(c.Panela.Id);

        Assert.Equal(170m, saldos[c.Ana.Id]);
        Assert.Equal(-40m, saldos[c.Beto.Id]);
        Assert.Equal(-130m, saldos[c.Caio.Id]);
        Assert.Equal(0m, saldos.Values.Sum());
    }

    [Fact]
    public async Task Acerto_em_duas_transferencias_para_quem_pagou()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Picanha", 300);
        await c.Gasto(c.Beto, "Cerveja", 90, Cenario.Fixo((c.Ana, 30), (c.Beto, 30), (c.Caio, 30)));

        var ts = c.Calc.SimplificarTransacoes(await c.Calc.CalcularSaldosAsync(c.Panela.Id));

        Assert.Equal(2, ts.Count);
        Assert.Contains(ts, t => t.DevedorId == c.Caio.Id && t.CredorId == c.Ana.Id && t.Valor == 130m);
        Assert.Contains(ts, t => t.DevedorId == c.Beto.Id && t.CredorId == c.Ana.Id && t.Valor == 40m);
    }

    [Theory]
    [InlineData(new double[] { 50, -20, -30 })]
    [InlineData(new double[] { 120, -40, -40, -40 })]
    [InlineData(new double[] { 10.5, 20.25, -15.75, -15 })]
    [InlineData(new double[] { 100, 100, -50, -50, -50, -50 })]
    public void Acerto_zera_todo_mundo_com_no_maximo_n_menos_1_transferencias(double[] valores)
    {
        using var c = new Cenario();
        var saldos = valores.ToDictionary(_ => Guid.NewGuid(), v => (decimal)v);

        var ts = c.Calc.SimplificarTransacoes(saldos);

        Assert.True(ts.Count <= saldos.Count - 1, $"{ts.Count} transferências para {saldos.Count} pessoas");
        var depois = new Dictionary<Guid, decimal>(saldos);
        foreach (var t in ts)
        {
            Assert.True(t.Valor > 0);
            depois[t.DevedorId] += t.Valor;
            depois[t.CredorId] -= t.Valor;
        }
        Assert.All(depois.Values, v => Assert.Equal(0m, v));
    }

    [Fact]
    public void Ninguem_devendo_nao_gera_transferencia()
    {
        using var c = new Cenario();
        var ts = c.Calc.SimplificarTransacoes(new Dictionary<Guid, decimal> { [Guid.NewGuid()] = 0, [Guid.NewGuid()] = 0 });
        Assert.Empty(ts);
    }

    [Fact]
    public async Task Acerto_via_pix_quita_a_divida()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Pizza", 90);
        await c.Gasto(c.Beto, "Acerto Pix → Ana Prado", 30, Cenario.Fixo((c.Ana, 30)));

        var saldos = await c.Calc.CalcularSaldosAsync(c.Panela.Id);

        Assert.Equal(0m, saldos[c.Beto.Id]);
        Assert.Equal(30m, saldos[c.Ana.Id]);
        Assert.Equal(-30m, saldos[c.Caio.Id]);
    }

    [Fact]
    public async Task Saldo_do_inicio_conta_panela_encerrada_com_pendencia()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Pizza", 90);
        await c.Grupos.FinalizarAsync(c.Panela.Id);

        var resumo = await c.Calc.ObterSaldoConsolidadoUsuarioAsync(c.Caio.Id);

        Assert.Equal(-30m, resumo.SaldoLiquido);
        Assert.Single(resumo.Pendencias);
    }
}
