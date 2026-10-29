using Microsoft.Extensions.Configuration;
using Panela.Api.Services.Auth;

namespace Panela.Api.Tests;

/// <summary>"Continuar com Google": a regra de conta, com o token já conferido.</summary>
public class GoogleLoginTests
{
    private static AuthService Servico(Cenario c) => new(c.Db, new ConfigurationBuilder().Build());

    [Fact]
    public async Task Email_que_ja_tem_conta_entra_nela_sem_criar_outra()
    {
        using var c = new Cenario();
        var antes = c.Db.Users.Count();

        var r = await Servico(c).LoginWithGoogleAsync(new GoogleIdentity(c.Ana.Email, "Ana do Google", true), false, null);

        Assert.Equal(c.Ana.Id, r.User.Id);
        Assert.Equal(c.Ana.Nome, r.User.Nome);
        Assert.False(string.IsNullOrEmpty(r.Token));
        Assert.Equal(antes, c.Db.Users.Count());
    }

    [Fact]
    public async Task Email_com_maiusculas_diferentes_e_a_mesma_conta()
    {
        using var c = new Cenario();
        var r = await Servico(c).LoginWithGoogleAsync(new GoogleIdentity(c.Beto.Email.ToUpperInvariant(), "Beto", true), false, null);
        Assert.Equal(c.Beto.Id, r.User.Id);
    }

    [Fact]
    public async Task Conta_nova_sem_aceite_dos_termos_nao_e_criada()
    {
        using var c = new Cenario();
        var antes = c.Db.Users.Count();

        await Assert.ThrowsAsync<TermosNecessariosException>(() =>
            Servico(c).LoginWithGoogleAsync(new GoogleIdentity("nova@gmail.com", "Nova Pessoa", true), false, null));
        Assert.Equal(antes, c.Db.Users.Count());
    }

    [Fact]
    public async Task Conta_nova_com_aceite_grava_quando_e_a_versao()
    {
        using var c = new Cenario();

        var r = await Servico(c).LoginWithGoogleAsync(new GoogleIdentity("nova@gmail.com", "Nova Pessoa", true), true, "2026-10-29");

        var user = c.Db.Users.Single(u => u.Id == r.User.Id);
        Assert.Equal("Nova Pessoa", user.Nome);
        Assert.Equal("2026-10-29", user.TermosVersao);
        Assert.NotNull(user.TermosAceitosEm);
    }

    [Fact]
    public async Task Email_do_google_nao_verificado_e_recusado()
    {
        using var c = new Cenario();
        await Assert.ThrowsAsync<InvalidOperationException>(() =>
            Servico(c).LoginWithGoogleAsync(new GoogleIdentity(c.Ana.Email, "Ana", false), true, "2026-10-29"));
    }
}
