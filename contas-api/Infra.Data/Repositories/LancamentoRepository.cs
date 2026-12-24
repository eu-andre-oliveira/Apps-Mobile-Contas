using ContasApi.Application.Abstractions;
using ContasApi.Domain.Entities;
using ContasApi.Domain.Enums;
using Microsoft.EntityFrameworkCore;

namespace ContasApi.Infra.Data.Repositories;

public class LancamentoRepository(AppDb db) : ILancamentoRepository
{
    public Task<List<Lancamento>> ListarPorPeriodoAsync(string usuarioId, DateOnly inicio, DateOnly fimExclusivo, Guid? contaId, CancellationToken ct = default)
    {
        var q = db.Lancamentos.AsNoTracking().Where(l => l.UsuarioId == usuarioId && l.Data >= inicio && l.Data < fimExclusivo);
        if (contaId is not null) q = q.Where(l => l.ContaId == contaId);
        return q.OrderByDescending(l => l.Data).ThenBy(l => l.Descricao).ToListAsync(ct);
    }

    public Task<Lancamento?> ObterAsync(string usuarioId, Guid id, CancellationToken ct = default) =>
        db.Lancamentos.FirstOrDefaultAsync(l => l.Id == id && l.UsuarioId == usuarioId, ct);

    public Task<bool> ContaTemLancamentosAsync(Guid contaId, CancellationToken ct = default) =>
        db.Lancamentos.AnyAsync(l => l.ContaId == contaId, ct);

    public Task<Dictionary<Guid, decimal>> MovimentoEfetivadoPorContaAsync(string usuarioId, CancellationToken ct = default) =>
        db.Lancamentos.Where(l => l.UsuarioId == usuarioId && l.Efetivado)
            .GroupBy(l => l.ContaId)
            .Select(g => new { g.Key, Total = g.Sum(l => l.Tipo == TipoLancamento.Receita ? l.Valor : -l.Valor) })
            .ToDictionaryAsync(x => x.Key, x => x.Total, ct);

    public async Task<decimal> SomarPorTipoAsync(string usuarioId, DateOnly inicio, DateOnly fimExclusivo, TipoLancamento tipo, CancellationToken ct = default) =>
        await db.Lancamentos.Where(l => l.UsuarioId == usuarioId && l.Data >= inicio && l.Data < fimExclusivo && l.Tipo == tipo)
            .SumAsync(l => (decimal?)l.Valor, ct) ?? 0;

    public void Adicionar(Lancamento lancamento) => db.Lancamentos.Add(lancamento);
    public void Remover(Lancamento lancamento) => db.Lancamentos.Remove(lancamento);
}
