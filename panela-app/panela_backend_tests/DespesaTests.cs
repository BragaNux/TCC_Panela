using Panela.Api.Models.Groups;

namespace Panela.Api.Tests;

/// <summary>Regras de lançamento: divisão, cotas, notificações, alertas e categoria.</summary>
public class DespesaTests
{
    [Fact]
    public async Task Divisao_igual_fecha_no_centavo()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 100);

        var cotas = c.Db.Splits.Where(s => s.ExpenseId == e.Id).Select(s => s.ShareValue).ToList();

        Assert.Equal(3, cotas.Count);
        Assert.Equal(100m, cotas.Sum());
        Assert.All(cotas, v => Assert.InRange(v, 33.33m, 33.34m));
        // O centavo que sobra fica com quem pagou.
        var daAna = c.Db.Splits.Single(s => s.ExpenseId == e.Id && s.Member.UserId == c.Ana.Id).ShareValue;
        Assert.Equal(33.34m, daAna);
    }

    [Fact]
    public async Task Cota_zerada_nao_e_participacao()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Caio, "Gelo", 50, Cenario.Fixo((c.Caio, 50), (c.Ana, 0)));

        Assert.Single(c.Db.Splits.Where(s => s.ExpenseId == e.Id));
    }

    [Fact]
    public async Task Divisao_so_com_zeros_e_recusada()
    {
        using var c = new Cenario();
        await Assert.ThrowsAsync<InvalidOperationException>(() => c.Gasto(c.Ana, "Nada", 20, Cenario.Fixo((c.Beto, 0))));
    }

    [Fact]
    public async Task Cota_para_quem_nao_e_membro_e_recusada()
    {
        using var c = new Cenario();
        var estranha = new Panela.Api.Models.Auth.User { Id = Guid.NewGuid(), Nome = "Estranha", Email = "x@x", PasswordHash = "x" };
        c.Db.Users.Add(estranha);
        await c.Db.SaveChangesAsync();
        await Assert.ThrowsAsync<InvalidOperationException>(() => c.Gasto(c.Ana, "X", 20, Cenario.Fixo((estranha, 20))));
    }

    [Fact]
    public async Task Avisa_so_quem_entrou_na_divisao_com_a_propria_cota()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Picanha", 300);
        await c.Gasto(c.Caio, "Gelo", 50, Cenario.Fixo((c.Caio, 50)));

        var beto = c.NotificacoesDe(c.Beto).Where(n => n.Type == "new_expense").ToList();
        Assert.Single(beto);
        Assert.Equal(100m, beto[0].Valor);
        Assert.DoesNotContain(c.NotificacoesDe(c.Ana), n => n.Type == "new_expense");
    }

    [Fact]
    public async Task Alerta_de_reserva_em_80_e_ao_passar_de_100_sem_repetir()
    {
        using var c = new Cenario();
        var reserva = new ItemPlanejado { Id = Guid.NewGuid(), GroupId = c.Panela.Id, Descricao = "Bebidas", Categoria = "bebida", ValorPrevisto = 100 };
        c.Db.ItensPlanejados.Add(reserva);
        // Orçamento alto pra só a reserva cruzar os marcos.
        c.Db.PlanosEvento.Add(new PlanoEvento { Id = Guid.NewGuid(), GroupId = c.Panela.Id, OrcamentoTotal = 10_000 });
        await c.Db.SaveChangesAsync();
        List<string> Alertas() => c.NotificacoesDe(c.Beto).Where(n => n.Type == "budget_alert").Select(n => n.Message).ToList();

        await c.Gasto(c.Ana, "Cerveja", 70, reserva: reserva.Id);
        Assert.Empty(Alertas());
        await c.Gasto(c.Ana, "Refri", 15, reserva: reserva.Id);
        Assert.Single(Alertas());
        Assert.Contains("chegou a 85%", Alertas()[0]);
        await c.Gasto(c.Ana, "Gelo", 20, reserva: reserva.Id);
        Assert.Equal(2, Alertas().Count);
        Assert.Contains("passou do previsto", Alertas()[1]);
        await c.Gasto(c.Ana, "Copos", 5, reserva: reserva.Id);
        Assert.Equal(2, Alertas().Count);
    }

    [Fact]
    public async Task Acerto_via_pix_nao_dispara_alerta()
    {
        using var c = new Cenario();
        c.Db.PlanosEvento.Add(new PlanoEvento { Id = Guid.NewGuid(), GroupId = c.Panela.Id, OrcamentoTotal = 100 });
        await c.Db.SaveChangesAsync();

        await c.Gasto(c.Beto, "Acerto Pix → Ana Prado", 500, Cenario.Fixo((c.Ana, 500)));

        Assert.Empty(c.Db.Notifications.Where(n => n.Type == "budget_alert"));
    }

    [Fact]
    public async Task Categoria_invalida_herda_a_da_reserva_ou_fica_vazia()
    {
        using var c = new Cenario();
        var reserva = new ItemPlanejado { Id = Guid.NewGuid(), GroupId = c.Panela.Id, Descricao = "Carne", Categoria = "comida", ValorPrevisto = 300 };
        c.Db.ItensPlanejados.Add(reserva);
        await c.Db.SaveChangesAsync();

        var comReserva = await c.Gasto(c.Ana, "Picanha", 10, reserva: reserva.Id, categoria: "xyz");
        var semReserva = await c.Gasto(c.Ana, "Outra", 10, categoria: "xyz");
        var valida = await c.Gasto(c.Ana, "Uber", 10, categoria: "TRANSPORTE");

        Assert.Equal("comida", comReserva.Categoria);
        Assert.Null(semReserva.Categoria);
        Assert.Equal("transporte", valida.Categoria);
    }

    [Fact]
    public async Task Reserva_de_outra_panela_e_recusada()
    {
        using var c = new Cenario();
        var deOutra = new ItemPlanejado { Id = Guid.NewGuid(), GroupId = Guid.NewGuid(), Descricao = "X", Categoria = "outros", ValorPrevisto = 10 };
        c.Db.ItensPlanejados.Add(deOutra);
        await c.Db.SaveChangesAsync();

        await Assert.ThrowsAsync<InvalidOperationException>(() => c.Gasto(c.Ana, "X", 5, reserva: deOutra.Id));
    }
}
