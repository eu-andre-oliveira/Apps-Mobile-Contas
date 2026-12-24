import 'package:dio/dio.dart';
import '../core/auth_service.dart';
import '../core/config.dart';
import 'models.dart';

String _dia(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SessaoExpirada implements Exception {
  @override
  String toString() => 'Sessão expirada. Entre novamente.';
}

class Api {
  Api(this._auth, {void Function()? onUnauthorized})
      : _dio = Dio(BaseOptions(baseUrl: '${AppConfig.apiUrl}/api', connectTimeout: const Duration(seconds: 15))) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, h) async {
        final t = await _auth.silentToken();
        if (t == null) {
          onUnauthorized?.call();
          return h.reject(DioException(requestOptions: o, error: SessaoExpirada()));
        }
        o.headers['Authorization'] = 'Bearer $t';
        h.next(o);
      },
      onError: (e, h) {
        if (e.response?.statusCode == 401) onUnauthorized?.call();
        h.next(e);
      },
    ));
  }

  final AuthService _auth;
  final Dio _dio;

  Future<String> me() async => (await _dio.get('/me')).data['nome'] ?? '';

  Future<List<Conta>> contas() async =>
      ((await _dio.get('/contas')).data as List).map((e) => Conta.fromJson(e)).toList();
  Future<void> criarConta(String nome, double saldoInicial) =>
      _dio.post('/contas', data: {'nome': nome, 'saldoInicial': saldoInicial});
  Future<void> editarConta(String id, String nome, double saldoInicial) =>
      _dio.put('/contas/$id', data: {'nome': nome, 'saldoInicial': saldoInicial});
  Future<void> excluirConta(String id) => _dio.delete('/contas/$id');

  Future<List<Categoria>> categorias() async =>
      ((await _dio.get('/categorias')).data as List).map((e) => Categoria.fromJson(e)).toList();

  Future<List<Lancamento>> lancamentos(int ano, int mes) async =>
      ((await _dio.get('/lancamentos', queryParameters: {'ano': ano, 'mes': mes})).data as List)
          .map((e) => Lancamento.fromJson(e)).toList();

  Map<String, dynamic> _corpo(String contaId, String? categoriaId, String descricao, double valor,
          DateTime data, Tipo tipo, bool efetivado) =>
      {'contaId': contaId, 'categoriaId': categoriaId, 'descricao': descricao, 'valor': valor,
        'data': _dia(data), 'tipo': tipo.valor, 'efetivado': efetivado};

  Future<void> criarLancamento(String contaId, String? categoriaId, String descricao, double valor,
          DateTime data, Tipo tipo, bool efetivado) =>
      _dio.post('/lancamentos', data: _corpo(contaId, categoriaId, descricao, valor, data, tipo, efetivado));
  Future<void> editarLancamento(String id, String contaId, String? categoriaId, String descricao,
          double valor, DateTime data, Tipo tipo, bool efetivado) =>
      _dio.put('/lancamentos/$id', data: _corpo(contaId, categoriaId, descricao, valor, data, tipo, efetivado));
  Future<void> excluirLancamento(String id) => _dio.delete('/lancamentos/$id');

  Future<Resumo> resumo(int ano, int mes) async =>
      Resumo.fromJson((await _dio.get('/resumo', queryParameters: {'ano': ano, 'mes': mes})).data);
}

/// Mensagem amigável para mostrar ao usuário.
String mensagemErro(Object e) {
  if (e is DioException) {
    if (e.error is SessaoExpirada) return e.error.toString();
    final s = e.response?.statusCode;
    if (s == 400) {
      final erros = e.response?.data is Map ? (e.response!.data['errors'] as Map?)?.values.expand((v) => v as List) : null;
      return erros?.join('\n') ?? 'Dados inválidos.';
    }
    if (s == 401) return 'Sessão expirada. Entre novamente.';
    if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout) {
      return 'Não consegui falar com o servidor. Verifique a conexão.';
    }
    return 'Erro do servidor${s != null ? ' ($s)' : ''}.';
  }
  return 'Algo deu errado: $e';
}
