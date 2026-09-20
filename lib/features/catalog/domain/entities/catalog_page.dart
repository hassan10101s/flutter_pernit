import 'package:equatable/equatable.dart';

class CatalogPage<T> extends Equatable {
  final List<T> items;
  final int count;
  final int page;
  final bool hasMore;

  const CatalogPage({
    required this.items,
    required this.count,
    required this.page,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, count, page, hasMore];
}
