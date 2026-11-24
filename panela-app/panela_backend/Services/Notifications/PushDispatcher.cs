using Panela.Api.Services.Shared;
using System.Text.RegularExpressions;
using System.Threading.Channels;
using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.EntityFrameworkCore;
using Panela.Api.Data;

namespace Panela.Api.Services.Notifications;

/// <summary>
/// Manda a notificação também como push (Firebase Cloud Messaging) pros
/// aparelhos do destinatário. Fila em memória + serviço em segundo plano: o
/// request que gerou a notificação (despesa nova, convite...) não espera o
/// FCM nem falha por causa dele.
///
/// Sem a chave de serviço (FIREBASE_CREDENTIALS_PATH, arquivo fora do git), o
/// push fica desligado e a notificação continua só dentro do app.
/// </summary>
public class PushDispatcher : BackgroundService
{
    private readonly Channel<PushJob> _queue = Channel.CreateUnbounded<PushJob>();
    private readonly IServiceScopeFactory _scopes;
    private readonly ILogger<PushDispatcher> _log;
    private readonly FirebaseMessaging? _messaging;

    public PushDispatcher(IServiceScopeFactory scopes, ILogger<PushDispatcher> log)
    {
        _scopes = scopes;
        _log = log;
        var path = Environment.GetEnvironmentVariable("FIREBASE_CREDENTIALS_PATH");
        if (string.IsNullOrWhiteSpace(path) || !File.Exists(path))
        {
            _log.LogWarning("Push desligado: chave do Firebase não encontrada ({path}).", path ?? "FIREBASE_CREDENTIALS_PATH vazio");
            return;
        }
        try
        {
            var app = FirebaseApp.DefaultInstance ?? FirebaseApp.Create(new AppOptions
            {
                Credential = GoogleCredential.FromFile(path),
            });
            _messaging = FirebaseMessaging.GetMessaging(app);
            _log.LogInformation("Push ligado (Firebase Cloud Messaging).");
        }
        catch (Exception ex)
        {
            _log.LogError(ex, "Push desligado: não foi possível ler a chave do Firebase.");
        }
    }

    public bool Enabled => _messaging != null;

    public record PushJob(Guid UserId, string Title, string Body, Dictionary<string, string> Data);

    /// <summary>Põe na fila; nunca lança nem espera o envio.</summary>
    public void Enqueue(PushJob job)
    {
        if (_messaging == null) return;
        _queue.Writer.TryWrite(job);
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await foreach (var job in _queue.Reader.ReadAllAsync(stoppingToken))
        {
            try
            {
                await SendAsync(job, stoppingToken);
            }
            catch (Exception ex)
            {
                _log.LogError(ex, "Falha ao enviar push para {user}.", job.UserId);
            }
        }
    }

    private async Task SendAsync(PushJob job, CancellationToken ct)
    {
        using var scope = _scopes.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var tokens = await db.DeviceTokens.Where(d => d.UserId == job.UserId).Select(d => d.Token).ToListAsync(ct);
        if (tokens.Count == 0 || _messaging == null) return;

        var message = new MulticastMessage
        {
            Tokens = tokens,
            Notification = new Notification { Title = job.Title, Body = job.Body },
            Data = job.Data,
            Android = new AndroidConfig
            {
                Priority = Priority.High,
                Notification = new AndroidNotification
                {
                    // Mesmo canal criado pelo app (panela_flutter/lib/core/push).
                    ChannelId = "panela_novidades",
                    Color = "#0E6B4D",
                    Icon = "ic_notification",
                    // Sem isso o Android mostrava a hora como "2032y" (há 2032 anos):
                    // o horário que chegava no aparelho não era o do envio.
                    EventTimestamp = DateTime.UtcNow,
                },
            },
        };
        var result = await _messaging.SendEachForMulticastAsync(message, ct);

        // Token que o FCM não reconhece mais (app desinstalado, dados
        // apagados): sai da tabela pra não tentar de novo.
        var dead = new List<string>();
        for (var i = 0; i < result.Responses.Count; i++)
        {
            var code = result.Responses[i].Exception?.MessagingErrorCode;
            if (code is MessagingErrorCode.Unregistered or MessagingErrorCode.InvalidArgument) dead.Add(tokens[i]);
        }
        if (dead.Count > 0)
        {
            await db.DeviceTokens.Where(d => dead.Contains(d.Token)).ExecuteDeleteAsync(ct);
        }
        _log.LogInformation("Push para {user}: {ok} enviado(s), {fail} falha(s).", job.UserId, result.SuccessCount, result.FailureCount);
    }

