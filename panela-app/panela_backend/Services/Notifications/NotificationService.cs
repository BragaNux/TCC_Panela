using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;
using Panela.Api.Models.Notifications;

namespace Panela.Api.Services.Notifications;

public class NotificationService
{
    private readonly AppDbContext _db;
    private readonly PushDispatcher _push;
    public NotificationService(AppDbContext db, PushDispatcher push){ _db = db; _push = push; }

    /// <param name="pushTitle">Título do push no lugar do padrão por tipo (ver <see cref="PushDispatcher.Compose"/>).</param>
    /// <param name="pushBody">Texto do push no lugar da mensagem salva.</param>
    public async Task<Notification> AddAsync(Guid userId, string type, string message, Guid? groupId = null, decimal? valor = null, string? grupoNome = null, string? pushTitle = null, string? pushBody = null)
    {
        var n = new Notification
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Type = type,
            Message = message,
            IsRead = false,
            CreatedAt = DateTime.UtcNow,
            GroupId = groupId,
            Valor = valor,
            GrupoNome = grupoNome
        };
        _db.Notifications.Add(n);
        await _db.SaveChangesAsync();

        // Também como push nos aparelhos da pessoa (fila em segundo plano:
        // não atrasa nem derruba quem gerou a notificação).
        var (title, body) = PushDispatcher.Compose(type, message, valor);
        title = pushTitle ?? title;
        body = pushBody ?? body;
        var data = new Dictionary<string, string> { ["type"] = type, ["notificationId"] = n.Id.ToString() };
        if (groupId is Guid g) data["groupId"] = g.ToString();
        // O app mostra o nome da panela embaixo do texto da notificação.
        if (!string.IsNullOrWhiteSpace(grupoNome)) data["grupoNome"] = grupoNome;
        _push.Enqueue(new PushDispatcher.PushJob(userId, title, body, data));
        return n;
    }

    /// <summary>
    /// Guarda o token FCM do aparelho pra [userId]. Se o token já era de
    /// outra conta (trocou de login no mesmo celular), passa pra esta.
    /// </summary>
    public async Task RegisterDeviceAsync(Guid userId, string token, string platform)
    {
        var existing = await _db.DeviceTokens.FirstOrDefaultAsync(d => d.Token == token);
        if (existing == null)
        {
            _db.DeviceTokens.Add(new DeviceToken
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                Token = token,
                Platform = platform,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow,
            });
        }
        else
        {
            existing.UserId = userId;
            existing.Platform = platform;
            existing.UpdatedAt = DateTime.UtcNow;
        }
        await _db.SaveChangesAsync();
    }

    /// <summary>Logout: o aparelho para de receber push desta conta.</summary>
    public async Task UnregisterDeviceAsync(Guid userId, string token)
    {
        await _db.DeviceTokens.Where(d => d.UserId == userId && d.Token == token).ExecuteDeleteAsync();
    }

    public async Task<int> GetUnreadCountAsync(Guid userId)
    {
        return await _db.Notifications.Where(n => n.UserId == userId && !n.IsRead).CountAsync();
    }

    public async Task<List<Notification>> ListAsync(Guid userId, int limit = 50)
    {
        return await _db.Notifications
            .Where(n => n.UserId == userId)
            .OrderByDescending(n => n.CreatedAt)
            .Take(limit)
            .ToListAsync();
    }

    public async Task MarkReadAsync(Guid userId, IEnumerable<Guid>? ids = null)
    {
        if (ids != null)
        {
            var toUpdate = await _db.Notifications.Where(n => n.UserId == userId && ids.Contains(n.Id)).ToListAsync();
            foreach (var n in toUpdate) n.IsRead = true;
        }
        else
        {
            await _db.Notifications.Where(n => n.UserId == userId && !n.IsRead).ExecuteUpdateAsync(setters => setters.SetProperty(n => n.IsRead, true));
        }
        await _db.SaveChangesAsync();
    }
}
