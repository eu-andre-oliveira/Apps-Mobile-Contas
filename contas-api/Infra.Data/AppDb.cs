using ContasApi.Application.Abstractions;
using ContasApi.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace ContasApi.Infra.Data;

public class AppDb(DbContextOptions<AppDb> options) : DbContext(options), IUnitOfWork
{
    public DbSet<Conta> Contas => Set<Conta>();
    public DbSet<Categoria> Categorias => Set<Categoria>();
    public DbSet<Lancamento> Lancamentos => Set<Lancamento>();

    public Task<int> CommitAsync(CancellationToken ct = default) => SaveChangesAsync(ct);

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<Conta>(e =>
        {
            e.Property(x => x.Nome).HasMaxLength(80);
            e.Property(x => x.SaldoInicial).HasPrecision(18, 2);
            e.HasIndex(x => x.UsuarioId);
        });
        b.Entity<Categoria>(e =>
        {
            e.Property(x => x.Nome).HasMaxLength(60);
            e.HasIndex(x => x.UsuarioId);
        });
        b.Entity<Lancamento>(e =>
        {
            e.Property(x => x.Descricao).HasMaxLength(200);
            e.Property(x => x.Valor).HasPrecision(18, 2);
            e.HasIndex(x => new { x.UsuarioId, x.Data });
            e.HasOne<Conta>().WithMany().HasForeignKey(x => x.ContaId).OnDelete(DeleteBehavior.Restrict);
            e.HasOne<Categoria>().WithMany().HasForeignKey(x => x.CategoriaId).OnDelete(DeleteBehavior.SetNull);
        });
    }
}
