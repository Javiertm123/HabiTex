using System.Text;
using HabiTechs.Core.Data;
using HabiTechs.Modules.Access.Hubs;
using HabiTechs.Modules.Identity.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer; // Importante
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;

var builder = WebApplication.CreateBuilder(args);
var config = builder.Configuration;

// --- 1. REGISTRO DE SERVICIOS ---

builder.Services.AddControllers();
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(config.GetConnectionString("DefaultConnection")));
builder.Services.AddScoped<TokenService>();
builder.Services.AddSignalR();

// --- INICIO DE LA SECCIÓN CORREGIDA ---

// 1. Configurar Identity (SIN la UI por defecto que usa Cookies)
builder.Services.AddIdentity<IdentityUser, IdentityRole>(options =>
    {
        // Tu configuración de contraseña relajada (perfecta para el sprint)
        options.SignIn.RequireConfirmedAccount = false;
        options.Password.RequireDigit = false;
        options.Password.RequireLowercase = false;
        options.Password.RequireNonAlphanumeric = false;
        options.Password.RequireUppercase = false;
        options.Password.RequiredLength = 4;
        
        // Configuración clave de Tokens (para que sepa que usamos JWT)
        options.Tokens.AuthenticatorTokenProvider = TokenValidationParameters.DefaultAuthenticationType;
    })
    .AddEntityFrameworkStores<AppDbContext>()
    .AddDefaultTokenProviders(); // Para resetear passwords, etc.

// 2. Configurar la Autenticación JWT (JwtBearer)
builder.Services.AddAuthentication(options =>
    {
        // ESTAS LÍNEAS SON LA CLAVE:
        // Le decimos a C# que el *único* sistema de autenticación y desafío
        // que nos importa es el de JWT (Bearer).
        options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
        options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
        options.DefaultScheme = JwtBearerDefaults.AuthenticationScheme;
    })
    .AddJwtBearer(options =>
    {
        var jwtKey = config["JwtSettings:Key"];
        if (string.IsNullOrEmpty(jwtKey))
        {
            throw new InvalidOperationException("La clave JWT (JwtSettings:Key) no está configurada");
        }
        
        // AHORA VOLVEMOS A LA VALIDACIÓN ESTRICTA (la buena)
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey)),

            ValidateLifetime = true,

            ValidateIssuer = true, // Volvemos a activar esto
            ValidIssuer = config["JwtSettings:Issuer"],

            ValidateAudience = true, // Volvemos a activar esto
            ValidAudience = config["JwtSettings:Audience"]
        };
        
        // (Para SignalR) Permitir que el Hub reciba el token desde el query string
        options.Events = new JwtBearerEvents
        {
            OnMessageReceived = context =>
            {
                var accessToken = context.Request.Query["access_token"];
                var path = context.HttpContext.Request.Path;
                if (!string.IsNullOrEmpty(accessToken) && path.StartsWithSegments("/accesshub"))
                {
                    context.Token = accessToken;
                }
                return Task.CompletedTask;
            }
        };
    });

// --- FIN DE LA SECCIÓN CORREGIDA ---

builder.Services.AddAuthorization();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo { Title = "HabiTechs.API (Monolito)", Version = "v1" });
    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization", Type = SecuritySchemeType.Http, Scheme = "bearer", BearerFormat = "JWT",
        In = ParameterLocation.Header, Description = "JWT Authorization (ej: 'Bearer 12345...')"
    });
    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme { Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" } },
            new string[] {}
        }
    });
});

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyHeader()
              .AllowAnyMethod()
              .SetIsOriginAllowed(origin => true) // Permite cualquier origen (inseguro para prod, perfecto para 10 días)
              .AllowCredentials(); // Requerido para SignalR
    });
});


// --- 2. CONSTRUIR LA APP ---
var app = builder.Build();

// --- 3. CONFIGURAR EL PIPELINE HTTP ---
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseRouting(); // Importante para que Endpoints y CORS funcionen

// ¡Usar CORS! (Debe ir antes de Authentication/Authorization)
app.UseCors("AllowAll");

// ¡El orden importa!
app.UseAuthentication(); // 1ro: Quién eres (lee el token JWT)
app.UseAuthorization();  // 2do: Qué puedes hacer (Roles)

// Mapear los controladores (ej. AuthController)
app.MapControllers();

// Mapear el Hub de SignalR (para tu tarea del Día 3)
app.MapHub<AccessHub>("/accesshub");

// (Recomendado) Aplica las migraciones automáticamente al iniciar la app
// Esto crea/actualiza las tablas en tu BD de Azure
using (var scope = app.Services.CreateScope())
{
    try
    {
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        await db.Database.MigrateAsync();
    }
    catch (Exception ex)
    {
        // Manejar error si la BD no está disponible, etc.
        var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();
        logger.LogError(ex, "Ocurrió un error al migrar la base de datos.");
    }
}

app.Run();