using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Panela.Api.Data;
using Panela.Api.DTOs.Auth;
using Panela.Api.Models.Auth;

namespace Panela.Api.Services.Auth;

public interface IAuthService
{
    Task<AuthResponseDto> RegisterAsync(RegisterDto dto);
    Task<AuthResponseDto> LoginAsync(LoginDto dto);
    Task<AuthResponseDto> LoginWithGoogleAsync(GoogleIdentity identidade, bool aceitouTermos, string? versaoTermos);
    Task<AuthResponseDto> UpdateProfileAsync(Guid userId, UpdateProfileDto dto);
    Task UpdatePasswordAsync(Guid userId, UpdatePasswordDto dto);
    string GenerateJwtToken(Guid userId, string email);
}

public class AuthService : IAuthService
{
    private readonly AppDbContext _context;
    
    public AuthService(AppDbContext context, IConfiguration configuration)
    {
        _context = context;
        _ = configuration;
    }
    
    public async Task<AuthResponseDto> RegisterAsync(RegisterDto dto)
    {
        // Verificar se email já existe
        if (await _context.Users.AnyAsync(u => u.Email == dto.Email))
        {
            throw new InvalidOperationException("Email já cadastrado");
        }
        
        // LGPD: sem o aceite dos Termos e da Política de Privacidade a conta
        // não é criada; quando e qual versão ficam gravados.
        if (!dto.AceitouTermos || string.IsNullOrWhiteSpace(dto.VersaoTermos))
        {
            throw new InvalidOperationException("Para criar a conta, aceite os Termos de Uso e a Política de Privacidade.");
        }

        // Criar usuário
        var agora = DateTime.UtcNow;
        var user = new User
        {
            Id = Guid.NewGuid(),
            Nome = dto.Nome,
            Email = dto.Email,
            PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
            ChavePix = dto.ChavePix,
            CreatedAt = agora,
            TermosAceitosEm = agora,
            TermosVersao = dto.VersaoTermos.Trim()
        };
        
        _context.Users.Add(user);
        await _context.SaveChangesAsync();
        
        // Gerar token
        var token = GenerateJwtToken(user.Id, user.Email);
        
        return new AuthResponseDto(
            token,
            new UserDto(
                user.Id,
                user.Nome,
                user.Email,
                user.ChavePix,
                user.CreatedAt,
                user.PasswordChangedAt
            )
        );
    }

    /// <summary>
    /// "Continuar com Google" (o token já foi conferido pelo
    /// <see cref="IGoogleTokenValidator"/>). E-mail que já tem conta entra
    /// nela, seja de cadastro com senha ou de outro login pelo Google. Conta
    /// nova exige o aceite dos Termos (LGPD), como o cadastro com senha, e
    /// nasce sem senha utilizável (só entra pelo Google).
    /// </summary>
    public async Task<AuthResponseDto> LoginWithGoogleAsync(GoogleIdentity identidade, bool aceitouTermos, string? versaoTermos)
    {
        if (!identidade.EmailVerificado)
            throw new InvalidOperationException("Este e-mail do Google ainda não foi verificado.");

        var email = identidade.Email.Trim();
        var user = await _context.Users.FirstOrDefaultAsync(u => u.Email.ToLower() == email.ToLower());
        if (user == null)
        {
            if (!aceitouTermos || string.IsNullOrWhiteSpace(versaoTermos))
                throw new TermosNecessariosException();

            var agora = DateTime.UtcNow;
            user = new User
            {
                Id = Guid.NewGuid(),
                Nome = identidade.Nome.Trim(),
                Email = email,
                // Senha aleatória que ninguém conhece: a conta é do Google.
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(Guid.NewGuid().ToString("N") + Guid.NewGuid().ToString("N")),
                CreatedAt = agora,
                TermosAceitosEm = agora,
                TermosVersao = versaoTermos.Trim(),
            };
            _context.Users.Add(user);
            await _context.SaveChangesAsync();
        }

        var token = GenerateJwtToken(user.Id, user.Email);
        return new AuthResponseDto(
            token,
            new UserDto(user.Id, user.Nome, user.Email, user.ChavePix, user.CreatedAt, user.PasswordChangedAt));
    }

    public async Task<AuthResponseDto> LoginAsync(LoginDto dto)
    {
        var user = await _context.Users
            .FirstOrDefaultAsync(u => u.Email == dto.Email);
        
        if (user == null || !BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
        {
            throw new InvalidOperationException("Email ou senha inválidos");
        }
        
        var token = GenerateJwtToken(user.Id, user.Email);
        
        return new AuthResponseDto(
            token,
            new UserDto(
                user.Id,
                user.Nome,
                user.Email,
                user.ChavePix,
                user.CreatedAt,
                user.PasswordChangedAt
            )
        );
    }

    public string GenerateJwtToken(Guid userId, string email)
    {
        var secret = Environment.GetEnvironmentVariable("JWT_SECRET") ?? "dev_secret_change_me_INSECURE_DEFAULT_DO_NOT_USE_IN_PRODUCTION";
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secret));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, userId.ToString()),
            new Claim("userId", userId.ToString()),
            new Claim(ClaimTypes.Email, email),
            new Claim(JwtRegisteredClaimNames.Sub, userId.ToString()),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        var token = new JwtSecurityToken(
            claims: claims,
            expires: DateTime.UtcNow.AddDays(7),
            signingCredentials: credentials
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }
    
    public async Task<AuthResponseDto> UpdateProfileAsync(Guid userId, UpdateProfileDto dto)
    {
        var user = await _context.Users.FindAsync(userId);
        if (user == null)
        {
            throw new InvalidOperationException("Usuário não encontrado");
        }
        
        user.Nome = dto.Nome;
        user.ChavePix = dto.ChavePix;
        
        await _context.SaveChangesAsync();
        
        var token = GenerateJwtToken(user.Id, user.Email);
        
        return new AuthResponseDto(
            token,
            new UserDto(
                user.Id,
                user.Nome,
                user.Email,
                user.ChavePix,
                user.CreatedAt,
                user.PasswordChangedAt
            )
        );
    }

    public async Task UpdatePasswordAsync(Guid userId, UpdatePasswordDto dto)
    {
        var user = await _context.Users.FindAsync(userId);
        if (user == null)
        {
            throw new InvalidOperationException("Usuário não encontrado");
        }

        if (!BCrypt.Net.BCrypt.Verify(dto.SenhaAtual, user.PasswordHash))
        {
            throw new InvalidOperationException("Senha atual incorreta");
        }

        user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.NovaSenha);
        user.PasswordChangedAt = DateTime.UtcNow;
        await _context.SaveChangesAsync();
    }
}
