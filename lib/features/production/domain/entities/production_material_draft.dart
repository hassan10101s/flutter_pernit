import 'package:equatable/equatable.dart';

class ProductionMaterialDraft extends Equatable {
  final int productionOrderId;
  final int receivedRawMaterialId;
  final String? quantityTons;

  const ProductionMaterialDraft({
    required this.productionOrderId,
    required this.receivedRawMaterialId,
    this.quantityTons,
  });

  bool get isValid {
    final qty = quantityTons?.trim();
    final parsed = qty == null ? null : double.tryParse(qty);
    return productionOrderId > 0 &&
        receivedRawMaterialId > 0 &&
        (qty == null || qty.isEmpty || (parsed != null && parsed > 0));
  }

  @override
  List<Object?> get props => [
    productionOrderId,
    receivedRawMaterialId,
    quantityTons,
  ];
}
