using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Panela.Api.Models.Groups;

/// <summary>
/// Cabeçalho do planejamento prévio de uma panela (RF03). É opcional e
/// existe no máximo um por grupo; os "envelopes" de gasto ficam em
/// <see cref="ItemPlanejado"/>.
/// </summary>
public class PlanoEvento
{
    [Key]
    public Guid Id { get; set; }

    [Required]
    public Guid GroupId { get; set; }

    [ForeignKey(nameof(GroupId))]
    public Group Group { get; set; } = null!;

    public DateTime? DataPrevista { get; set; }

    /// <summary>Último dia do evento (viagem de vários dias); nulo = um dia só.</summary>
    public DateTime? DataFim { get; set; }

    [MaxLength(200)]
    public string? Local { get; set; }

    // Teto opcional definido pelo grupo. Se nulo, o "planejado" do
    // progresso é a soma dos ValorPrevisto dos itens.
    [Column(TypeName = "decimal(18,2)")]
    public decimal? OrcamentoTotal { get; set; }

    public DateTime CriadoEm { get; set; } = DateTime.UtcNow;

    public DateTime AtualizadoEm { get; set; } = DateTime.UtcNow;
}
