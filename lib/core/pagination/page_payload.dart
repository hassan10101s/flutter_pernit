import '../helpers/json_helpers.dart';

class PagePayload {
  final List<Map<String, dynamic>> items;
  final int totalCount;
  final bool hasMore;

  const PagePayload({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });
}

PagePayload pageFromPayload(Object? payload) {
  if (payload is Map<String, dynamic>) {
    final results = payload['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = readInt(payload['count']) ?? items.length;
    final next = payload['next'];
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  final items = listFromPayload(payload);
  return PagePayload(
    items: items,
    totalCount: items.length,
    hasMore: false,
  );
}
