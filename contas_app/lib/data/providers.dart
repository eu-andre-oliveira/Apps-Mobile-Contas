import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/auth_service.dart';
import 'api.dart';
import 'models.dart';

final authProvider = Provider<AuthService>((ref) => AuthService());

enum Sessao { carregando, deslogado, logado }

class SessaoNotifier extends Notifier<Sessao> {
  @override
  Sessao build() {
    _restaurar();
    return Sessao.carregando;
  }

  Future<void> _restaurar() async {
    final t = await ref.read(authProvider).silentToken();
    state = t == null ? Sessao.deslogado : Sessao.logado;
  }

  Future<void> entrar() async {
    await ref.read(authProvider).interactiveToken();
    state = Sessao.logado;
  }

  Future<void> sair() async {
    await ref.read(authProvider).signOut();
    state = Sessao.deslogado;
  }

  void expirou() => state = Sessao.deslogado;
}

final sessaoProvider = NotifierProvider<SessaoNotifier, Sessao>(SessaoNotifier.new);

final apiProvider = Provider<Api>(
    (ref) => Api(ref.read(authProvider), onUnauthorized: () => ref.read(sessaoProvider.notifier).expirou()));

/// Mês exibido (sempre dia 1).
class MesNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final n = DateTime.now();
    return DateTime(n.year, n.month);
  }

  void anterior() => state = DateTime(state.year, state.month - 1);
  void proximo() => state = DateTime(state.year, state.month + 1);
}

final mesProvider = NotifierProvider<MesNotifier, DateTime>(MesNotifier.new);

final contasProvider = FutureProvider<List<Conta>>((ref) async =>
    (await ref.watch(apiProvider).contas()).where((c) => !c.arquivada).toList());
final categoriasProvider = FutureProvider<List<Categoria>>((ref) => ref.watch(apiProvider).categorias());
final lancamentosProvider = FutureProvider<List<Lancamento>>((ref) {
  final m = ref.watch(mesProvider);
  return ref.watch(apiProvider).lancamentos(m.year, m.month);
});
final resumoProvider = FutureProvider<Resumo>((ref) {
  final m = ref.watch(mesProvider);
  return ref.watch(apiProvider).resumo(m.year, m.month);
});

/// Depois de qualquer alteração, recarrega o que depende dos lançamentos.
void recarregarTudo(WidgetRef ref) {
  ref.invalidate(contasProvider);
  ref.invalidate(lancamentosProvider);
  ref.invalidate(resumoProvider);
}
