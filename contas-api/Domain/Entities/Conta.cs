namespace ContasApi.Domain.Entities;

public class Conta
{
    private Conta() { } // EF Core

    public Conta(string usuarioId, string nome, decimal saldoInicial)
    {
        UsuarioId = usuarioId;
        Atualizar(nome, saldoInicial);
    }

    public Guid Id { get; private set; } = Guid.NewGuid();
    public string UsuarioId { get; private set; } = default!; // claim "oid" do Entra ID
    public string Nome { get; private set; } = default!;
    public decimal SaldoInicial { get; private set; }
    public bool Arquivada { get; private set; }

    public void Atualizar(string nome, decimal saldoInicial)
    {
        Nome = nome.Trim();
        SaldoInicial = saldoInicial;
    }

    /// <summary>Contas com histórico não são apagadas: ficam arquivadas.</summary>
    public void Arquivar() => Arquivada = true;
}
