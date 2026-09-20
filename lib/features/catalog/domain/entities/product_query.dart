import 'package:equatable/equatable.dart';

class ProductQuery extends Equatable {
  final int page;
  final String? search;
  final String ordering;

  const ProductQuery({this.page = 1, this.search, this.ordering = 'name'});

  @override
  List<Object?> get props => [page, search, ordering];
}
