int? readInt(Object? value, [List<String>? keys]) {
  if (value is Map<String, dynamic> && keys != null) {
    for (final key in keys) {
      final v = value[key];
      final res = readInt(v);
      if (res != null) return res;
    }
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '');
}

double? readDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '');
}

String? readString(Object? value, [String? key]) {
  if (value is Map<String, dynamic> && key != null) {
    return readString(value[key]);
  }
  final normalized = value?.toString().trim();
  if (normalized == null || normalized.isEmpty || normalized == 'null') {
    return null;
  }
  return normalized;
}

bool readBool(Object? value) {
  if (value is bool) {
    return value;
  }
  final normalized = value?.toString().trim().toLowerCase();
  return normalized == 'true' || normalized == '1' || normalized == 'yes';
}

bool? readNullableBool(Object? value) {
  if (value is bool) {
    return value;
  }
  final normalized = readString(value)?.toLowerCase();
  if (normalized == 'true' || normalized == '1') {
    return true;
  }
  if (normalized == 'false' || normalized == '0') {
    return false;
  }
  return null;
}

DateTime? readDate(Object? value, [String? key]) {
  if (value is Map<String, dynamic> && key != null) {
    return readDate(value[key]);
  }
  final text = readString(value);
  return text == null ? null : DateTime.tryParse(text);
}

DateTime? readDateTime(Object? value, [String? key]) => readDate(value, key);

List<dynamic> readList(Object? value) {
  return value is List<dynamic> ? value : const [];
}

Map<String, dynamic> readMap(Object? value) {
  return value is Map<String, dynamic> ? value : const {};
}

String? readUserLabel(Object? value) {
  if (value is Map<String, dynamic>) {
    return readString(value['username']) ??
        readString(value['name']) ??
        readString(value['id']);
  }
  return readString(value);
}

String? readFirstString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = readString(json, key);
    if (value != null) {
      return value;
    }
  }
  return null;
}

String? firstString(Map<String, dynamic> json, List<String> keys) =>
    readFirstString(json, keys);

String joinLabel(String? prefix, String label) {
  if (prefix == null || prefix.trim().isEmpty) {
    return label;
  }
  return '$prefix - $label';
}

List<Map<String, dynamic>> listFromPayload(Object? payload) {
  if (payload is List<dynamic>) {
    return payload.whereType<Map<String, dynamic>>().toList(growable: false);
  }
  if (payload is Map<String, dynamic>) {
    final results = payload['results'];
    if (results is List<dynamic>) {
      return results.whereType<Map<String, dynamic>>().toList(growable: false);
    }
  }
  return const [];
}

Map<String, dynamic> mapFromResponse(Object? payload) {
  if (payload is Map<String, dynamic>) {
    return payload;
  }
  throw const FormatException('Unexpected response format');
}

String? formatDate(DateTime? date) {
  if (date == null) {
    return null;
  }
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
