using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Panela.Api.Models.Auth;
using Panela.Api.Models.Groups;

namespace Panela.Api.Models.Expenses;
public class Expense
{
    [Key]
    public Guid Id { get; set; }
    
    [Required]
    public Guid GroupId { get; set; }
    
    [ForeignKey(nameof(GroupId))]
    public Group Group { get; set; } = null!;
    
    [Required]
    public Guid PayerId { get; set; }
    
    [ForeignKey(nameof(PayerId))]
    public User Payer { get; set; } = null!;
    
    // Campo desnormalizado conforme protótipo (para performance)
    [Required]
    [MaxLength(200)]
    public string PagadorNome { get; set; } = "";
    
    [Required]
    [MaxLength(300)]
    public string Descricao { get; set; } = "";
    
    [Required]
    [Column(TypeName = "decimal(18,2)")]
    public decimal Amount { get; set; }
    
    public DateTime Date { get; set; } = DateTime.UtcNow;
    
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Vínculo opcional com um envelope do planejamento prévio (RF03).
    // Se o item for apagado, a despesa continua e o vínculo vira null.
    public Guid? ItemPlanejadoId { get; set; }

    [ForeignKey(nameof(ItemPlanejadoId))]
    public ItemPlanejado? ItemPlanejado { get; set; }

    // Categoria do gasto (mesmo conjunto de PlanService.CategoriasValidas).
    // Vem do app (escolhida, inferida pela descrição ou pela IA) ou, sem
    // isso, da reserva vinculada. Nulo nas despesas antigas.
    [MaxLength(40)]
    public string? Categoria { get; set; }

    // Relacionamentos
    public ICollection<Split> Splits { get; set; } = new List<Split>();
}