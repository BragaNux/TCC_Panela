using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Panela.Api.Models.Auth;
using Panela.Api.Models.Expenses;

namespace Panela.Api.Models.Groups;

/// <summary>
/// Um "envelope" do planejamento prévio (RF03): o que o grupo pretende
/// gastar com algo, quanto e quem fica responsável. Despesas reais podem
/// apontar pra um item via <see cref="Expense.ItemPlanejadoId"/>, o que
/// permite comparar planejado vs. realizado por envelope.
/// </summary>
public class ItemPlanejado
{
    [Key]
    public Guid Id { get; set; }

    [Required]
    public Guid GroupId { get; set; }

    [ForeignKey(nameof(GroupId))]
    public Group Group { get; set; } = null!;

    [Required]
    [MaxLength(200)]
    public string Descricao { get; set; } = "";

    // Conjunto fixo validado em PlanService.CategoriasValidas.
    [Required]
    [MaxLength(40)]
    public string Categoria { get; set; } = "outros";

    [Required]
    [Column(TypeName = "decimal(18,2)")]
    public decimal ValorPrevisto { get; set; }

    // Membro ativo da panela responsável por comprar/pagar o item.
    public Guid? ResponsavelUserId { get; set; }

    [ForeignKey(nameof(ResponsavelUserId))]
    public User? Responsavel { get; set; }

    public int Ordem { get; set; }

    public DateTime CriadoEm { get; set; } = DateTime.UtcNow;

    public ICollection<Expense> Despesas { get; set; } = new List<Expense>();
}
