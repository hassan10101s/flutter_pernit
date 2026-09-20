import 'package:equatable/equatable.dart';

class SalesOrderQuery extends Equatable {
  final int page;
  final String? search;
  final String? status;

  const SalesOrderQuery({this.page = 1, this.search, this.status});

  @override
  List<Object?> get props => [page, search, status];
}
