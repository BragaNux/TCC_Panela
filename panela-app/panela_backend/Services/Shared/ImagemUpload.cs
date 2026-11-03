namespace Panela.Api.Services.Shared;

/// <summary>
/// Reconhece JPEG, PNG e WebP pelos primeiros bytes do arquivo (não pela
/// extensão nem pelo Content-Type, que o cliente escolhe). Usado na leitura de
/// cupom e nas fotos de perfil e de panela.
/// </summary>
public static class ImagemUpload
{
    /// <returns>O tipo MIME, ou null se não for uma dessas imagens.</returns>
    public static string? Tipo(byte[] b)
    {
        if (b.Length >= 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return "image/jpeg";
        if (b.Length >= 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47
            && b[4] == 0x0D && b[5] == 0x0A && b[6] == 0x1A && b[7] == 0x0A) return "image/png";
        if (b.Length >= 12 && b[0] == (byte)'R' && b[1] == (byte)'I' && b[2] == (byte)'F' && b[3] == (byte)'F'
            && b[8] == (byte)'W' && b[9] == (byte)'E' && b[10] == (byte)'B' && b[11] == (byte)'P') return "image/webp";
        return null;
    }
}
