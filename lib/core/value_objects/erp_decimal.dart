import 'package:equatable/equatable.dart';

/// An exact decimal value used at ERP boundaries.
///
/// Values are stored and serialized as normalized strings. No binary floating
/// point conversion is performed, so inventory quantities keep their exact
/// server representation.
class ErpDecimal extends Equatable implements Comparable<ErpDecimal> {
  final String value;

  const ErpDecimal._(this.value);

  factory ErpDecimal.parse(String source) {
    final normalized = _normalize(source);
    if (normalized == null) {
      throw FormatException('Invalid ERP decimal value', source);
    }
    return ErpDecimal._(normalized);
  }

  static ErpDecimal? tryParse(String? source) {
    if (source == null) {
      return null;
    }
    final normalized = _normalize(source);
    return normalized == null ? null : ErpDecimal._(normalized);
  }

  bool get isZero => value == '0';

  bool get isPositive => !isZero && !value.startsWith('-');

  bool get isNegative => value.startsWith('-');

  String toJson() => value;

  @override
  int compareTo(ErpDecimal other) {
    final left = _parts(value);
    final right = _parts(other.value);
    final scale = left.$2 > right.$2 ? left.$2 : right.$2;
    final leftScaled = left.$1 * _powerOfTen(scale - left.$2);
    final rightScaled = right.$1 * _powerOfTen(scale - right.$2);
    return leftScaled.compareTo(rightScaled);
  }

  @override
  String toString() => value;

  @override
  List<Object?> get props => [value];
}

String? _normalize(String source) {
  final value = source.trim();
  if (!RegExp(r'^[+-]?\d+(?:\.\d+)?$').hasMatch(value)) {
    return null;
  }

  var unsigned = value;
  var isNegative = false;
  if (unsigned.startsWith('-')) {
    isNegative = true;
    unsigned = unsigned.substring(1);
  } else if (unsigned.startsWith('+')) {
    unsigned = unsigned.substring(1);
  }

  final separator = unsigned.indexOf('.');
  var integer = separator == -1 ? unsigned : unsigned.substring(0, separator);
  var fraction = separator == -1 ? '' : unsigned.substring(separator + 1);
  integer = integer.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  fraction = fraction.replaceFirst(RegExp(r'0+$'), '');

  final normalized = fraction.isEmpty ? integer : '$integer.$fraction';
  if (normalized == '0') {
    return '0';
  }
  return isNegative ? '-$normalized' : normalized;
}

(BigInt, int) _parts(String value) {
  final separator = value.indexOf('.');
  if (separator == -1) {
    return (BigInt.parse(value), 0);
  }
  final scale = value.length - separator - 1;
  return (BigInt.parse(value.replaceFirst('.', '')), scale);
}

BigInt _powerOfTen(int exponent) {
  var result = BigInt.one;
  for (var index = 0; index < exponent; index++) {
    result *= BigInt.from(10);
  }
  return result;
}
