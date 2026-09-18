using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;
using Panela.Api.Models.Auth;

namespace Panela.Api.Services.Auth;
public class TokenService
{
    private readonly string _key;
    public TokenService()
    {
        _key = Environment.GetEnvironmentVariable("JWT_SECRET") ?? "dev_secret_change_me_INSECURE_DEFAULT_DO_NOT_USE_IN_PRODUCTION";
    }
    public string GerarToken(User u)
    {
        var creds = new SigningCredentials(new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_key)), SecurityAlgorithms.HmacSha256);
        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, u.Id.ToString()),
            new Claim("userId", u.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.Sub, u.Id.ToString()),
            new Claim(ClaimTypes.Email, u.Email),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };
        var token = new JwtSecurityToken(claims: claims, expires: DateTime.UtcNow.AddDays(7), signingCredentials: creds);
        return new JwtSecurityTokenHandler().WriteToken(token);
    }
}
