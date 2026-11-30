import 'package:flutter_test/flutter_test.dart';

import 'package:coliseo_fitness/utils/formato.dart';

void main() {
  test('dinero agrega separador de miles', () {
    expect(dinero(600), '\$600');
    expect(dinero(1200), '\$1,200');
    expect(dinero(1234567), '\$1,234,567');
  });

  test('diasTxt usa singular y plural', () {
    expect(diasTxt(1), '1 día');
    expect(diasTxt(12), '12 días');
  });

  test('numTxt quita el .0', () {
    expect(numTxt(78.0), '78');
    expect(numTxt(78.5), '78.5');
  });

  test('fechaLarga y fechaCortaIso', () {
    expect(fechaLarga(DateTime(2026, 11, 28)), '28 nov 2026');
    expect(fechaLarga(null), '—');
    expect(fechaCortaIso('2026-11-28'), '28 nov');
  });

  test('inicial', () {
    expect(inicial('carlos'), 'C');
    expect(inicial('  '), '?');
  });
}
