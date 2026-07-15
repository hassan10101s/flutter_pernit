import 'package:equatable/equatable.dart';

class PaginationFilterState extends Equatable {
  final int page;
  final String search;
  final String ordering;
  final Map<String, Object?> filters;

  PaginationFilterState({
    this.page = 1,
    this.search = '',
    this.ordering = '',
    Map<String, Object?> filters = const {},
  }) : assert(page > 0),
       filters = Map.unmodifiable(filters);

  int get activeFilterCount => filters.values.where(_isActiveValue).length;

  Map<String, Object?> toQueryParameters() {
    return {
      'page': page,
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (ordering.trim().isNotEmpty) 'ordering': ordering.trim(),
      for (final entry in filters.entries)
        if (_isActiveValue(entry.value)) entry.key: entry.value,
    };
  }

  PaginationFilterState copyWith({
    int? page,
    String? search,
    String? ordering,
    Map<String, Object?>? filters,
  }) {
    return PaginationFilterState(
      page: page ?? this.page,
      search: search ?? this.search,
      ordering: ordering ?? this.ordering,
      filters: filters ?? this.filters,
    );
  }

  PaginationFilterState applyFilters(Map<String, Object?> nextFilters) {
    return copyWith(page: 1, filters: nextFilters);
  }

  PaginationFilterState clearFilters() {
    return PaginationFilterState(search: search, ordering: ordering);
  }

  @override
  List<Object?> get props => [page, search, ordering, filters];
}

bool _isActiveValue(Object? value) {
  return switch (value) {
    null => false,
    String text => text.trim().isNotEmpty,
    Iterable<Object?> items => items.isNotEmpty,
    _ => true,
  };
}
