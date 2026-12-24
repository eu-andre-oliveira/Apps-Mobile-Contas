import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'format.dart';

class ContasPage extends ConsumerWidget {
  const ContasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contas = ref.watch(contasProvider);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(contasProvider),
        child: contas.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(children: [
            const SizedBox(height: 100),
            Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(mensagemErro(e), textAlign: TextAlign.center))),
            Center(child: OutlinedButton(onPressed: () => ref.invalidate(contasProvider), child: const Text('Tentar de novo'))),
          ]),
          data: (lista) => lista.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 120),
                  Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Nenhuma conta ainda.\nToque em "Nova conta" para começar.', textAlign: TextAlign.center))),
                ])
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: lista.length,
                  itemBuilder: (_, i) {
                    final c = lista[i];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.account_balance_wallet)),
                      title: Text(c.nome),
                      subtitle: Text('Saldo inicial ${moeda(c.saldoInicial)}'),
                      trailing: Text(moeda(c.saldoAtual), style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () => _form(context, ref, existente: c),
                      onLongPress: () => _excluir(context, ref, c),
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Nova conta'),
      ),
    );
  }

  Future<void> _form(BuildContext context, WidgetRef ref, {Conta? existente}) async {
    final nome = TextEditingController(text: existente?.nome);
    final saldo = TextEditingController(
        text: existente == null ? '' : existente.saldoInicial.toStringAsFixed(2).replaceAll('.', ','));
    final chave = GlobalKey<FormState>();
    final salvar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(existente == null ? 'Nova conta' : 'Editar conta'),
        content: Form(
          key: chave,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: nome,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Nome (ex.: Nubank, Carteira)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            TextFormField(
              controller: saldo,
              decoration: const InputDecoration(labelText: 'Saldo inicial', prefixText: r'R$ '),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              validator: (v) => (v == null || v.isEmpty || lerValor(v) != null) ? null : 'Valor inválido',
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () { if (chave.currentState!.validate()) Navigator.pop(c, true); }, child: const Text('Salvar')),
        ],
      ),
    );
    final nomeTxt = nome.text.trim();
    final saldoNum = lerValor(saldo.text) ?? 0;
    nome.dispose();
    saldo.dispose();
    if (salvar != true) return;
    try {
      final api = ref.read(apiProvider);
      existente == null ? await api.criarConta(nomeTxt, saldoNum) : await api.editarConta(existente.id, nomeTxt, saldoNum);
      recarregarTudo(ref);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagemErro(e))));
    }
  }

  Future<void> _excluir(BuildContext context, WidgetRef ref, Conta c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Remover conta?'),
        content: Text('"${c.nome}" será removida. Se tiver lançamentos, ela é arquivada e o histórico é mantido.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Remover')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(apiProvider).excluirConta(c.id);
      recarregarTudo(ref);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagemErro(e))));
    }
  }
}
