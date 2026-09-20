import 'package:equatable/equatable.dart';

class PurchaseOrderDraft extends Equatable {
  final int supplierId;
  final String status;
  final DateTime? expectedDate;
  final String? notes;

  const PurchaseOrderDraft({
    required this.supplierId,
    this.status = 'draft',
    this.expectedDate,
    this.notes,
  });

  bool get isValid =>
      supplierId > 0 &&
      const {'draft', 'ordered', 'received', 'cancelled'}.contains(status);

  @override
  List<Object?> get props => [supplierId, status, expectedDate, notes];
}
