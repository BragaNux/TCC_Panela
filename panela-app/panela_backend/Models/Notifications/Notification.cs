using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Panela.Api.Models.Auth;

namespace Panela.Api.Models.Notifications;

public class Notification
{
    [Key]
    public Guid Id { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [ForeignKey(nameof(UserId))]
    public User User { get; set; } = null!;

    [Required]
    [MaxLength(50)]
    public string Type { get; set; } = "general";

    [Required]
    [MaxLength(500)]
    public string Message { get; set; } = "";

    public bool IsRead { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public Guid? GroupId { get; set; }

    /// <summary>
    /// Impacto financeiro pro destinatário, em reais (ex.: a cota dele numa
    /// despesa nova). Nulo quando a notificação não tem valor associado.
    /// </summary>
    [Column(TypeName = "decimal(18,2)")]
    public decimal? Valor { get; set; }

    /// <summary>
    /// Nome da panela no momento da notificação (desnormalizado pra tela
    /// "Novidades" não precisar buscar o grupo nem fazer regex na mensagem).
    /// </summary>
    [MaxLength(200)]
    public string? GrupoNome { get; set; }
}
