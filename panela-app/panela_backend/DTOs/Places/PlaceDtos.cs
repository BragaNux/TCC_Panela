namespace Panela.Api.DTOs.Places;

/// <summary>Um lugar sugerido pra busca do "Local" do evento.</summary>
/// <param name="Nome">Nome do lugar ou endereço ("Parque Farroupilha").</param>
/// <param name="Detalhe">Onde fica ("Farroupilha, Porto Alegre, Rio Grande do Sul"), ou null.</param>
/// <param name="Texto">O que vai pro campo ao escolher ("Parque Farroupilha, Porto Alegre").</param>
public record PlaceSuggestionDto(string Nome, string? Detalhe, string Texto);
