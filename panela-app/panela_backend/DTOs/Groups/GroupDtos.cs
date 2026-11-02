using System.ComponentModel.DataAnnotations;

namespace Panela.Api.DTOs.Groups;

// Limites (pente fino de segurança, 02/11): tamanhos iguais aos das colunas
// do banco e teto de valor. Antes o excesso virava erro 500.
public record CriarGrupoDto(
    [StringLength(200)] string Nome,
    [StringLength(500)] string Descricao,
    [MaxLength(100)] List<Guid>? MembrosUserIds
);

public record AtualizarGrupoDto(
    [StringLength(200)] string Nome,
    [StringLength(500)] string Descricao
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
