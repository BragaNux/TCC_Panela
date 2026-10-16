namespace Panela.Api.Services.Shared;

/// <summary>
/// Categoria pela descrição, com as mesmas palavras-chave do app
/// (<c>categoryKeyForDescription</c> em <c>spend_categories.dart</c>). Serve
/// para despesas antigas, gravadas antes de a categoria existir.
/// </summary>
public static class CategoriaInferida
{
    // A ordem só desempata descrições mistas ("carne e cerveja").
    private static readonly (string Categoria, string[] Palavras)[] Mapa =
    {
        ("bebida", new[] { "bebida", "suco", "refri", "cerveja", "vinho", "água", "agua", "gelo", "drink", "chopp", "chope" }),
        ("comida", new[] { "carne", "churrasco", "carvão", "carvao", "picanha", "linguiça", "linguica", "frango", "açougue", "acougue",
            "comida", "bolo", "salgad", "doce", "pizza", "lanche", "jantar", "almoço", "almoco", "restaurante",
            "hamburg", "sushi", "café", "cafe", "sobremesa" }),
        ("mercado", new[] { "mercado", "compra", "feira", "padaria", "hortifruti", "atacad" }),
        ("transporte", new[] { "uber", "táxi", "taxi", "gasolina", "combust", "pedágio", "pedagio", "ônibus", "onibus", "passagem",
            "transporte", "estacionamento", "carro" }),
        ("hospedagem", new[] { "hotel", "pousada", "airbnb", "hospedagem", "hostel", "diária", "diaria", "chalé", "chale" }),
        ("ingresso", new[] { "ingresso", "show", "entrada", "ticket", "cinema", "teatro", "balada" }),
    };

    public static string? Da(string descricao)
    {
        var d = descricao.ToLowerInvariant();
        foreach (var (categoria, palavras) in Mapa)
        {
            if (palavras.Any(d.Contains)) return categoria;
        }
        return null;
    }
}
