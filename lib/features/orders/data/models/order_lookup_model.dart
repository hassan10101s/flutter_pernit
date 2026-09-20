import '../../../../core/helpers/json_helpers.dart';
import '../../domain/orders_domain.dart';

OrderLookup lookupFromJson(
  Map<String, dynamic> json, {
  required List<String> labelKeys,
  required List<String> subtitleKeys,
}) {
  final id = readInt(json['id']) ?? 0;
  final label = firstString(json, labelKeys) ?? id.toString();
  final subtitle = subtitleKeys
      .map((key) => readString(json[key]))
      .whereType<String>()
      .where((value) => value.trim().isNotEmpty && value.trim() != label)
      .join(' | ');

  return OrderLookup(
    id: id,
    label: label,
    subtitle: subtitle.isEmpty ? null : subtitle,
    metadata: {
      for (final entry in json.entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    },
  );
}
