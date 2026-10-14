using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Panela.Api.Services.Notifications;

namespace Panela.Api.Controllers.Notifications;

[ApiController]
[Route("api/notifications")]
[Authorize]
public class NotificationsController : ControllerBase
{
    private readonly NotificationService _notifications;
    public NotificationsController(NotificationService notifications){ _notifications = notifications; }

    private Guid UserId => Guid.Parse(User.Claims.First(c => c.Type == "userId").Value);

    [HttpGet]
    public async Task<ActionResult> List([FromQuery] int limit = 50)
    {
        var list = await _notifications.ListAsync(UserId, Math.Clamp(limit, 1, 200));
        return Ok(list.Select(n => new { n.Id, n.Type, n.Message, n.IsRead, n.CreatedAt, n.GroupId, n.Valor, n.GrupoNome }));
    }

    [HttpGet("unread-count")]
    public async Task<ActionResult> UnreadCount()
    {
        var count = await _notifications.GetUnreadCountAsync(UserId);
        return Ok(new { count });
    }

    public record MarkReadDto(Guid[]? Ids);

    [HttpPost("mark-read")]
    public async Task<ActionResult> MarkRead([FromBody] MarkReadDto dto)
    {
        await _notifications.MarkReadAsync(UserId, dto.Ids);
        return Ok(new { ok = true });
    }

    public record DeviceDto(string Token, string? Platform);

    /// <summary>Registra o token de push (FCM) deste aparelho pro usuário logado.</summary>
    [HttpPost("devices")]
    public async Task<ActionResult> RegisterDevice([FromBody] DeviceDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Token) || dto.Token.Length > 512) return BadRequest(new { message = "Token inválido." });
        var platform = string.IsNullOrWhiteSpace(dto.Platform) ? "android" : dto.Platform.Trim().ToLowerInvariant();
        await _notifications.RegisterDeviceAsync(UserId, dto.Token.Trim(), platform.Length > 20 ? platform[..20] : platform);
        return Ok(new { ok = true });
    }

    /// <summary>Tira o token deste aparelho (logout).</summary>
    [HttpPost("devices/remove")]
    public async Task<ActionResult> UnregisterDevice([FromBody] DeviceDto dto)
    {
        if (string.IsNullOrWhiteSpace(dto.Token)) return BadRequest(new { message = "Token inválido." });
        await _notifications.UnregisterDeviceAsync(UserId, dto.Token.Trim());
        return Ok(new { ok = true });
    }
}
