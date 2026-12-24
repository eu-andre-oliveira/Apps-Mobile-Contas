using ContasApi.Application.Services;
using Microsoft.Extensions.DependencyInjection;

namespace ContasApi.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<IContaService, ContaService>();
        services.AddScoped<ICategoriaService, CategoriaService>();
        services.AddScoped<ILancamentoService, LancamentoService>();
        services.AddScoped<IResumoService, ResumoService>();
        return services;
    }
}
