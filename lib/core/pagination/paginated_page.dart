import 'package:equatable/equatable.dart';

class PaginatedPage<T> extends Equatable {
  final List<T> items;
  final int page;
  final int totalCount;
  final bool hasMore;

  const PaginatedPage({
    required this.items,
    required this.page,
    required this.totalCount,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, page, totalCount, hasMore];
}
