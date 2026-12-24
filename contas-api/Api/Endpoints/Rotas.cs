using ContasApi.Application.Abstractions;
using ContasApi.Application.Dtos;
using ContasApi.Application.Services;

namespace ContasApi.Api.Endpoints;

public static class Rotas
{
    public static void MapApi(this WebApplication app)
    {
        var g = app.MapGroup("/api").RequireAuthorization();

        g.MapGet("/me", (ICurrentUser u, HttpContext ctx) => new { id = u.Id, nome = ctx.User.FindFirst("name")?.Value });

        // ---- Contas ----
        g.MapGet("/contas", async (IContaService s, CancellationToken ct) => await s.ListarAsync(ct));
        g.MapPost("/contas", async (ContaIn i, IContaService s, CancellationToken ct) =>
            (await s.CriarAsync(i, ct)).ParaCreated(c => $"/api/contas/{c.Id}"));
        g.MapPut("/contas/{id:guid}", async (Guid id, ContaIn i, IContaService s, CancellationToken ct) =>
            (await s.AtualizarAsync(id, i, ct)).ParaNoContent());
        g.MapDelete("/contas/{id:guid}", async (Guid id, IContaService s, CancellationToken ct) =>
            (await s.RemoverAsync(id, ct)).ParaNoContent());

        // ---- Categorias ----
        g.MapGet("/categorias", async (ICategoriaService s, CancellationToken ct) => await s.ListarAsync(ct));
        g.MapPost("/categorias", async (CategoriaIn i, ICategoriaService s, CancellationToken ct) =>
            (await s.CriarAsync(i, ct)).ParaCreated(c => $"/api/categorias/{c.Id}"));
        g.MapDelete("/categorias/{id:guid}", async (Guid id, ICategoriaService s, CancellationToken ct) =>
            (await s.RemoverAsync(id, ct)).ParaNoContent());

        // ---- Lançamentos ----
        g.MapGet("/lancamentos", async (int ano, int mes, Guid? contaId, ILancamentoService s, CancellationToken ct) =>
            (await s.ListarAsync(ano, mes, contaId, ct)).ParaOk());
        g.MapPost("/lancamentos", async (LancamentoIn i, ILancamentoService s, CancellationToken ct) =>
            (await s.CriarAsync(i, ct)).ParaCreated(l => $"/api/lancamentos/{l.Id}"));
        g.MapPut("/lancamentos/{id:guid}", async (Guid id, LancamentoIn i, ILancamentoService s, CancellationToken ct) =>
            (await s.AtualizarAsync(id, i, ct)).ParaNoContent());
        g.MapDelete("/lancamentos/{id:guid}", async (Guid id, ILancamentoService s, CancellationToken ct) =>
            (await s.RemoverAsync(id, ct)).ParaNoContent());

        // ---- Resumo do mês ----
        g.MapGet("/resumo", async (int ano, int mes, IResumoService s, CancellationToken ct) =>
            (await s.ObterAsync(ano, mes, ct)).ParaOk());
    }
}
