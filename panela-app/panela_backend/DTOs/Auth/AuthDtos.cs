using System.ComponentModel.DataAnnotations;

namespace Panela.Api.DTOs.Auth;

public record RegisterDto(
    [Required(ErrorMessage = "Nome é obrigatório")]
    [MaxLength(200)]
    string Nome,
    
    [Required(ErrorMessage = "Email é obrigatório")]
    [EmailAddress(ErrorMessage = "Email inválido")]
    [MaxLength(200)]
    string Email,
    
    [Required(ErrorMessage = "Password é obrigatória")]
    [MinLength(6, ErrorMessage = "Password deve ter no mínimo 6 caracteres")]
    string Password,
    
    [MaxLength(200)]
    string? ChavePix,

    /// <summary>Marcou "Li e aceito os Termos e a Política de Privacidade".</summary>
    bool AceitouTermos = false,

    [MaxLength(20)]
    string? VersaoTermos = null
);

/// <summary>"Continuar com Google": o ID token que o app recebeu do Google
/// e, quando a conta ainda não existe, o aceite dos Termos.</summary>
public record GoogleLoginDto(
    [Required] string IdToken,
    bool AceitouTermos = false,
    [MaxLength(20)] string? VersaoTermos = null
);

public record LoginDto(
    [Required(ErrorMessage = "Email é obrigatório")]
    [EmailAddress]
    string Email,
    
    [Required(ErrorMessage = "Password é obrigatória")]
    string Password
);

public record UserDto(
    Guid Id,
    string Nome,
    string Email,
    string? ChavePix,
    DateTime CreatedAt,
    DateTime? PasswordChangedAt
);

public record AuthResponseDto(
    string Token,
    UserDto User
);
/// <summary>
/// Cartão de uma pessoa (busca por e-mail e perfil). Relacao: voce, amigo,
/// enviado (você convidou), recebido (ela convidou você) ou nenhum.
/// ChavePix só vem pra amigo ou alguém de panela em comum.
/// </summary>
public record PessoaDto(
    Guid Id,
    string Nome,
    string Email,
    string Relacao,
    Guid? SolicitacaoId,
    int PanelasJuntas,
    DateTime? AmigosDesde,
    string? ChavePix,
    DateTime MembroDesde
);
