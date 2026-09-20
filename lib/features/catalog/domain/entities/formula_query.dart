import 'package:equatable/equatable.dart';

class FormulaQuery extends Equatable {
  final int page;
  final String? search;
  final int? productId;
  final String? status;
  final bool? isDefault;
  final String ordering;

  const FormulaQuery({
    this.page = 1,
    this.search,
    this.productId,
    this.status,
    this.isDefault,
    this.ordering = '-created_at',
  });

  @override
  List<Object?> get props => [
    page,
    search,
    productId,
    status,
    isDefault,
    ordering,
  ];
}
