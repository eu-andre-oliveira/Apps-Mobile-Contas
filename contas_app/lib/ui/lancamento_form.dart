import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'format.dart';

Future<void> abrirLancamentoForm(BuildContext context, {Lancamento? existente}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => LancamentoForm(existente: existente),
    );

class LancamentoForm extends ConsumerStatefulWidget {
  const LancamentoForm({super.key, this.existente});
  final Lancamento? existente;
  @override
  ConsumerState<LancamentoForm> createState() => _LancamentoFormState();
}

class _LancamentoFormState extends ConsumerState<LancamentoForm> {
  final _chave = GlobalKey<FormState>();
  late final _descricao = TextEditingController(text: widget.existente?.descricao);
  late final _valor = TextEditingController(
      text: widget.existente == null ? '' : widget.existente!.valor.toStringAsFixed(2).replaceAll('.', ','));
  late Tipo _tipo = widget.existente?.tipo ?? Tipo.despesa;
  late DateTime _data = widget.existente?.data ?? DateTime.now();
  late bool _efetivado = widget.existente?.efetivado ?? true;
  String? _contaId;
  String? _categoriaId;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _contaId = widget.existente?.contaId;
    _categoriaId = widget.existente?.categoriaId;
  }

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_chave.currentState!.validate()) return;
    setState(() => _salvando = true);
    final api = ref.read(apiProvider);
    final valor = lerValor(_valor.text)!;
    try {
      if (widget.existente == null) {
        await api.criarLancamento(_contaId!, _categoriaId, _descricao.text.trim(), valor, _data, _tipo, _efetivado);
      } else {
        await api.editarLancamento(widget.existente!.id, _contaId!, _categoriaId, _descricao.text.trim(), valor, _data, _tipo, _efetivado);
      }
      recarregarTudo(ref);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _salvando = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagemErro(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final contas = ref.watch(contasProvider);
    final categorias = ref.watch(categoriasProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _chave,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.existente == null ? 'Novo lançamento' : 'Editar lançamento', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            SegmentedButton<Tipo>(
              segments: const [
                ButtonSegment(value: Tipo.despesa, label: Text('Despesa'), icon: Icon(Icons.arrow_downward)),
                ButtonSegment(value: Tipo.receita, label: Text('Receita'), icon: Icon(Icons.arrow_upward)),
              ],
              selected: {_tipo},
              onSelectionChanged: (s) => setState(() { _tipo = s.first; _categoriaId = null; }),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descricao,
              decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder()),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a descrição' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _valor,
              decoration: const InputDecoration(labelText: 'Valor', prefixText: r'R$ ', border: OutlineInputBorder()),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final n = lerValor(v ?? '');
                return (n == null || n <= 0) ? 'Informe um valor maior que zero' : null;
              },
            ),
            const SizedBox(height: 12),
            contas.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text(mensagemErro(e)),
              data: (lista) {
                if (lista.isEmpty) {
                  return const Text('Cadastre uma conta na aba "Contas" antes de lançar.');
                }
                _contaId ??= lista.first.id;
                return DropdownButtonFormField<String>(
                  initialValue: lista.any((c) => c.id == _contaId) ? _contaId : lista.first.id,
                  decoration: const InputDecoration(labelText: 'Conta', border: OutlineInputBorder()),
                  items: [for (final c in lista) DropdownMenuItem(value: c.id, child: Text(c.nome))],
                  onChanged: (v) => _contaId = v,
                );
              },
            ),
            const SizedBox(height: 12),
            categorias.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (lista) {
                final doTipo = lista.where((c) => c.tipo == _tipo).toList();
                return DropdownButtonFormField<String?>(
                  key: ValueKey(_tipo),
                  initialValue: doTipo.any((c) => c.id == _categoriaId) ? _categoriaId : null,
                  decoration: const InputDecoration(labelText: 'Categoria', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Sem categoria')),
                    for (final c in doTipo) DropdownMenuItem(value: c.id, child: Text(c.nome)),
                  ],
                  onChanged: (v) => _categoriaId = v,
                );
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text('${_data.day.toString().padLeft(2, '0')}/${_data.month.toString().padLeft(2, '0')}/${_data.year}'),
              trailing: const Icon(Icons.edit_calendar),
              onTap: () async {
                final d = await showDatePicker(
                    context: context, initialDate: _data, firstDate: DateTime(2000), lastDate: DateTime(2100));
                if (d != null) setState(() => _data = d);
              },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_tipo == Tipo.despesa ? 'Já foi pago' : 'Já foi recebido'),
              value: _efetivado,
              onChanged: (v) => setState(() => _efetivado = v),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _salvando ? null : _salvar,
              child: _salvando
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Salvar'),
            ),
          ]),
        ),
      ),
    );
  }
}
