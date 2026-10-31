using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Panela.Api.Models.Auth;
using Panela.Api.Models.Expenses;

namespace Panela.Api.Models.Groups;
public class Group
{
    [Key]
    public Guid Id { get; set; }
    
    [Required]
    [MaxLength(200)]
    public string Nome { get; set; } = "";
    
    [MaxLength(500)]
    public string? Descricao { get; set; }
    
    [Required]
    public Guid CreatorId { get; set; }
    
    [ForeignKey(nameof(CreatorId))]
    public User Creator { get; set; } = null!;
    
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    
    // Alias para compatibilidade com o código existente
    public DateTime CriadoEm => CreatedAt;
    
    // Campos de finalização (adicionados conforme protótipo)
    public bool Finalizado { get; set; } = false;
    
    public DateTime? FinalizadoEm { get; set; }

    /// <summary>Quando a foto da panela foi trocada; nulo = sem foto. Vira o ?v= da URL.</summary>
    public DateTime? FotoEm { get; set; }
    
    // Relacionamentos
    public ICollection<Member> Members { get; set; } = new List<Member>();
    public ICollection<Expense> Expenses { get; set; } = new List<Expense>();

    // Planejamento prévio (RF03) — opcional, no máximo um por panela
    public PlanoEvento? Plano { get; set; }
    public ICollection<ItemPlanejado> ItensPlanejados { get; set; } = new List<ItemPlanejado>();
}