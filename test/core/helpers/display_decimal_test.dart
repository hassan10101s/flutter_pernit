import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/helpers/display_decimal.dart';

void main() {
  test('invoice display preserves fractional scale and exact large values', () {
    expect(displayDecimal('430000.00'), '430,000.00');
    expect(
      displayDecimal('-1234567890123456789.00120'),
      '-1,234,567,890,123,456,789.00120',
    );
    expect(displayDecimal('0.002'), '0.002');
    expect(displayDecimal('—'), '—');
    expect(displayDecimal('SI-2026-0481'), 'SI-2026-0481');
  });
}
