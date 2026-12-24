using ContasApi.Application.Abstractions;
using ContasApi.Domain.Entities;
using ContasApi.Domain.Enums;
using Microsoft.EntityFrameworkCore;

namespace ContasApi.Infra.Data.Repositories;

public class CategoriaRepository(AppDb db) : ICategoriaRepository
{
    public Task<bool> ExisteAlgumaAsync(string usuarioId, CancellationToken ct = default) =>
        db.Categorias.AnyAsync(c => c.UsuarioId == usuarioId, ct);

    public Task<List<Categoria>> ListarAsync(string usuarioId, CancellationToken ct = default) =>
        db.Categorias.AsNoTracking().Where(c => c.UsuarioId == usuarioId).OrderBy(c => c.Tipo).ThenBy(c => c.Nome).ToListAsync(ct);

    public Task<Categoria?> ObterAsync(string usuarioId, Guid id, CancellationToken ct = default) =>
        db.Categorias.FirstOrDefaultAsync(c => c.Id == id && c.UsuarioId == usuarioId, ct);

    public Task<bool> ExisteDoTipoAsync(string usuarioId, Guid id, TipoLancamento tipo, CancellationToken ct = default) =>
        db.Categorias.AnyAsync(c => c.Id == id && c.UsuarioId == usuarioId && c.Tipo == tipo, ct);

    public void Adicionar(Categoria categoria) => db.Categorias.Add(categoria);
    public void AdicionarVarias(IEnumerable<Categoria> categorias) => db.Categorias.AddRange(categorias);
    public void Remover(Categoria categoria) => db.Categorias.Remove(categoria);
}
