using Microsoft.AspNetCore.Mvc;
using Panela.Api.DTOs.Auth;
using Panela.Api.Services.Auth;
using Panela.Api.Services.Shared;
using Panela.Api.Models.Auth;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using System.IO;
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Caching.Memory;
using System.Security.Cryptography;
using Panela.Api.Data;

namespace Panela.Api.Controllers.Auth;

[ApiController]
[Route("api/auth")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;
    private readonly AppDbContext _db;
    private readonly EmailService _emailService;
    private readonly IGoogleTokenValidator _google;
    private readonly IMemoryCache _cache;
    private readonly IWebHostEnvironment _env;
    private readonly ILogger<AuthController> _log;

    /// <summary>Tentativas erradas de código antes de o código ser invalidado.</summary>
    public const int TentativasDeCodigo = 5;

    /// <summary>Mesma resposta exista ou não a conta: não dá pra descobrir quem usa o app.</summary>
    public const string RespostaEsqueciSenha = "Se existe uma conta com este email, enviaremos um código";

    public AuthController(IAuthService authService, AppDbContext db, EmailService emailService, IGoogleTokenValidator google,
        IMemoryCache cache, IWebHostEnvironment env, ILogger<AuthController> log)
    {
        _authService = authService;
        _db = db;
        _emailService = emailService;
        _google = google;
        _cache = cache;
        _env = env;
        _log = log;
    }

    /// <summary>
    /// "Continuar com Google". 401 se o token não vale; 409 com
    /// <c>code = "termos_necessarios"</c> quando a conta ainda não existe e
    /// falta o aceite dos Termos (o app mostra os Termos e repete).
    /// </summary>
    [HttpPost("google")]
    [EnableRateLimiting("auth")]
    public async Task<ActionResult<AuthResponseDto>> Google([FromBody] GoogleLoginDto dto)
    {
        var identidade = await _google.ValidateAsync(dto.IdToken);
        if (identidade == null) return Unauthorized(new { message = "Não foi possível confirmar a conta do Google. Tente de novo." });
        try
        {
            return Ok(await _authService.LoginWithGoogleAsync(identidade, dto.AceitouTermos, dto.VersaoTermos));
        }
        catch (TermosNecessariosException ex)
        {
            return Conflict(new { code = "termos_necessarios", message = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }

    [HttpPost("register")]
    [EnableRateLimiting("auth")]
    public async Task<ActionResult<AuthResponseDto>> Register([FromBody] RegisterDto dto)
    {
        try
        {
            var response = await _authService.RegisterAsync(dto);
            return Ok(response);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (Exception)
        {
            return StatusCode(500, new { message = "Erro interno do servidor" });
        }
    }

    [HttpPost("login")]
    [EnableRateLimiting("auth")]
    public async Task<ActionResult<AuthResponseDto>> Login([FromBody] LoginDto dto)
    {
        try
        {
            var response = await _authService.LoginAsync(dto);
            return Ok(response);
        }
        catch (InvalidOperationException ex)
        {
            return Unauthorized(new { message = ex.Message });
        }
        catch (Exception)
        {
            return StatusCode(500, new { message = "Erro interno do servidor" });
        }
    }

    [HttpPut("profile")]
    [Authorize]
    public async Task<ActionResult<AuthResponseDto>> UpdateProfile([FromBody] UpdateProfileDto dto)
    {
        try
        {
            var userId = User.FindFirst("userId")?.Value;
            if (string.IsNullOrEmpty(userId))
                return Unauthorized(new { message = "Usuário não autenticado" });

            var response = await _authService.UpdateProfileAsync(Guid.Parse(userId), dto);
            return Ok(response);
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (Exception)
        {
            return StatusCode(500, new { message = "Erro interno do servidor" });
        }
    }

    [HttpPut("password")]
    [Authorize]
    public async Task<ActionResult> UpdatePassword([FromBody] UpdatePasswordDto dto)
    {
        try
        {
            var userId = User.FindFirst("userId")?.Value;
            if (string.IsNullOrEmpty(userId))
                return Unauthorized(new { message = "Usuário não autenticado" });

            await _authService.UpdatePasswordAsync(Guid.Parse(userId), dto);
            return Ok(new { message = "Senha atualizada com sucesso" });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { message = ex.Message });
        }
        catch (Exception)
        {
            return StatusCode(500, new { message = "Erro interno do servidor" });
        }
    }
    [HttpPost("profile/photo")]
    [Authorize]
    [RequestSizeLimit(10_000_000)]
    public async Task<ActionResult> UploadPhoto([FromForm] IFormFile file)
    {
        try
        {
            var userId = User.FindFirst("userId")?.Value;
            if (string.IsNullOrEmpty(userId))
                return Unauthorized(new { message = "Usuário não autenticado" });
            if (file == null || file.Length == 0) return BadRequest(new { message = "Arquivo inválido" });
            if (file.Length > 8_000_000) return BadRequest(new { message = "A foto passa de 8 MB" });
            // Antes aceitava qualquer arquivo e publicava como .jpg (pente fino, 02/11).
            var cabeca = new byte[12];
            await using (var s = file.OpenReadStream()) { _ = await s.ReadAsync(cabeca); }
            if (ImagemUpload.Tipo(cabeca) == null) return BadRequest(new { message = "Envie uma foto JPG, PNG ou WebP" });
            var uploads = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot", "avatars");
            Directory.CreateDirectory(uploads);
            var path = Path.Combine(uploads, $"{userId}.jpg");
            using (var stream = new FileStream(path, FileMode.Create))
            {
                await file.CopyToAsync(stream);
            }
            var url = $"/avatars/{userId}.jpg";
            return Ok(new { url });
        }
        catch (Exception)
        {
            return StatusCode(500, new { message = "Erro interno do servidor" });
        }
    }

    /// <summary>
    /// Pente fino de segurança (02/11): o código vinha de <c>new Random()</c>,
    /// não tinha limite de tentativas e ficava gravado mesmo quando o e-mail
    /// falhava (dava pra chutar os 900 mil códigos de qualquer conta). Agora:
    /// gerador criptográfico, limite por IP, no máximo
    /// <see cref="TentativasDeCodigo"/> erros por código, código anterior
    /// invalidado e a mesma resposta exista ou não a conta.
    /// </summary>
    [HttpPost("forgot-password")]
    [EnableRateLimiting("reset")]
    public async Task<ActionResult> ForgotPassword([FromBody] ForgotPasswordDto dto)
    {
        try
        {
            var user = await _db.Users.FirstOrDefaultAsync(u => u.Email == dto.Email);
            if (user == null)
                return Ok(new { message = RespostaEsqueciSenha });

            var anteriores = await _db.PasswordResets.Where(r => r.UserId == user.Id && !r.Used).ToListAsync();
            foreach (var r in anteriores) r.Used = true;

            var code = RandomNumberGenerator.GetInt32(100000, 1000000).ToString();
            var codeHash = BCrypt.Net.BCrypt.HashPassword(code);
            var reset = new PasswordReset
            {
                Id = Guid.NewGuid(),
                UserId = user.Id,
                CodeHash = codeHash,
                ExpiresAt = DateTime.UtcNow.AddMinutes(15),
                Used = false,
                CreatedAt = DateTime.UtcNow
            };
            _db.PasswordResets.Add(reset);
            await _db.SaveChangesAsync();

            var subject = "Código para redefinição de senha";
            var body = $"Seu código de verificação é: {code}\nEle expira em 15 minutos.";
            try
            {
                await _emailService.SendAsync(user.Email, subject, body);
            }
            catch (Exception ex)
            {
                // Código que ninguém recebeu não pode ficar valendo.
                reset.Used = true;
                await _db.SaveChangesAsync();
                _log.LogError(ex, "Falha ao enviar o código de redefinição de senha");
            }
            return Ok(new { message = RespostaEsqueciSenha });
        }
        catch (Exception ex)
        {
            _log.LogError(ex, "Falha no esqueci a senha");
            return StatusCode(500, new { message = "Não foi possível agora. Tente de novo em instantes." });
        }
    }

    [HttpPost("reset-password")]
    [EnableRateLimiting("reset")]
    public async Task<ActionResult> ResetPassword([FromBody] ResetPasswordDto dto)
    {
        try
        {
            var user = await _db.Users.FirstOrDefaultAsync(u => u.Email == dto.Email);
            if (user == null)
                return BadRequest(new { message = "Código inválido ou expirado" });
            var reset = await _db.PasswordResets
                .Where(r => r.UserId == user.Id && !r.Used && r.ExpiresAt > DateTime.UtcNow)
                .OrderByDescending(r => r.CreatedAt)
                .FirstOrDefaultAsync();
            if (reset == null)
                return BadRequest(new { message = "Código inválido ou expirado" });
            var ok = BCrypt.Net.BCrypt.Verify(dto.Code ?? "", reset.CodeHash);
            if (!ok)
            {
                var chave = $"reset-erros:{reset.Id}";
                var erros = _cache.GetOrCreate(chave, e => { e.AbsoluteExpiration = reset.ExpiresAt; return 0; }) + 1;
                _cache.Set(chave, erros, new DateTimeOffset(reset.ExpiresAt, TimeSpan.Zero));
                if (erros >= TentativasDeCodigo)
                {
                    reset.Used = true;
                    await _db.SaveChangesAsync();
                    return BadRequest(new { message = "Código bloqueado depois de várias tentativas erradas. Peça um código novo." });
                }
                return BadRequest(new { message = "Código inválido" });
            }
            user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.NovaSenha);
            user.PasswordChangedAt = DateTime.UtcNow;
            reset.Used = true;
            await _db.SaveChangesAsync();
            return Ok(new { message = "Senha redefinida com sucesso" });
        }
        catch (Exception ex)
        {
            _log.LogError(ex, "Falha ao redefinir a senha");
            return StatusCode(500, new { message = "Não foi possível agora. Tente de novo em instantes." });
        }
    }

    // Era aberto sem login: qualquer um mandava e-mail pelo servidor do app
    // (teste PB-05). Depois passou a exigir login, mas qualquer conta ainda
    // mandava e-mail pra qualquer endereço. Agora só existe em desenvolvimento.
    [Authorize]
    [HttpGet("smtp-test")]
    public async Task<ActionResult> SmtpTest([FromQuery] string email)
    {
        if (!_env.IsDevelopment()) return NotFound();
        try
        {
            if (string.IsNullOrWhiteSpace(email))
                return BadRequest(new { message = "Email é obrigatório" });
            await _emailService.SendAsync(email, "Teste SMTP Panela", "Teste de envio SMTP.");
            return Ok(new { message = "Email de teste enviado" });
        }
        catch (Exception ex)
        {
            return StatusCode(500, new { message = ex.Message });
        }
    }
}
