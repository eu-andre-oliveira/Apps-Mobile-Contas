using ContasApi.Application.Abstractions;
using ContasApi.Application.Common;
using ContasApi.Application.Dtos;
using ContasApi.Domain.Entities;

namespace ContasApi.Application.Services;

public interface ILancamentoService
{
    Task<Resultado<IReadOnlyList<LancamentoOut>>> ListarAsync(int ano, int mes, Guid? contaId, CancellationToken ct = default);
    Task<Resultado<LancamentoOut>> CriarAsync(LancamentoIn entrada, CancellationToken ct = default);
    Task<Resultado> AtualizarAsync(Guid id, LancamentoIn entrada, CancellationToken ct = default);
    Task<Resultado> RemoverAsync(Guid id, CancellationToken ct = default);
}

public class LancamentoService(ILancamentoRepository lancamentos, IContaRepository contas, ICategoriaRepository categorias,
    IUnitOfWork uow, ICurrentUser usuario) : ILancamentoService
{
    public async Task<Resultado<IReadOnlyList<LancamentoOut>>> ListarAsync(int ano, int mes, Guid? contaId, CancellationToken ct = default)
    {
        if (!Periodo.Valido(ano, mes)) return Resultado<IReadOnlyList<LancamentoOut>>.Validacao("Ano/mês inválidos.");
        var (inicio, fim) = Periodo.De(ano, mes);
        var lista = await lancamentos.ListarPorPeriodoAsync(usuario.Id, inicio, fim, contaId, ct);
        return Resultado<IReadOnlyList<LancamentoOut>>.Ok(lista.Select(Mapear).ToList());
    }

    public async Task<Resultado<LancamentoOut>> CriarAsync(LancamentoIn e, CancellationToken ct = default)
    {
        if (await Validar(e, ct) is { } erro) return Resultado<LancamentoOut>.Validacao(erro);
        var lancamento = new Lancamento(usuario.Id, e.ContaId, e.CategoriaId, e.Descricao, e.Valor, e.Data, e.Tipo, e.Efetivado);
        lancamentos.Adicionar(lancamento);
        await uow.CommitAsync(ct);
        return Resultado<LancamentoOut>.Ok(Mapear(lancamento));
    }

    public async Task<Resultado> AtualizarAsync(Guid id, LancamentoIn e, CancellationToken ct = default)
    {
        var lancamento = await lancamentos.ObterAsync(usuario.Id, id, ct);
        if (lancamento is null) return Resultado.NaoEncontrado();
        if (await Validar(e, ct) is { } erro) return Resultado.Validacao(erro);
        lancamento.Atualizar(e.ContaId, e.CategoriaId, e.Descricao, e.Valor, e.Data, e.Tipo, e.Efetivado);
        await uow.CommitAsync(ct);
        return Resultado.Ok();
    }

    public async Task<Resultado> RemoverAsync(Guid id, CancellationToken ct = default)
    {
        var lancamento = await lancamentos.ObterAsync(usuario.Id, id, ct);
        if (lancamento is null) return Resultado.NaoEncontrado();
        lancamentos.Remover(lancamento);
        await uow.CommitAsync(ct);
        return Resultado.Ok();
    }

    private async Task<string?> Validar(LancamentoIn e, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(e.Descricao)) return "Descrição obrigatória.";
        if (e.Valor <= 0) return "Valor deve ser maior que zero.";
        if (!await contas.ExisteAtivaAsync(usuario.Id, e.ContaId, ct)) return "Conta inválida.";
        if (e.CategoriaId is { } cid && !await categorias.ExisteDoTipoAsync(usuario.Id, cid, e.Tipo, ct))
            return "Categoria inválida para o tipo.";
        return null;
    }

    private static LancamentoOut Mapear(Lancamento l) =>
        new(l.Id, l.ContaId, l.CategoriaId, l.Descricao, l.Valor, l.Data, l.Tipo, l.Efetivado);
}
