using System.Text;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.RateLimiting;
using Npgsql;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Panela.Api.Data;
using Panela.Api.Services;
using Panela.Api.Services.Auth;
using Panela.Api.Services.Expenses;
using Panela.Api.Services.Ai;
using Panela.Api.Services.Friends;
using Panela.Api.Services.Groups;
using Panela.Api.Services.Notifications;
using Panela.Api.Services.Places;
using Panela.Api.Services.Reports;
using Panela.Api.Services.Shared;
using QuestPDF;
using QuestPDF.Infrastructure;

// Precisa existir ANTES de WebApplication.CreateBuilder(args): o
// WebRootFileProvider usado por UseStaticFiles() já é resolvido durante a
// criação do builder (via WebRootPath), e vira um NullFileProvider se
// "wwwroot" não existir ainda nesse instante — nesse caso os avatares
// enviados depois (a criação da pasta ficava no meio do pipeline, tarde
// demais) nunca são servidos até o processo reiniciar. Só afeta o primeiro
// boot de um container novo (a pasta persiste depois), mas em dev cada
// rebuild recria o container, então sempre pegava esse caso.
try
{
    Directory.CreateDirectory(Path.Combine(AppContext.BaseDirectory, "wwwroot", "avatars"));
}
catch { }

var builder = WebApplication.CreateBuilder(args);
var conn = builder.Configuration.GetConnectionString("DefaultConnection") ?? "";
var dbUrl = Environment.GetEnvironmentVariable("DATABASE_URL");
if (!string.IsNullOrWhiteSpace(dbUrl))
{
    try
    {
        var uri = new Uri(dbUrl);
        var userInfo = uri.UserInfo.Split(':');
        var username = Uri.UnescapeDataString(userInfo[0]);
        var password = userInfo.Length > 1 ? Uri.UnescapeDataString(userInfo[1]) : "";
        var host = uri.Host;
        var port = uri.Port > 0 ? uri.Port : 5432;
        var database = uri.AbsolutePath.TrimStart('/');
        var parts = new List<string>
        {
            $"Host={host}",
            $"Port={port}",
            $"Database={database}",
            $"Username={username}",
            $"Password={password}"
        };
        var query = uri.Query.TrimStart('?');
        if (!string.IsNullOrWhiteSpace(query))
        {
            foreach (var kv in query.Split('&', StringSplitOptions.RemoveEmptyEntries))
            {
                var eq = kv.IndexOf('=');
                if (eq <= 0) continue;
                var qkey = Uri.UnescapeDataString(kv.Substring(0, eq)).Trim();
                var qval = Uri.UnescapeDataString(kv.Substring(eq + 1)).Trim();
                if (qkey.Equals("sslmode", StringComparison.OrdinalIgnoreCase))
                    parts.Add($"Ssl Mode={qval}");
                else if (qkey.Equals("trust_server_certificate", StringComparison.OrdinalIgnoreCase) || qkey.Equals("trust-server-certificate", StringComparison.OrdinalIgnoreCase))
                    parts.Add($"Trust Server Certificate={qval}");
            }
        }
        conn = string.Join(';', parts);
    }
    catch {}
}
builder.Services.AddDbContext<AppDbContext>(opt =>
{
    opt.UseNpgsql(conn, npg => npg.EnableRetryOnFailure(5, TimeSpan.FromSeconds(2), null));
});
builder.Services.AddScoped<TokenService>();
builder.Services.AddScoped<IAuthService, AuthService>();
builder.Services.AddSingleton<IGoogleTokenValidator, GoogleTokenValidator>();
builder.Services.AddScoped<GroupService>();
builder.Services.AddScoped<PlanService>();
builder.Services.AddScoped<ExpenseService>();
builder.Services.AddScoped<RateioService>();
builder.Services.AddScoped<FriendService>();
builder.Services.AddScoped<CalculationService>();
builder.Services.AddScoped<PdfService>();
builder.Services.AddScoped<NotificationService>();
// Push (FCM): um só despachante pro app inteiro, que também roda a fila.
builder.Services.AddSingleton<PushDispatcher>();
builder.Services.AddHostedService(sp => sp.GetRequiredService<PushDispatcher>());
builder.Services.AddHttpClient();
// Busca de lugar (OpenStreetMap via Photon): identifica o app e não deixa
// a tela esperando mais que 5 s.
builder.Services.AddMemoryCache();
builder.Services.AddHttpClient(PlaceService.HttpClientName, c =>
{
    c.BaseAddress = new Uri("https://photon.komoot.io/");
    // O Photon público às vezes leva 6 a 9 s (medido em 29/10); com 5 s a
    // busca falhava. O app segue aceitando o texto livre enquanto espera.
    c.Timeout = TimeSpan.FromSeconds(10);
    c.DefaultRequestHeaders.UserAgent.ParseAdd("PanelaApp/1.0 (TCC AMF)");
});
builder.Services.AddScoped<PlaceService>();
builder.Services.AddScoped<AiService>();
builder.Services.AddScoped<EmailService>();
// Erro de validação no mesmo formato dos outros ({ "message": ... }), que é o
// que o app mostra; o padrão do ASP.NET (ProblemDetails) aparecia como
// "Erro inesperado (400)".
builder.Services.AddControllers().ConfigureApiBehaviorOptions(o =>
    o.InvalidModelStateResponseFactory = ctx =>
    {
        var erros = ctx.ModelState.Values.SelectMany(v => v.Errors).Select(e => e.ErrorMessage)
            .Where(m => !string.IsNullOrWhiteSpace(m)).ToList();
        // Mensagem nossa (em português) primeiro; as do framework (JSON
        // malformado etc.) viram uma genérica.
        var nossa = erros.FirstOrDefault(m => m.Contains("máximo") || m.Contains("R$") || m.Contains("Dá pra"));
        return new Microsoft.AspNetCore.Mvc.BadRequestObjectResult(new
        {
            message = nossa ?? "Algum dado veio inválido. Confira e tente de novo.",
        });
    });

