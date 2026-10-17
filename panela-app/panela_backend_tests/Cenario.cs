using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;
using Panela.Api.Data;
using Panela.Api.DTOs.Expenses;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Notifications;
using Panela.Api.Models.Auth;
using Panela.Api.Models.Groups;
using Panela.Api.Services.Expenses;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Notifications;
using Panela.Api.Services.Shared;

namespace Panela.Api.Tests;

/// <summary>
/// Banco em memória com uma panela de três pessoas (Ana, que criou, Beto e
/// Caio) e os serviços reais por cima. Sem chave do Firebase o push fica
/// desligado, então as notificações só vão pro banco.
/// </summary>
public sealed class Cenario : IDisposable
{
    public AppDbContext Db { get; }
    public CalculationService Calc { get; }
    public NotificationService Notificacoes { get; }
    public ExpenseService Despesas { get; }
    public GroupService Grupos { get; }

    public User Ana { get; }
    public User Beto { get; }
    public User Caio { get; }
    public Group Panela { get; }

    public Cenario()
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase($"panela-{Guid.NewGuid()}")
            .Options;
        Db = new AppDbContext(options);
        Calc = new CalculationService(Db);
        Notificacoes = new NotificationService(Db, new PushDispatcher(null!, NullLogger<PushDispatcher>.Instance));
        Despesas = new ExpenseService(Db, Notificacoes);
        Grupos = new GroupService(Db, Notificacoes, Calc);

        Ana = Pessoa("Ana Prado", "ana.pix@panela.test");
        Beto = Pessoa("Beto Lima");
        Caio = Pessoa("Caio Reis");
        Panela = new Group { Id = Guid.NewGuid(), Nome = "Churrasco", Descricao = "", CreatorId = Ana.Id };
        Db.Groups.Add(Panela);
        var t = DateTime.UtcNow;
        foreach (var (u, i) in new[] { Ana, Beto, Caio }.Select((u, i) => (u, i)))
        {
            Db.Members.Add(new Member { Id = Guid.NewGuid(), GroupId = Panela.Id, UserId = u.Id, Status = MemberStatus.Active, JoinedAt = t.AddSeconds(i) });
        }
        Db.SaveChanges();
    }

    private User Pessoa(string nome, string? pix = null)
    {
        var u = new User { Id = Guid.NewGuid(), Nome = nome, Email = $"{Guid.NewGuid():N}@panela.test", PasswordHash = "x", ChavePix = pix };
        Db.Users.Add(u);
        return u;
    }

    public Task<Expense> Gasto(User quem, string descricao, decimal valor,
        List<SplitDto>? splits = null, Guid? reserva = null, string? categoria = null)
        => Despesas.CriarAsync(Panela.Id, quem.Id, descricao, valor, DateTime.UtcNow, quem.Nome, splits, reserva, categoria);

    public static List<SplitDto> Fixo(params (User u, decimal v)[] cotas)
        => cotas.Select(c => new SplitDto(c.u.Id, "FixedAmount", c.v)).ToList();

    public List<Notification> NotificacoesDe(User u)
        => Db.Notifications.Where(n => n.UserId == u.Id).OrderBy(n => n.CreatedAt).ToList();

    public void Dispose() => Db.Dispose();
}
