using ContasApi.Application.Abstractions;
using ContasApi.Application.Common;
using ContasApi.Application.Dtos;
using ContasApi.Domain.Entities;

namespace ContasApi.Application.Services;

public interface IContaService
{
    Task<IReadOnlyList<ContaOut>> ListarAsync(CancellationToken ct = default);
    Task<Resultado<ContaOut>> CriarAsync(ContaIn entrada, CancellationToken ct = default);
    Task<Resultado> AtualizarAsync(Guid id, ContaIn entrada, CancellationToken ct = default);
    Task<Resultado> RemoverAsync(Guid id, CancellationToken ct = default);
}

public class ContaService(IContaRepository contas, ILancamentoRepository lancamentos, IUnitOfWork uow, ICurrentUser usuario) : IContaService
{
    public async Task<IReadOnlyList<ContaOut>> ListarAsync(CancellationToken ct = default)
    {
        var movimento = await lancamentos.MovimentoEfetivadoPorContaAsync(usuario.Id, ct);
        var lista = await contas.ListarAsync(usuario.Id, ct);
        return lista
            .Select(c => new ContaOut(c.Id, c.Nome, c.SaldoInicial, c.SaldoInicial + movimento.GetValueOrDefault(c.Id), c.Arquivada))
            .ToList();
    }

    public async Task<Resultado<ContaOut>> CriarAsync(ContaIn entrada, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(entrada.Nome)) return Resultado<ContaOut>.Validacao("Nome obrigatório.");
        var conta = new Conta(usuario.Id, entrada.Nome, entrada.SaldoInicial);
        contas.Adicionar(conta);
        await uow.CommitAsync(ct);
        return Resultado<ContaOut>.Ok(new ContaOut(conta.Id, conta.Nome, conta.SaldoInicial, conta.SaldoInicial, false));
    }

    public async Task<Resultado> AtualizarAsync(Guid id, ContaIn entrada, CancellationToken ct = default)
    {
        var conta = await contas.ObterAsync(usuario.Id, id, ct);
        if (conta is null) return Resultado.NaoEncontrado();
        if (string.IsNullOrWhiteSpace(entrada.Nome)) return Resultado.Validacao("Nome obrigatório.");
        conta.Atualizar(entrada.Nome, entrada.SaldoInicial);
        await uow.CommitAsync(ct);
        return Resultado.Ok();
    }

    public async Task<Resultado> RemoverAsync(Guid id, CancellationToken ct = default)
    {
        var conta = await contas.ObterAsync(usuario.Id, id, ct);
        if (conta is null) return Resultado.NaoEncontrado();
        if (await lancamentos.ContaTemLancamentosAsync(id, ct)) conta.Arquivar(); // preserva o histórico
        else contas.Remover(conta);
        await uow.CommitAsync(ct);
        return Resultado.Ok();
    }
}
