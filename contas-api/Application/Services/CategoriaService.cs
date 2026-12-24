using ContasApi.Application.Abstractions;
using ContasApi.Application.Common;
using ContasApi.Application.Dtos;
using ContasApi.Domain.Entities;
using ContasApi.Domain.Enums;

namespace ContasApi.Application.Services;

public interface ICategoriaService
{
    Task<IReadOnlyList<CategoriaOut>> ListarAsync(CancellationToken ct = default);
    Task<Resultado<CategoriaOut>> CriarAsync(CategoriaIn entrada, CancellationToken ct = default);
    Task<Resultado> RemoverAsync(Guid id, CancellationToken ct = default);
}

public class CategoriaService(ICategoriaRepository categorias, IUnitOfWork uow, ICurrentUser usuario) : ICategoriaService
{
    private static readonly string[] DespesasPadrao = ["Alimentação", "Moradia", "Transporte", "Saúde", "Lazer", "Educação", "Outros"];
    private static readonly string[] ReceitasPadrao = ["Salário", "Rendimentos", "Outras receitas"];

    public async Task<IReadOnlyList<CategoriaOut>> ListarAsync(CancellationToken ct = default)
    {
        // Primeiro acesso: cria as categorias padrão do usuário.
        if (!await categorias.ExisteAlgumaAsync(usuario.Id, ct))
        {
            categorias.AdicionarVarias(DespesasPadrao.Select(n => new Categoria(usuario.Id, n, TipoLancamento.Despesa)));
            categorias.AdicionarVarias(ReceitasPadrao.Select(n => new Categoria(usuario.Id, n, TipoLancamento.Receita)));
            await uow.CommitAsync(ct);
        }
        var lista = await categorias.ListarAsync(usuario.Id, ct);
        return lista.Select(c => new CategoriaOut(c.Id, c.Nome, c.Tipo)).ToList();
    }

    public async Task<Resultado<CategoriaOut>> CriarAsync(CategoriaIn entrada, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(entrada.Nome)) return Resultado<CategoriaOut>.Validacao("Nome obrigatório.");
        var categoria = new Categoria(usuario.Id, entrada.Nome, entrada.Tipo);
        categorias.Adicionar(categoria);
        await uow.CommitAsync(ct);
        return Resultado<CategoriaOut>.Ok(new CategoriaOut(categoria.Id, categoria.Nome, categoria.Tipo));
    }

    public async Task<Resultado> RemoverAsync(Guid id, CancellationToken ct = default)
    {
        var categoria = await categorias.ObterAsync(usuario.Id, id, ct);
        if (categoria is null) return Resultado.NaoEncontrado();
        categorias.Remover(categoria);
        await uow.CommitAsync(ct);
        return Resultado.Ok();
    }
}
