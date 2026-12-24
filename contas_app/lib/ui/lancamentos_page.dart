import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'format.dart';
import 'lancamento_form.dart';

class LancamentosPage extends ConsumerWidget {
  const LancamentosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mes = ref.watch(mesProvider);
    final lista = ref.watch(lancamentosProvider);
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: ref.read(mesProvider.notifier).anterior),
        SizedBox(width: 190, child: Text(mesAno(mes), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium)),
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: ref.read(mesProvider.notifier).proximo),
      ]),
      const _ResumoCard(),
      Expanded(
        child: RefreshIndicator(
          onRefresh: () async => recarregarTudo(ref),
          child: lista.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _Erro(mensagemErro(e), () => recarregarTudo(ref)),
            data: (itens) => itens.isEmpty
                ? ListView(children: const [SizedBox(height: 120), Center(child: Text('Nenhum lançamento neste mês.'))])
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: itens.length,
                    itemBuilder: (_, i) => _Item(itens[i]),
                  ),
          ),
        ),
      ),
    ]);
  }
}

class _ResumoCard extends ConsumerWidget {
  const _ResumoCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(resumoProvider);
    final cor = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: r.when(
          loading: () => const SizedBox(height: 72, child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Text(mensagemErro(e)),
          data: (v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Saldo total'),
            Text(moeda(v.saldoTotal), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(children: [
              _Mini('Receitas', v.receitas, Colors.green.shade700),
              _Mini('Despesas', v.despesas, cor.error),
              _Mini('Resultado', v.resultado, v.resultado >= 0 ? Colors.green.shade700 : cor.error),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini(this.rotulo, this.valor, this.cor);
  final String rotulo;
  final double valor;
  final Color cor;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rotulo, style: Theme.of(context).textTheme.bodySmall),
          Text(moeda(valor), style: TextStyle(color: cor, fontWeight: FontWeight.w600)),
        ]),
      );
}

class _Item extends ConsumerWidget {
  const _Item(this.l);
  final Lancamento l;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receita = l.tipo == Tipo.receita;
    final cor = receita ? Colors.green.shade700 : Theme.of(context).colorScheme.error;
    return Dismissible(
      key: ValueKey(l.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete),
      ),
      confirmDismiss: (_) async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Excluir lançamento?'),
            content: Text(l.descricao),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
              FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Excluir')),
            ],
          ),
        );
        if (ok != true) return false;
        try {
          await ref.read(apiProvider).excluirLancamento(l.id);
          recarregarTudo(ref);
          return true;
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagemErro(e))));
          return false;
        }
      },
      child: ListTile(
        onTap: () => abrirLancamentoForm(context, existente: l),
        leading: CircleAvatar(
          backgroundColor: cor.withValues(alpha: 0.12),
          child: Icon(receita ? Icons.arrow_upward : Icons.arrow_downward, color: cor),
        ),
        title: Text(l.descricao),
        subtitle: Text('${diaMes(l.data)}${l.efetivado ? '' : ' · previsto'}'),
        trailing: Text('${receita ? '+' : '-'} ${moeda(l.valor)}', style: TextStyle(color: cor, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _Erro extends StatelessWidget {
  const _Erro(this.msg, this.tentar);
  final String msg;
  final VoidCallback tentar;
  @override
  Widget build(BuildContext context) => ListView(children: [
        const SizedBox(height: 100),
        Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(msg, textAlign: TextAlign.center))),
        Center(child: OutlinedButton(onPressed: tentar, child: const Text('Tentar de novo'))),
      ]);
}
