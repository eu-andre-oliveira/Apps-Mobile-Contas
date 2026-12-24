import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _busy = false;
  String? _erro;

  Future<void> _entrar() async {
    setState(() { _busy = true; _erro = null; });
    try {
      await ref.read(sessaoProvider.notifier).entrar();
    } catch (e) {
      if (mounted) setState(() => _erro = 'Não foi possível entrar. Tente novamente.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.account_balance_wallet_rounded, size: 72, color: cor.primary),
            const SizedBox(height: 16),
            Text('Contas', style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 8),
            const Text('Suas finanças, simples e no seu bolso.', textAlign: TextAlign.center),
            const SizedBox(height: 40),
            FilledButton.icon(
              onPressed: _busy ? null : _entrar,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.login),
              label: const Text('Entrar com Microsoft'),
            ),
            if (_erro != null) ...[
              const SizedBox(height: 16),
              Text(_erro!, style: TextStyle(color: cor.error), textAlign: TextAlign.center),
            ],
          ]),
        ),
      ),
    );
  }
}
