using Google.Apis.Auth;

namespace Panela.Api.Services.Auth;

/// <summary>Quem o Google diz que é a pessoa (já conferido).</summary>
public record GoogleIdentity(string Email, string Nome, bool EmailVerificado);

public interface IGoogleTokenValidator
{
    /// <summary>Confere assinatura, validade e destinatário do ID token do
    /// Google. Nulo se o token não vale.</summary>
    Task<GoogleIdentity?> ValidateAsync(string idToken);
}

/// <summary>
/// Valida o ID token que o app recebe do "Continuar com Google". O
/// destinatário (audience) tem de ser o cliente web OAuth do projeto
/// Firebase: é esse id que o app manda como <c>serverClientId</c>.
/// </summary>
public class GoogleTokenValidator : IGoogleTokenValidator
{
    /// <summary>Cliente web OAuth do projeto Firebase "panela-babab" (não é
    /// segredo: vai dentro do app). GOOGLE_CLIENT_ID sobrescreve.</summary>
    public const string DefaultClientId = "141024122963-ogus61u74cd5pgv8u64l2a23v1p8p219.apps.googleusercontent.com";

    private readonly string _clientId;
    private readonly ILogger<GoogleTokenValidator> _log;

    public GoogleTokenValidator(ILogger<GoogleTokenValidator> log)
    {
        _log = log;
        _clientId = Environment.GetEnvironmentVariable("GOOGLE_CLIENT_ID") is { Length: > 0 } id ? id : DefaultClientId;
    }

    public async Task<GoogleIdentity?> ValidateAsync(string idToken)
    {
        try
        {
            var payload = await GoogleJsonWebSignature.ValidateAsync(idToken, new GoogleJsonWebSignature.ValidationSettings
            {
                Audience = new[] { _clientId },
            });
            var nome = string.IsNullOrWhiteSpace(payload.Name) ? payload.Email.Split('@')[0] : payload.Name;
            return new GoogleIdentity(payload.Email, nome, payload.EmailVerified);
        }
        catch (InvalidJwtException ex)
        {
            _log.LogWarning("Token do Google recusado: {motivo}", ex.Message);
            return null;
        }
    }
}

/// <summary>Conta nova pelo Google sem o aceite dos Termos: o app mostra os
/// Termos e repete o pedido com o aceite.</summary>
public class TermosNecessariosException : Exception
{
    public TermosNecessariosException()
        : base("Para criar a conta, aceite os Termos de Uso e a Política de Privacidade.") { }
}