// IP real de quem chama: na VM a API fica atrás do Caddy, que repassa o IP no
// X-Forwarded-For. ForwardLimit 1 usa só a entrada que o próprio Caddy põe
// (a última), então o cliente não consegue forjar outro IP por ali.
builder.Services.Configure<ForwardedHeadersOptions>(o =>
{
    o.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
    o.KnownNetworks.Clear();
    o.KnownProxies.Clear();
    o.ForwardLimit = 1;
});

// Limite de requisições (pente fino de segurança, 02/11). Antes não havia
// nenhum: dava pra testar senhas sem parar, chutar os 900 mil códigos de
// redefinição de senha e gastar a IA (que custa por chamada) à vontade.
builder.Services.AddRateLimiter(o =>
{
    o.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    o.OnRejected = async (ctx, ct) =>
    {
        if (ctx.Lease.TryGetMetadata(MetadataName.RetryAfter, out var espera))
            ctx.HttpContext.Response.Headers.RetryAfter = ((int)Math.Ceiling(espera.TotalSeconds)).ToString();
        await ctx.HttpContext.Response.WriteAsJsonAsync(
            new { message = "Muitas tentativas seguidas. Espere um minuto e tente de novo." }, ct);
    };
    string Ip(HttpContext c) => c.Connection.RemoteIpAddress?.ToString() ?? "sem-ip";
    string Usuario(HttpContext c) => c.User.FindFirst("userId")?.Value ?? Ip(c);

    // Login, cadastro e Google: por IP. A fila segura rajadas legítimas (o
    // script que prepara as contas do teste de usabilidade cadastra dezenas
    // de uma vez) em vez de recusar.
    o.AddPolicy("auth", c => RateLimitPartition.GetFixedWindowLimiter(Ip(c), _ => new FixedWindowRateLimiterOptions
    {
        PermitLimit = 20,
        Window = TimeSpan.FromMinutes(1),
        QueueLimit = 50,
        QueueProcessingOrder = QueueProcessingOrder.OldestFirst,
    }));
    // Esqueci a senha e o código: bem mais apertado e sem fila.
    o.AddPolicy("reset", c => RateLimitPartition.GetFixedWindowLimiter(Ip(c), _ => new FixedWindowRateLimiterOptions
    {
        PermitLimit = 5,
        Window = TimeSpan.FromMinutes(1),
        QueueLimit = 0,
    }));
    // Busca de pessoa por e-mail: diz se o endereço tem conta (com nome e
    // foto). Sem limite dava pra varrer uma lista de e-mails (revisão do
    // TCC, 05/11). Adicionar amigos é coisa de poucas buscas por minuto.
    o.AddPolicy("lookup", c => RateLimitPartition.GetFixedWindowLimiter(Usuario(c), _ => new FixedWindowRateLimiterOptions
    {
        PermitLimit = 20,
        Window = TimeSpan.FromMinutes(1),
        QueueLimit = 0,
    }));
    // IA: por pessoa. Uso normal é uma ou outra chamada por tela.
    o.AddPolicy("ai", c => RateLimitPartition.GetFixedWindowLimiter(Usuario(c), _ => new FixedWindowRateLimiterOptions
    {
        PermitLimit = 15,
        Window = TimeSpan.FromMinutes(1),
        QueueLimit = 0,
    }));
});
builder.Services.AddEndpointsApiExplorer();
var corsOrigin = Environment.GetEnvironmentVariable("CORS_ORIGIN");
builder.Services.AddCors(options =>
{
    options.AddPolicy("DefaultCors", policy =>
    {
        if (!string.IsNullOrWhiteSpace(corsOrigin))
            policy.WithOrigins(corsOrigin).AllowAnyMethod().AllowAnyHeader();
        else
            policy.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader();
    });
});
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new Microsoft.OpenApi.Models.OpenApiInfo { Title = "PANELA API", Version = "v1" });
    c.AddSecurityDefinition("Bearer", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Description = "JWT Authorization header usando Bearer. Ex: Bearer {token}",
        Name = "Authorization",
        In = Microsoft.OpenApi.Models.ParameterLocation.Header,
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.ApiKey,
        Scheme = "Bearer"
    });
    c.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

