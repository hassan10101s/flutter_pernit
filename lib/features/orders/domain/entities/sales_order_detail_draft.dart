import 'package:equatable/equatable.dart';

class SalesOrderDetailDraft extends Equatable {
  final int salesOrderId;
  final int productId;
  final String quantity;
  final String? loadedQuantity;
  final String? priceUnit;

  const SalesOrderDetailDraft({
    required this.salesOrderId,
    required this.productId,
    required this.quantity,
    this.loadedQuantity,
    this.priceUnit,
  });

  bool get isValid {
    final qty = double.tryParse(quantity.trim());
    return salesOrderId > 0 &&
        productId > 0 &&
        qty != null &&
        qty > 0;
  }

  @override
  List<Object?> get props => [
    salesOrderId,
    productId,
    quantity,
    loadedQuantity,
    priceUnit,
  ];
}
