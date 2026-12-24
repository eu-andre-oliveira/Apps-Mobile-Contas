using ContasApi.Domain.Enums;

namespace ContasApi.Domain.Entities;

public class Categoria
{
    private Categoria() { } // EF Core

    public Categoria(string usuarioId, string nome, TipoLancamento tipo)
    {
        UsuarioId = usuarioId;
        Nome = nome.Trim();
        Tipo = tipo;
    }

    public Guid Id { get; private set; } = Guid.NewGuid();
    public string UsuarioId { get; private set; } = default!;
    public string Nome { get; private set; } = default!;
    public TipoLancamento Tipo { get; private set; }
}
