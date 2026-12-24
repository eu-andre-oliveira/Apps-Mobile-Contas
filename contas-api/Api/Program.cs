using ContasApi.Api;
using ContasApi.Api.Endpoints;
using ContasApi.Application;
using ContasApi.Application.Abstractions;
using ContasApi.Infra.Data;
using Microsoft.Identity.Web;

var builder = WebApplication.CreateBuilder(args);

// Autenticação: valida o JWT emitido pelo Microsoft Entra ID (seção "AzureAd").
builder.Services.AddMicrosoftIdentityWebApiAuthentication(builder.Configuration, "AzureAd");
builder.Services.AddAuthorization();

builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<ICurrentUser, CurrentUser>();
builder.Services.AddApplication();
builder.Services.AddInfraData(builder.Configuration.GetConnectionString("Default")
    ?? throw new InvalidOperationException("ConnectionStrings:Default não configurada."));

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();
builder.Services.AddHealthChecks();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
    app.Services.CriarBancoDeDesenvolvimento(); // MVP: trocar por migrations antes de produção
}

app.UseAuthentication();
app.UseAuthorization();
app.MapHealthChecks("/health").AllowAnonymous();
app.MapApi();
app.Run();
