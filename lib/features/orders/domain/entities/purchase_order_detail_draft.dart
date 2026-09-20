import 'package:equatable/equatable.dart';

class PurchaseOrderDetailDraft extends Equatable {
  final int purchaseOrderId;
  final int rawMaterialId;
  final int unitId;
  final String quantity;
  final String? priceUnit;

  const PurchaseOrderDetailDraft({
    required this.purchaseOrderId,
    required this.rawMaterialId,
    required this.unitId,
    required this.quantity,
    this.priceUnit,
  });

  bool get isValid {
    final qty = double.tryParse(quantity.trim());
    return purchaseOrderId > 0 &&
        rawMaterialId > 0 &&
        unitId > 0 &&
        qty != null &&
        qty > 0;
  }

  @override
  List<Object?> get props => [
    purchaseOrderId,
    rawMaterialId,
    unitId,
    quantity,
    priceUnit,
  ];
}
