using System.Globalization;

namespace Panela.Api.Services.Shared;

/// <summary>Formatação de texto que vai pra pessoa (notificações, push).</summary>
public static class Formato
{
    private static readonly CultureInfo PtBr = CultureInfo.GetCultureInfo("pt-BR");

    /// <summary>
    /// "R$ 1.234,50" (sempre positivo; o sinal vai no texto), com espaço
    /// inseparável pra "R$" nunca ficar sozinho no fim da linha.
    /// </summary>
    public static string Reais(decimal valor) => "R$ " + Math.Abs(valor).ToString("N2", PtBr);
}
