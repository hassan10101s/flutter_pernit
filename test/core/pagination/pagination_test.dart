import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/pagination/paginated_page.dart';
import 'package:flutter_pernit/core/pagination/pagination_filter_state.dart';

void main() {
  test('paginated page compares all paging metadata', () {
    const first = PaginatedPage<int>(
      items: [1, 2],
      page: 1,
      totalCount: 3,
      hasMore: true,
    );
    const same = PaginatedPage<int>(
      items: [1, 2],
      page: 1,
      totalCount: 3,
      hasMore: true,
    );

    expect(first, same);
  });

  test('filter state emits only active server query parameters', () {
    final state = PaginationFilterState(
      page: 3,
      search: '  PO-41 ',
      ordering: '-created_at',
      filters: const {
        'status': 'ordered',
        'supplier': 7,
        'created_by': null,
        'tags': <String>[],
      },
    );

    expect(state.activeFilterCount, 2);
    expect(state.toQueryParameters(), {
      'page': 3,
      'search': 'PO-41',
      'ordering': '-created_at',
      'status': 'ordered',
      'supplier': 7,
    });
    expect(state.applyFilters(const {'status': 'received'}).page, 1);
  });
}
