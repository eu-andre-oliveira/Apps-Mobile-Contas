namespace ContasApi.Application.Common;

internal static class Periodo
{
    public static bool Valido(int ano, int mes) => mes is >= 1 and <= 12 && ano is >= 2000 and <= 2100;

    /// <summary>Primeiro dia do mês e primeiro dia do mês seguinte (intervalo semiaberto).</summary>
    public static (DateOnly Inicio, DateOnly FimExclusivo) De(int ano, int mes)
    {
        var inicio = new DateOnly(ano, mes, 1);
        return (inicio, inicio.AddMonths(1));
    }
}
