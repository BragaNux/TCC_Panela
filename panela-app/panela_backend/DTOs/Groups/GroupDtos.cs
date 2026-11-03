using System.ComponentModel.DataAnnotations;

namespace Panela.Api.DTOs.Groups;

// Limites (pente fino de segurança, 02/11): tamanhos iguais aos das colunas
// do banco e teto de valor. Antes o excesso virava erro 500.
public record CriarGrupoDto(
    [StringLength(200, ErrorMessage = "O nome da panela pode ter no máximo 200 caracteres.")] string Nome,
    [StringLength(500, ErrorMessage = "A descrição da panela pode ter no máximo 500 caracteres.")] string Descricao,
    [MaxLength(100, ErrorMessage = "Dá pra convidar no máximo 100 pessoas de uma vez.")] List<Guid>? MembrosUserIds
);

public record AtualizarGrupoDto(
    [StringLength(200, ErrorMessage = "O nome da panela pode ter no máximo 200 caracteres.")] string Nome,
    [StringLength(500, ErrorMessage = "A descrição da panela pode ter no máximo 500 caracteres.")] string Descricao
);

public record GrupoDto(
    Guid Id,
    string Nome,
    string Descricao,
    Guid CreatorId,
    bool Finalizado,
    DateTime? FinalizadoEm,
    DateTime CriadoEm,
    string? FotoUrl = null
);

public record EntrarGrupoDto(Guid GroupId);
public record AdicionarMembroDto(Guid UserId);
