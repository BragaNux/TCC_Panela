using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.Controllers.Expenses;
using Panela.Api.DTOs.Expenses;
using Panela.Api.Models.Auth;
using Panela.Api.Models.Groups;

namespace Panela.Api.Tests;

/// <summary>
/// Ler uma despesa (GET /api/expenses/{id}) e editar (PUT), pedido da banca
/// pra fechar o CRUD. Passa pelo controller de verdade, com o usuário logado
/// simulado, pra conferir status e o JSON que o app recebe.
/// </summary>
public class ExpenseEditTests
{
    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);

    private static ExpensesController Api(Cenario c, User quem) => new(c.Despesas, c.Grupos)
    {
        ControllerContext = new ControllerContext
        {
            HttpContext = new DefaultHttpContext
            {
                User = new ClaimsPrincipal(new ClaimsIdentity(new[] { new Claim("userId", quem.Id.ToString()) }, "teste"))
            }
        }
    };

    private static int Status(ActionResult r) => r switch
    {
        ObjectResult o => o.StatusCode ?? 200,
        StatusCodeResult s => s.StatusCode,
        _ => throw new InvalidOperationException(r.GetType().Name)
    };

    // Mesmo JSON (camelCase) que sai pela API.
    private static JsonElement Corpo(ActionResult r) => JsonSerializer.SerializeToElement(((ObjectResult)r).Value, Web);

    private static string? Mensagem(ActionResult r) => Corpo(r).GetProperty("message").GetString();

    private static AtualizarDespesaDto Edicao(string descricao, decimal valor, List<SplitDto>? splits = null)
        => new(descricao, valor, null, splits);

    private static Dictionary<Guid, decimal> Cotas(Cenario c, Guid expenseId)
        => c.Db.Splits.Where(s => s.ExpenseId == expenseId).ToDictionary(s => s.Member.UserId, s => s.ShareValue);

    [Fact]
    public async Task Editar_valor_e_descricao_refaz_a_divisao_igual_com_o_centavo_para_quem_pagou()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);

        var r = await Api(c, c.Beto).Atualizar(e.Id, Edicao("Pizza e refri", 100));

        Assert.Equal(200, Status(r));
        var corpo = Corpo(r);
        Assert.Equal("Pizza e refri", corpo.GetProperty("descricao").GetString());
        Assert.Equal(100m, corpo.GetProperty("amount").GetDecimal());
        Assert.Equal(c.Panela.Id, corpo.GetProperty("groupId").GetGuid());
        Assert.Equal(c.Ana.Id, corpo.GetProperty("payerId").GetGuid());

        var cotas = Cotas(c, e.Id);
        Assert.Equal(3, cotas.Count);
        Assert.Equal(100m, cotas.Values.Sum());
        Assert.Equal(33.34m, cotas[c.Ana.Id]);
        Assert.Equal(33.33m, cotas[c.Beto.Id]);
        Assert.Equal(33.33m, cotas[c.Caio.Id]);

        var saldos = await c.Calc.CalcularSaldosAsync(c.Panela.Id);
        Assert.Equal(66.66m, saldos[c.Ana.Id]);
        Assert.Equal(-33.33m, saldos[c.Beto.Id]);
        Assert.Equal(-33.33m, saldos[c.Caio.Id]);
        Assert.Equal(0m, saldos.Values.Sum());
    }

    [Fact]
    public async Task Trocar_a_divisao_entre_membros_substitui_as_cotas_antigas()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Carne", 300);

        var r = await Api(c, c.Ana).Atualizar(e.Id, Edicao("Carne", 300, Cenario.Fixo((c.Ana, 100), (c.Beto, 200))));

        Assert.Equal(200, Status(r));
        var cotas = Cotas(c, e.Id);
        Assert.Equal(2, cotas.Count);
        Assert.False(cotas.ContainsKey(c.Caio.Id));
        Assert.Equal(200m, cotas[c.Beto.Id]);
        var saldos = await c.Calc.CalcularSaldosAsync(c.Panela.Id);
        Assert.Equal(200m, saldos[c.Ana.Id]);
        Assert.Equal(-200m, saldos[c.Beto.Id]);
        Assert.Equal(0m, saldos[c.Caio.Id]);
    }

    [Fact]
    public async Task Divisao_que_nao_fecha_com_o_novo_valor_e_recusada_sem_mexer_na_despesa()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Carne", 300);

        var r = await Api(c, c.Ana).Atualizar(e.Id, Edicao("Carne", 400, Cenario.Fixo((c.Ana, 100), (c.Beto, 200))));

        Assert.Equal(400, Status(r));
        Assert.Contains("não fecha", Mensagem(r));
        Assert.Equal(300m, c.Db.Expenses.Single(x => x.Id == e.Id).Amount);
        Assert.Equal(3, Cotas(c, e.Id).Count);
    }

    [Fact]
    public async Task Quem_nao_e_membro_recebe_403_no_get_e_no_put()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);
        var estranha = new User { Id = Guid.NewGuid(), Nome = "Estranha", Email = "x@x", PasswordHash = "x" };
        c.Db.Users.Add(estranha);
        await c.Db.SaveChangesAsync();

        var get = await Api(c, estranha).Obter(e.Id);
        var put = await Api(c, estranha).Atualizar(e.Id, Edicao("Invadida", 1));

        Assert.Equal(403, Status(get));
        Assert.Equal(403, Status(put));
        Assert.Equal("Você não é membro desta panela", Mensagem(put));
        Assert.Equal("Pizza", c.Db.Expenses.Single(x => x.Id == e.Id).Descricao);
    }

    [Fact]
    public async Task Despesa_que_nao_existe_da_404()
    {
        using var c = new Cenario();
        Assert.Equal(404, Status(await Api(c, c.Ana).Obter(Guid.NewGuid())));
        Assert.Equal(404, Status(await Api(c, c.Ana).Atualizar(Guid.NewGuid(), Edicao("X", 10))));
    }

    [Fact]
    public async Task Valor_zero_ou_negativo_da_400()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);

        var r = await Api(c, c.Ana).Atualizar(e.Id, Edicao("Pizza", 0));

        Assert.Equal(400, Status(r));
        Assert.Equal("Valor deve ser positivo", Mensagem(r));
    }

    [Fact]
    public async Task Grupo_finalizado_nao_aceita_edicao()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);
        await c.Grupos.FinalizarAsync(c.Panela.Id);

        var r = await Api(c, c.Ana).Atualizar(e.Id, Edicao("Pizza", 120));

        Assert.Equal(400, Status(r));
        Assert.Equal("Não é possível editar despesas em grupo finalizado", Mensagem(r));
        Assert.Equal(90m, c.Db.Expenses.Single(x => x.Id == e.Id).Amount);
    }

    [Fact]
    public async Task Acerto_nao_pode_ser_editado()
    {
        using var c = new Cenario();
        await c.Gasto(c.Ana, "Carne", 300);
        var acerto = await c.Gasto(c.Beto, "Acerto Pix → Ana Prado", 100, Cenario.Fixo((c.Ana, 100)));

        var r = await Api(c, c.Beto).Atualizar(acerto.Id, Edicao("Acerto Pix → Ana Prado", 50, Cenario.Fixo((c.Ana, 50))));

        Assert.Equal(400, Status(r));
        Assert.Equal("Acertos não podem ser editados. Apague e registre de novo.", Mensagem(r));
        Assert.Equal(100m, c.Db.Expenses.Single(x => x.Id == acerto.Id).Amount);
    }

    [Fact]
    public async Task Nao_da_para_renomear_uma_despesa_para_acerto()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);

        var r = await Api(c, c.Ana).Atualizar(e.Id, Edicao("  Acerto Pix → Beto Lima", 90));

        Assert.Equal(400, Status(r));
        Assert.Contains("Acerto Pix", Mensagem(r));
        Assert.Equal("Pizza", c.Db.Expenses.Single(x => x.Id == e.Id).Descricao);
    }

    [Fact]
    public async Task O_pagador_nao_muda_quando_outro_membro_edita()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);

        var r = await Api(c, c.Caio).Atualizar(e.Id, Edicao("Pizza grande", 120));

        Assert.Equal(200, Status(r));
        var salva = c.Db.Expenses.Single(x => x.Id == e.Id);
        Assert.Equal(c.Ana.Id, salva.PayerId);
        Assert.Equal(c.Ana.Nome, salva.PagadorNome);
        Assert.Equal(c.Ana.Nome, Corpo(r).GetProperty("pagadorNome").GetString());
        // Quem pagou continua com o crédito: +120 - 40.
        Assert.Equal(80m, (await c.Calc.CalcularSaldosAsync(c.Panela.Id))[c.Ana.Id]);
    }

    [Fact]
    public async Task Get_devolve_splits_que_reenviados_mantem_a_mesma_divisao()
    {
        using var c = new Cenario();
        var reserva = new ItemPlanejado { Id = Guid.NewGuid(), GroupId = c.Panela.Id, Descricao = "Bebidas", Categoria = "bebida", ValorPrevisto = 500 };
        c.Db.ItensPlanejados.Add(reserva);
        await c.Db.SaveChangesAsync();
        var splits = new List<SplitDto>
        {
            new(c.Ana.Id, "Percentage", 25m),
            new(c.Beto.Id, "Percentage", 75m),
        };
        var e = await c.Gasto(c.Ana, "Cerveja", 100, splits, reserva.Id, "bebida");

        var get = await Api(c, c.Beto).Obter(e.Id);

        Assert.Equal(200, Status(get));
        var corpo = Corpo(get);
        Assert.Equal(e.Id, corpo.GetProperty("id").GetGuid());
        Assert.Equal(c.Panela.Id, corpo.GetProperty("groupId").GetGuid());
        Assert.Equal("Cerveja", corpo.GetProperty("descricao").GetString());
        Assert.Equal(100m, corpo.GetProperty("amount").GetDecimal());
        Assert.Equal(c.Ana.Id, corpo.GetProperty("payerId").GetGuid());
        Assert.Equal(c.Ana.Nome, corpo.GetProperty("pagadorNome").GetString());
        Assert.Equal(reserva.Id, corpo.GetProperty("itemPlanejadoId").GetGuid());
        Assert.Equal("bebida", corpo.GetProperty("categoria").GetString());
        Assert.False(corpo.GetProperty("ehAcerto").GetBoolean());
        Assert.True(corpo.TryGetProperty("date", out _));

        var devolvidos = corpo.GetProperty("splits").Deserialize<List<SplitDto>>(Web)!;
        Assert.Equal(2, devolvidos.Count);
        Assert.Contains(devolvidos, s => s.UserId == c.Beto.Id && s.Mode == "Percentage" && s.ShareValue == 75m);
        var antes = Cotas(c, e.Id);

        var put = await Api(c, c.Beto).Atualizar(e.Id, new AtualizarDespesaDto(
            corpo.GetProperty("descricao").GetString()!, corpo.GetProperty("amount").GetDecimal(), null, devolvidos,
            corpo.GetProperty("itemPlanejadoId").GetGuid(), corpo.GetProperty("categoria").GetString()));

        Assert.Equal(200, Status(put));
        Assert.Equal(antes, Cotas(c, e.Id));
        Assert.All(c.Db.Splits.Where(s => s.ExpenseId == e.Id), s => Assert.Equal(Panela.Api.Models.Expenses.SplitMode.Percentage, s.Mode));
        var salva = c.Db.Expenses.Single(x => x.Id == e.Id);
        Assert.Equal(reserva.Id, salva.ItemPlanejadoId);
        Assert.Equal("bebida", salva.Categoria);
    }

    [Fact]
    public async Task Get_de_divisao_igual_padrao_tambem_volta_igual_ao_reenviar()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 100);

        var devolvidos = Corpo(await Api(c, c.Caio).Obter(e.Id)).GetProperty("splits").Deserialize<List<SplitDto>>(Web)!;
        Assert.Equal(3, devolvidos.Count);
        Assert.All(devolvidos, s => Assert.Equal("Equal", s.Mode));
        var antes = Cotas(c, e.Id);

        var put = await Api(c, c.Caio).Atualizar(e.Id, Edicao("Pizza", 100, devolvidos));

        Assert.Equal(200, Status(put));
        Assert.Equal(antes, Cotas(c, e.Id));
    }

    [Fact]
    public async Task Get_de_acerto_marca_ehAcerto()
    {
        using var c = new Cenario();
        var acerto = await c.Gasto(c.Beto, "Acerto Pix → Ana Prado", 30, Cenario.Fixo((c.Ana, 30)));

        Assert.True(Corpo(await Api(c, c.Ana).Obter(acerto.Id)).GetProperty("ehAcerto").GetBoolean());
    }

    [Fact]
    public async Task Edicao_avisa_os_outros_membros_e_nao_quem_editou()
    {
        using var c = new Cenario();
        var e = await c.Gasto(c.Ana, "Pizza", 90);

        await Api(c, c.Beto).Atualizar(e.Id, Edicao("Pizza grande", 120, Cenario.Fixo((c.Ana, 60), (c.Beto, 60))));

        Assert.DoesNotContain(c.NotificacoesDe(c.Beto), n => n.Type == "expense_updated");
        var daAna = Assert.Single(c.NotificacoesDe(c.Ana), n => n.Type == "expense_updated");
        Assert.Equal("Despesa editada em 'Churrasco': Pizza grande, por Beto Lima", daAna.Message);
        Assert.Equal(60m, daAna.Valor);
        // Caio saiu da divisão: é avisado, sem cota.
        var doCaio = Assert.Single(c.NotificacoesDe(c.Caio), n => n.Type == "expense_updated");
        Assert.Null(doCaio.Valor);
        Assert.DoesNotContain((char)0x2014, daAna.Message);
    }
}
