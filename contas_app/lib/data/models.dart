enum Tipo {
  receita(1),
  despesa(2);

  const Tipo(this.valor);
  final int valor;
  static Tipo from(int v) => v == 1 ? Tipo.receita : Tipo.despesa;
}

class Conta {
  Conta({required this.id, required this.nome, required this.saldoInicial, required this.saldoAtual, required this.arquivada});
  final String id;
  final String nome;
  final double saldoInicial;
  final double saldoAtual;
  final bool arquivada;
  factory Conta.fromJson(Map<String, dynamic> j) => Conta(
        id: j['id'], nome: j['nome'], saldoInicial: (j['saldoInicial'] as num).toDouble(),
        saldoAtual: (j['saldoAtual'] as num).toDouble(), arquivada: j['arquivada'] ?? false);
}

class Categoria {
  Categoria({required this.id, required this.nome, required this.tipo});
  final String id;
  final String nome;
  final Tipo tipo;
  factory Categoria.fromJson(Map<String, dynamic> j) =>
      Categoria(id: j['id'], nome: j['nome'], tipo: Tipo.from(j['tipo']));
}

class Lancamento {
  Lancamento({required this.id, required this.contaId, this.categoriaId, required this.descricao,
      required this.valor, required this.data, required this.tipo, required this.efetivado});
  final String id;
  final String contaId;
  final String? categoriaId;
  final String descricao;
  final double valor;
  final DateTime data;
  final Tipo tipo;
  final bool efetivado;
  factory Lancamento.fromJson(Map<String, dynamic> j) => Lancamento(
        id: j['id'], contaId: j['contaId'], categoriaId: j['categoriaId'], descricao: j['descricao'],
        valor: (j['valor'] as num).toDouble(), data: DateTime.parse(j['data']),
        tipo: Tipo.from(j['tipo']), efetivado: j['efetivado'] ?? true);
}

class Resumo {
  Resumo({required this.receitas, required this.despesas, required this.resultado, required this.saldoTotal});
  final double receitas;
  final double despesas;
  final double resultado;
  final double saldoTotal;
  factory Resumo.fromJson(Map<String, dynamic> j) => Resumo(
        receitas: (j['receitas'] as num).toDouble(), despesas: (j['despesas'] as num).toDouble(),
        resultado: (j['resultado'] as num).toDouble(), saldoTotal: (j['saldoTotal'] as num).toDouble());
}
