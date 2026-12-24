using ContasApi.Application.Abstractions;
using ContasApi.Application.Common;
using ContasApi.Application.Dtos;
using ContasApi.Domain.Enums;

namespace ContasApi.Application.Services;

public interface IResumoService
{
    Task<Resultado<ResumoMes>> ObterAsync(int ano, int mes, CancellationToken ct = default);
}

public class ResumoService(ILancamentoRepository lancamentos, IContaRepository contas, ICurrentUser usuario) : IResumoService
{
    public async Task<Resultado<ResumoMes>> ObterAsync(int ano, int mes, CancellationToken ct = default)
    {
        if (!Periodo.Valido(ano, mes)) return Resultado<ResumoMes>.Validacao("Ano/mês inválidos.");
        var (inicio, fim) = Periodo.De(ano, mes);

        var receitas = await lancamentos.SomarPorTipoAsync(usuario.Id, inicio, fim, TipoLancamento.Receita, ct);
        var despesas = await lancamentos.SomarPorTipoAsync(usuario.Id, inicio, fim, TipoLancamento.Despesa, ct);

        // Saldo total considera só contas ativas (inicial + movimento efetivado dessas contas).
        var ativas = await contas.ListarAsync(usuario.Id, ct);
        var movimento = await lancamentos.MovimentoEfetivadoPorContaAsync(usuario.Id, ct);
        var saldoTotal = ativas.Where(c => !c.Arquivada).Sum(c => c.SaldoInicial + movimento.GetValueOrDefault(c.Id));

        return Resultado<ResumoMes>.Ok(new ResumoMes(ano, mes, receitas, despesas, receitas - despesas, saldoTotal));
    }
}
