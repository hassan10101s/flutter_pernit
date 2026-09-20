import 'package:equatable/equatable.dart';

class ProductionOrderQuery extends Equatable {
  final int page;
  final String? search;
  final String? status;

  const ProductionOrderQuery({this.page = 1, this.search, this.status});

  @override
  List<Object?> get props => [page, search, status];
}
