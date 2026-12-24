import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/providers.dart';
import 'contas_page.dart';
import 'lancamento_form.dart';
import 'lancamentos_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_aba == 0 ? 'Lançamentos' : 'Contas'),
          actions: [
            IconButton(
              tooltip: 'Sair',
              icon: const Icon(Icons.logout),
              onPressed: () => ref.read(sessaoProvider.notifier).sair(),
            ),
          ],
        ),
        body: IndexedStack(index: _aba, children: const [LancamentosPage(), ContasPage()]),
        floatingActionButton: _aba == 0
            ? FloatingActionButton.extended(
                onPressed: () => abrirLancamentoForm(context),
                icon: const Icon(Icons.add),
                label: const Text('Lançamento'),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _aba,
          onDestinationSelected: (i) => setState(() => _aba = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Lançamentos'),
            NavigationDestination(icon: Icon(Icons.account_balance), label: 'Contas'),
          ],
        ),
      );
}
