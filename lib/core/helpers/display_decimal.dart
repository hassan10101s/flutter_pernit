/// Group the integer digits without rounding or changing the fractional scale.
String displayDecimal(String value) {
  if (!RegExp(r'^-?\d+(?:\.\d+)?$').hasMatch(value)) return value;
  final parts = value.split('.');
  final grouped = parts.first.replaceAllMapped(
    RegExp(r'\d(?=(?:\d{3})+$)'),
    (match) => '${match[0]},',
  );
  return parts.length == 1 ? grouped : '$grouped.${parts.last}';
}
