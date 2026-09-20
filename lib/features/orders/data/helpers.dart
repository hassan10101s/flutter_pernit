export '../../../core/helpers/json_helpers.dart';
export '../../../core/network/network_guard.dart';
export '../../../core/pagination/page_payload.dart';

Map<String, dynamic> reasonPayload(String? reason) {
  final normalized = reason?.trim();
  return {
    if (normalized != null && normalized.isNotEmpty) 'reason': normalized,
  };
}
