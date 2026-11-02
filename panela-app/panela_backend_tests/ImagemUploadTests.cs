using Panela.Api.Services.Shared;

namespace Panela.Api.Tests;

/// <summary>
/// Pente fino de segurança (02/11): a foto de perfil aceitava qualquer arquivo
/// e publicava como .jpg. O tipo agora vem dos primeiros bytes.
/// </summary>
public class ImagemUploadTests
{
    [Fact]
    public void ReconheceJpegPngEWebp()
    {
        Assert.Equal("image/jpeg", ImagemUpload.Tipo(new byte[] { 0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0, 0, 0, 0, 0 }));
        Assert.Equal("image/png", ImagemUpload.Tipo(new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0 }));
        Assert.Equal("image/webp", ImagemUpload.Tipo("RIFF\0\0\0\0WEBP"u8.ToArray()));
    }

    [Fact]
    public void RecusaTextoScriptEArquivoCurto()
    {
        Assert.Null(ImagemUpload.Tipo("<?php echo 1; ?>"u8.ToArray()));
        Assert.Null(ImagemUpload.Tipo("<svg onload=alert(1)>"u8.ToArray()));
        Assert.Null(ImagemUpload.Tipo(new byte[] { 0xFF }));
        Assert.Null(ImagemUpload.Tipo(Array.Empty<byte>()));
    }
}
