using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Panela.Api.Models.Auth;

namespace Panela.Api.Models.Notifications;

/// <summary>
/// Token do Firebase Cloud Messaging de um aparelho logado. Um usuário pode
/// ter vários (celular + emulador); um token pertence a um usuário só (quem
/// entrar por último no aparelho fica com ele). Some no logout ou quando o
/// FCM avisa que o token não vale mais.
/// </summary>
public class DeviceToken
{
    [Key]
    public Guid Id { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [ForeignKey(nameof(UserId))]
    public User User { get; set; } = null!;

    [Required]
    [MaxLength(512)]
    public string Token { get; set; } = "";

    [MaxLength(20)]
    public string Platform { get; set; } = "android";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
