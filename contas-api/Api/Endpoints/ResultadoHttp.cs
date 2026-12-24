using ContasApi.Application.Common;

namespace ContasApi.Api.Endpoints;

public static class ResultadoHttp
{
    public static IResult Problema(TipoErro? erro, string? mensagem) => erro switch
    {
        TipoErro.NaoEncontrado => Results.NotFound(),
        _ => Results.ValidationProblem(new Dictionary<string, string[]> { ["erro"] = [mensagem ?? "Requisição inválida."] })
    };

    public static IResult ParaNoContent(this Resultado r) => r.Sucesso ? Results.NoContent() : Problema(r.Erro, r.Mensagem);

    public static IResult ParaOk<T>(this Resultado<T> r) => r.Sucesso ? Results.Ok(r.Valor) : Problema(r.Erro, r.Mensagem);

    public static IResult ParaCreated<T>(this Resultado<T> r, Func<T, string> local) =>
        r.Sucesso ? Results.Created(local(r.Valor!), r.Valor) : Problema(r.Erro, r.Mensagem);
}
