using System.ComponentModel.DataAnnotations;
using Panela.Api.Models.Expenses;
using Panela.Api.Models.Groups;

namespace Panela.Api.Models.Auth;
public class User
{
    [Key]
    public Guid Id { get; set; }
    
    [Required]
    [MaxLength(200)]
    public string Nome { get; set; } = "";
    
    [Required]
    [EmailAddress]
    [MaxLength(200)]
    public string Email { get; set; } = "";
    
    [Required]
    public string PasswordHash { get; set; } = "";
    
    [MaxLength(200)]
    public string? ChavePix { get; set; }
    
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? PasswordChangedAt { get; set; }

    /// <summary>Quando a pessoa aceitou os Termos de Uso e a Política de
    /// Privacidade (LGPD, art. 8º: consentimento demonstrável). Nulo em
    /// contas criadas antes do aceite existir.</summary>
    public DateTime? TermosAceitosEm { get; set; }

    /// <summary>Versão do texto aceito (ex.: "2026-10-29").</summary>
    [MaxLength(20)]
    public string? TermosVersao { get; set; }

    // Relacionamentos
    public ICollection<Group> GroupsCreated { get; set; } = new List<Group>();
    public ICollection<Member> Memberships { get; set; } = new List<Member>();
    public ICollection<Expense> ExpensesPaid { get; set; } = new List<Expense>();
}