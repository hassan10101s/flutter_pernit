import 'package:equatable/equatable.dart';

class PurchaseOrderQuery extends Equatable {
  final int page;
  final String? search;
  final String? status;
  final bool? isClosed;
  final bool? includeClosed;
  final int? supplierId;
  final int? createdById;
  final DateTime? createdAfter;
  final DateTime? createdBefore;
  final DateTime? expectedAfter;
  final DateTime? expectedBefore;
  final String ordering;

  const PurchaseOrderQuery({
    this.page = 1,
    this.search,
    this.status,
    this.isClosed,
    this.includeClosed,
    this.supplierId,
    this.createdById,
    this.createdAfter,
    this.createdBefore,
    this.expectedAfter,
    this.expectedBefore,
    this.ordering = '-created_at',
  });

  @override
  List<Object?> get props => [
    page,
    search,
    status,
    isClosed,
    includeClosed,
    supplierId,
    createdById,
    createdAfter,
    createdBefore,
    expectedAfter,
    expectedBefore,
    ordering,
  ];
}
