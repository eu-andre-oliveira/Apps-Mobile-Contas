namespace ContasApi.Application.Common;

public enum TipoErro { Validacao, NaoEncontrado }

/// <summary>Resultado de um caso de uso, sem usar exceções para fluxo de negócio.</summary>
public record Resultado(bool Sucesso, TipoErro? Erro = null, string? Mensagem = null)
{
    public static Resultado Ok() => new(true);
    public static Resultado Validacao(string mensagem) => new(false, TipoErro.Validacao, mensagem);
    public static Resultado NaoEncontrado() => new(false, TipoErro.NaoEncontrado, "Registro não encontrado.");
}

public record Resultado<T>(bool Sucesso, T? Valor, TipoErro? Erro = null, string? Mensagem = null)
{
    public static Resultado<T> Ok(T valor) => new(true, valor);
    public static Resultado<T> Validacao(string mensagem) => new(false, default, TipoErro.Validacao, mensagem);
    public static Resultado<T> NaoEncontrado() => new(false, default, TipoErro.NaoEncontrado, "Registro não encontrado.");
}
