using ContasApi.Domain.Enums;

namespace ContasApi.Application.Dtos;

public record ContaIn(string Nome, decimal SaldoInicial);
public record ContaOut(Guid Id, string Nome, decimal SaldoInicial, decimal SaldoAtual, bool Arquivada);

public record CategoriaIn(string Nome, TipoLancamento Tipo);
public record CategoriaOut(Guid Id, string Nome, TipoLancamento Tipo);

public record LancamentoIn(Guid ContaId, Guid? CategoriaId, string Descricao, decimal Valor, DateOnly Data, TipoLancamento Tipo, bool Efetivado = true);
public record LancamentoOut(Guid Id, Guid ContaId, Guid? CategoriaId, string Descricao, decimal Valor, DateOnly Data, TipoLancamento Tipo, bool Efetivado);

public record ResumoMes(int Ano, int Mes, decimal Receitas, decimal Despesas, decimal Resultado, decimal SaldoTotal);
