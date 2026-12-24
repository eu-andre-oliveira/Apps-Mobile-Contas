import 'package:intl/intl.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
String moeda(double v) => _moeda.format(v);

String diaMes(DateTime d) => DateFormat('dd/MM', 'pt_BR').format(d);
String mesAno(DateTime d) {
  final s = DateFormat("MMMM 'de' y", 'pt_BR').format(d);
  return s[0].toUpperCase() + s.substring(1);
}

/// Aceita "1234,56", "1.234,56" e "1234.56".
double? lerValor(String texto) {
  var t = texto.replaceAll(RegExp(r'[^0-9,.\-]'), '');
  if (t.contains(',')) t = t.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(t);
}