    /// <summary>
    /// Título e texto do push a partir da notificação. A mensagem salva ainda
    /// fala "grupo" (o app troca por "panela" na tela, ver
    /// <c>panelaWording</c> no Flutter); aqui a troca é feita nos poucos
    /// formatos que o backend gera.
    /// </summary>
    public static (string Title, string Body) Compose(string type, string message, decimal? valor)
    {
        var title = type switch
        {
            "new_expense" => "Nova despesa",
            "expense_updated" => "Despesa editada",
            "group_invite" => "Convite para uma panela",
            "member_joined" => "Alguém entrou na panela",
            "group_finalized" => "Panela encerrada",
            "friend_request" => "Pedido de amizade",
            "friend_request_accepted" => "Amizade aceita",
            "budget_alert" => "Orçamento da panela",
            _ => "Panela",
        };
        var body = message
            .Replace("para o grupo '", "para a panela '")
            .Replace("no grupo '", "na panela '");
        if (body.StartsWith("Grupo '"))
        {
            body = "Panela '" + body["Grupo '".Length..];
            body = body.Replace("' foi finalizado", "' foi finalizada");
        }
        // Despesa nova: "Nova despesa em 'X': Pizza por Bruna" vira título com
        // a panela e corpo só com o que muda (sem repetir "Nova despesa").
        var despesa = Regex.Match(message, @"^Nova despesa em '(?<grupo>.*)': (?<desc>.*) por (?<quem>.+)$");
        if (type == "new_expense" && despesa.Success)
        {
            title = $"Nova despesa em {despesa.Groups["grupo"].Value}";
            body = $"{despesa.Groups["desc"].Value}, paga por {despesa.Groups["quem"].Value}.";
        }
        // Despesa editada: "Despesa editada em 'X': Pizza, por Bruna", mesmo
        // esquema da despesa nova.
        var editada = Regex.Match(message, @"^Despesa editada em '(?<grupo>.*)': (?<desc>.*), por (?<quem>.+)$");
        if (type == "expense_updated" && editada.Success)
        {
            title = $"Despesa editada em {editada.Groups["grupo"].Value}";
            body = $"{editada.Groups["desc"].Value}, editada por {editada.Groups["quem"].Value}.";
        }
        // Convite, gente nova e amizade: o título diz o assunto e a panela, o
        // texto diz quem e o que fazer (antes o texto repetia a frase gravada
        // e o título era genérico, ex. "Convite para uma panela").
        var convite = Regex.Match(message, @"^(?<quem>.+) convidou você para o grupo '(?<grupo>.*)'");
        if (type == "group_invite" && convite.Success)
        {
            title = $"Convite para {convite.Groups["grupo"].Value}";
            body = $"{convite.Groups["quem"].Value} chamou você pra panela. Toque pra entrar ou deixar pra depois.";
        }
        var entrou = Regex.Match(message, @"^(?<quem>.+) aceitou o convite e entrou no grupo '(?<grupo>.*)'");
        if (type == "member_joined" && entrou.Success)
        {
            title = $"Gente nova em {entrou.Groups["grupo"].Value}";
            body = $"{entrou.Groups["quem"].Value} entrou na panela.";
        }
        var pedido = Regex.Match(message, @"^Você recebeu uma solicitação de amizade de (?<quem>.+?)\.?$");
        if (type == "friend_request" && pedido.Success)
        {
            body = $"{pedido.Groups["quem"].Value} quer adicionar você nos amigos do Panela.";
        }
        var aceita = Regex.Match(message, @"^(?<quem>.+) aceitou sua solicitação de amizade");
        if (type == "friend_request_accepted" && aceita.Success)
        {
            body = $"Agora você e {aceita.Groups["quem"].Value} podem dividir panelas.";
        }
        // Só na despesa nova `valor` é a cota; no fechamento é o saldo, que
        // já vem escrito no texto.
        if (type == "new_expense" && valor is decimal v && v != 0)
        {
            if (!body.EndsWith('.')) body += ".";
            body += $" Sua parte: {Formato.Reais(v)}.";
        }
        if (type == "expense_updated" && valor is decimal v2 && v2 != 0)
        {
            if (!body.EndsWith('.')) body += ".";
            body += $" Sua parte agora: {Formato.Reais(v2)}.";
        }
        return (title, body);
    }
}