var jwtKey = Environment.GetEnvironmentVariable("JWT_SECRET") ?? "dev_secret_change_me_INSECURE_DEFAULT_DO_NOT_USE_IN_PRODUCTION";
if (builder.Environment.IsProduction() && jwtKey == "dev_secret_change_me_INSECURE_DEFAULT_DO_NOT_USE_IN_PRODUCTION")
    throw new Exception("JWT_SECRET não definido em produção");
var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey));
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(opt =>
    {
        opt.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = false,
            ValidateAudience = false,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = key
        };
    });

var app = builder.Build();
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    try
    {
        var redacted = string.Join(';', conn.Split(';').Where(s => !s.StartsWith("Password=")));
        app.Logger.LogInformation("Conexao DB: {conn}", redacted);
        db.Database.Migrate();
        var needsInit = false;
        try { db.Database.ExecuteSqlRaw("SELECT 1 FROM \"Users\" LIMIT 1;"); }
        catch { needsInit = true; }
        if (needsInit)
        {
            try { db.Database.ExecuteSqlRaw("CREATE EXTENSION IF NOT EXISTS \"uuid-ossp\";"); } catch {}
            try { db.Database.ExecuteSqlRaw("CREATE EXTENSION IF NOT EXISTS \"pgcrypto\";"); } catch {}
            var basePath = builder.Environment.ContentRootPath;
            var scripts = new[]
            {
                System.IO.Path.Combine(basePath, "init_db_fixed.sql"),
                System.IO.Path.Combine(basePath, "Migrations", "20241122_AdaptacaoProtótipoWeb.sql")
            };
            foreach (var scriptPath in scripts)
            {
                if (System.IO.File.Exists(scriptPath))
                {
                    var sql = System.IO.File.ReadAllText(scriptPath);
                    foreach (var part in sql.Split(';'))
                    {
                        var stmt = part.Trim();
                        if (string.IsNullOrEmpty(stmt)) continue;
                        if (stmt.StartsWith("--")) continue;
                        try { db.Database.ExecuteSqlRaw(stmt); } catch {}
                    }
                }
            }
        }
        try
        {
            db.Database.ExecuteSqlRaw(@"ALTER TABLE ""Notifications"" ADD COLUMN IF NOT EXISTS ""GroupId"" UUID NULL;");
        }
        catch {}
        try
        {
            var createPasswordResets = @"
CREATE TABLE IF NOT EXISTS ""PasswordResets"" (
    ""Id"" UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ""UserId"" UUID NOT NULL,
    ""CodeHash"" VARCHAR(255) NOT NULL,
    ""ExpiresAt"" TIMESTAMP WITH TIME ZONE NOT NULL,
    ""Used"" BOOLEAN NOT NULL DEFAULT FALSE,
    ""CreatedAt"" TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ""FK_PasswordResets_Users_UserId"" FOREIGN KEY (""UserId"") REFERENCES ""Users""(""Id"") ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS ""IX_PasswordResets_User_Used"" ON ""PasswordResets"" (""UserId"", ""Used"");
";
            db.Database.ExecuteSqlRaw(createPasswordResets);
        }
        catch {}
        try
        {
            using var cmd = db.Database.GetDbConnection().CreateCommand();
            db.Database.OpenConnection();
            var checks = new List<(string table, string[] cols)>
            {
                ("Users", new[]{"Id","Email","PasswordHash","Nome","ChavePix","CreatedAt"}),
                ("Groups", new[]{"Id","Nome","Descricao","CreatorId","CreatedAt","Finalizado","FinalizadoEm"}),
                ("Members", new[]{"Id","GroupId","UserId","Status","JoinedAt"}),
                ("Expenses", new[]{"Id","GroupId","PayerId","PagadorNome","Descricao","Amount","Date","CreatedAt","ItemPlanejadoId"}),
                ("Splits", new[]{"Id","ExpenseId","MemberId","Mode","ShareValue","CreatedAt"}),
                ("FriendRequests", new[]{"Id","RemetenteId","DestinatarioId","Status","CreatedAt","UpdatedAt"}),
                ("Friendships", new[]{"UserId1","UserId2","CreatedAt"}),
                ("Notifications", new[]{"Id","UserId","Type","Message","IsRead","CreatedAt","GroupId","Valor","GrupoNome"}),
                ("PlanosEvento", new[]{"Id","GroupId","DataPrevista","Local","OrcamentoTotal","CriadoEm","AtualizadoEm"}),
                ("ItensPlanejados", new[]{"Id","GroupId","Descricao","Categoria","ValorPrevisto","ResponsavelUserId","Ordem","CriadoEm"})
            };
            foreach (var (table, cols) in checks)
            {
                cmd.CommandText = "SELECT column_name FROM information_schema.columns WHERE table_schema='public' AND table_name=@t";
                var p = cmd.CreateParameter();
                p.ParameterName = "@t";
                p.Value = table;
                cmd.Parameters.Clear();
                cmd.Parameters.Add(p);
                var found = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                using var reader = cmd.ExecuteReader();
                while (reader.Read()) found.Add(reader.GetString(0));
                var missing = cols.Where(c => !found.Contains(c)).ToArray();
                if (missing.Length == 0) app.Logger.LogInformation("Tabela {table} OK", table);
                else app.Logger.LogWarning("Tabela {table} faltando colunas: {cols}", table, string.Join(',', missing));
            }
        }
        catch (Exception ex)
        {
            app.Logger.LogError(ex, "Falha na verificação de schema");
        }
    }
    catch (Exception ex)
    {
        var sanitized = string.Join(';', conn.Split(';').Where(s => !s.StartsWith("Password=")));
        app.Logger.LogError(ex, "Erro ao aplicar migrations. Conn= {conn}", sanitized);
        try { db.Database.ExecuteSqlRaw("CREATE EXTENSION IF NOT EXISTS \"uuid-ossp\";"); } catch {}
        try { db.Database.ExecuteSqlRaw("CREATE EXTENSION IF NOT EXISTS \"pgcrypto\";"); } catch {}
        var basePath = builder.Environment.ContentRootPath;
        var scripts = new[]
        {
            System.IO.Path.Combine(basePath, "init_db_fixed.sql"),
            System.IO.Path.Combine(basePath, "Migrations", "20241122_AdaptacaoProtótipoWeb.sql")
        };
        foreach (var scriptPath in scripts)
        {
            if (System.IO.File.Exists(scriptPath))
            {
                var sql = System.IO.File.ReadAllText(scriptPath);
                foreach (var part in sql.Split(';'))
                {
                    var stmt = part.Trim();
                    if (string.IsNullOrEmpty(stmt)) continue;
                    if (stmt.StartsWith("--")) continue;
                    try { db.Database.ExecuteSqlRaw(stmt); } catch {}
                }
            }
        }
    }
}
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint("/swagger/v1/swagger.json", "PANELA API v1");
        c.RoutePrefix = "swagger";
    });
}
// Em produção, erro não tratado vira uma mensagem genérica: a mensagem da
// exceção (nomes de tabela, detalhes do EF) não sai pra quem chamou.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler(e => e.Run(async ctx =>
    {
        ctx.Response.StatusCode = StatusCodes.Status500InternalServerError;
        await ctx.Response.WriteAsJsonAsync(new { message = "Erro interno do servidor. Tente de novo." });
    }));
}
app.UseForwardedHeaders();
app.UseHttpsRedirection();
if (app.Environment.IsProduction()) app.UseHsts();
try
{
    var wwwroot = System.IO.Path.Combine(app.Environment.ContentRootPath, "wwwroot", "avatars");
    System.IO.Directory.CreateDirectory(wwwroot);
}
catch {}
app.UseCors("DefaultCors");
app.UseStaticFiles();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapControllers();
app.MapGet("/api/health/db", async (AppDbContext db) =>
{
    try
    {
        await db.Database.ExecuteSqlRawAsync("SELECT 1");
        return Results.Ok(new { Status = "Healthy", Db = "ok", Timestamp = DateTime.UtcNow });
    }
    catch (Exception ex)
    {
        return Results.Json(new { Status = "Unhealthy", Error = ex.Message, Timestamp = DateTime.UtcNow }, statusCode: 500);
    }
});
app.MapGet("/api/health", () => new { Status = "Healthy", Timestamp = DateTime.UtcNow, Service = "Panela API" });
app.Run();
