import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/value_objects/erp_decimal.dart';

void main() {
  group('ErpDecimal', () {
    test('normalizes without converting through double', () {
      expect(ErpDecimal.parse(' +00120.3400 ').value, '120.34');
      expect(ErpDecimal.parse('-0.000').value, '0');
      expect(
        ErpDecimal.parse('999999999999999999.000001').toJson(),
        '999999999999999999.000001',
      );
    });

    test('rejects non-decimal and exponent formats', () {
      expect(ErpDecimal.tryParse('1e3'), isNull);
      expect(ErpDecimal.tryParse('NaN'), isNull);
      expect(() => ErpDecimal.parse(''), throwsFormatException);
    });

    test('compares values exactly at different scales', () {
      expect(ErpDecimal.parse('10.01').compareTo(ErpDecimal.parse('10')), 1);
      expect(ErpDecimal.parse('-2.5').compareTo(ErpDecimal.parse('-2.49')), -1);
      expect(ErpDecimal.parse('1.2300'), ErpDecimal.parse('1.23'));
    });
  });
}
