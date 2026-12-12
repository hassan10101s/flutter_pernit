String formatSiloTons(double kg) =>
    (kg / 1000).toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');

String formatSiloTonsFromKgText(String quantityKg) {
  final mass = double.tryParse(quantityKg);
  return mass == null ? '—' : formatSiloTons(mass);
}
