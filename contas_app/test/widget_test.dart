import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/ui/format.dart';

void main() {
  test('lerValor aceita formatos brasileiros e simples', () {
    expect(lerValor('1.234,56'), 1234.56);
    expect(lerValor('1234,5'), 1234.5);
    expect(lerValor('12.5'), 12.5);
    expect(lerValor('abc'), isNull);
  });
}
