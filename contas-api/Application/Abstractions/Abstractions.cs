using ContasApi.Domain.Entities;
using ContasApi.Domain.Enums;

namespace ContasApi.Application.Abstractions;

/// <summary>Usuário autenticado da requisição (implementado na camada Api).</summary>
public interface ICurrentUser
{
    string Id { get; }
}

public interface IUnitOfWork
{
    Task<int> CommitAsync(CancellationToken ct = default);
}

public interface IContaRepository
{
    Task<List<Conta>> ListarAsync(string usuarioId, CancellationToken ct = default);
    Task<Conta?> ObterAsync(string usuarioId, Guid id, CancellationToken ct = default);
    Task<bool> ExisteAtivaAsync(string usuarioId, Guid id, CancellationToken ct = default);
    Task<decimal> SomarSaldoInicialAtivasAsync(string usuarioId, CancellationToken ct = default);
    void Adicionar(Conta conta);
    void Remover(Conta conta);
}

public interface ICategoriaRepository
{
    Task<bool> ExisteAlgumaAsync(string usuarioId, CancellationToken ct = default);
    Task<List<Categoria>> ListarAsync(string usuarioId, CancellationToken ct = default);
    Task<Categoria?> ObterAsync(string usuarioId, Guid id, CancellationToken ct = default);
    Task<bool> ExisteDoTipoAsync(string usuarioId, Guid id, TipoLancamento tipo, CancellationToken ct = default);
    void Adicionar(Categoria categoria);
    void AdicionarVarias(IEnumerable<Categoria> categorias);
    void Remover(Categoria categoria);
}

public interface ILancamentoRepository
{
    Task<List<Lancamento>> ListarPorPeriodoAsync(string usuarioId, DateOnly inicio, DateOnly fimExclusivo, Guid? contaId, CancellationToken ct = default);
    Task<Lancamento?> ObterAsync(string usuarioId, Guid id, CancellationToken ct = default);
    Task<bool> ContaTemLancamentosAsync(Guid contaId, CancellationToken ct = default);
    /// <summary>Soma dos efetivados (receita − despesa) por conta.</summary>
    Task<Dictionary<Guid, decimal>> MovimentoEfetivadoPorContaAsync(string usuarioId, CancellationToken ct = default);
    Task<decimal> SomarPorTipoAsync(string usuarioId, DateOnly inicio, DateOnly fimExclusivo, TipoLancamento tipo, CancellationToken ct = default);
    void Adicionar(Lancamento lancamento);
    void Remover(Lancamento lancamento);
}
