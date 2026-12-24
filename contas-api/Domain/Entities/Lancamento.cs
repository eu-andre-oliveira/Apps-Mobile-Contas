using ContasApi.Domain.Enums;

namespace ContasApi.Domain.Entities;

public class Lancamento
{
    private Lancamento() { } // EF Core

    public Lancamento(string usuarioId, Guid contaId, Guid? categoriaId, string descricao,
        decimal valor, DateOnly data, TipoLancamento tipo, bool efetivado)
    {
        UsuarioId = usuarioId;
        Atualizar(contaId, categoriaId, descricao, valor, data, tipo, efetivado);
    }

    public Guid Id { get; private set; } = Guid.NewGuid();
    public string UsuarioId { get; private set; } = default!;
    public Guid ContaId { get; private set; }
    public Guid? CategoriaId { get; private set; }
    public string Descricao { get; private set; } = default!;
    /// <summary>Sempre positivo; o sinal vem do <see cref="Tipo"/>.</summary>
    public decimal Valor { get; private set; }
    public DateOnly Data { get; private set; }
    public TipoLancamento Tipo { get; private set; }
    /// <summary>false = previsto (a pagar/receber).</summary>
    public bool Efetivado { get; private set; } = true;

    public void Atualizar(Guid contaId, Guid? categoriaId, string descricao, decimal valor,
        DateOnly data, TipoLancamento tipo, bool efetivado)
    {
        ContaId = contaId;
        CategoriaId = categoriaId;
        Descricao = descricao.Trim();
        Valor = valor;
        Data = data;
        Tipo = tipo;
        Efetivado = efetivado;
    }
}
