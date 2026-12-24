using ContasApi.Application.Abstractions;
using ContasApi.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace ContasApi.Infra.Data.Repositories;

public class ContaRepository(AppDb db) : IContaRepository
{
    public Task<List<Conta>> ListarAsync(string usuarioId, CancellationToken ct = default) =>
        db.Contas.AsNoTracking().Where(c => c.UsuarioId == usuarioId).OrderBy(c => c.Nome).ToListAsync(ct);

    public Task<Conta?> ObterAsync(string usuarioId, Guid id, CancellationToken ct = default) =>
        db.Contas.FirstOrDefaultAsync(c => c.Id == id && c.UsuarioId == usuarioId, ct);

    public Task<bool> ExisteAtivaAsync(string usuarioId, Guid id, CancellationToken ct = default) =>
        db.Contas.AnyAsync(c => c.Id == id && c.UsuarioId == usuarioId && !c.Arquivada, ct);

    public async Task<decimal> SomarSaldoInicialAtivasAsync(string usuarioId, CancellationToken ct = default) =>
        await db.Contas.Where(c => c.UsuarioId == usuarioId && !c.Arquivada).SumAsync(c => (decimal?)c.SaldoInicial, ct) ?? 0;

    public void Adicionar(Conta conta) => db.Contas.Add(conta);
    public void Remover(Conta conta) => db.Contas.Remove(conta);
}
