import 'package:equatable/equatable.dart';

class ProductionOrderDraft extends Equatable {
  final int productId;
  final int formulaId;
  final String totalTons;
  final String status;
  final DateTime? scheduledStart;
  final int? warehouseFinishedGoodsId;

  const ProductionOrderDraft({
    required this.productId,
    required this.formulaId,
    required this.totalTons,
    this.status = 'planned',
    this.scheduledStart,
    this.warehouseFinishedGoodsId,
  });

  bool get isValid {
    final tons = double.tryParse(totalTons.trim());
    return productId > 0 &&
        formulaId > 0 &&
        tons != null &&
        tons > 0 &&
        status.trim().isNotEmpty;
  }

  @override
  List<Object?> get props => [
    productId,
    formulaId,
    totalTons,
    status,
    scheduledStart,
    warehouseFinishedGoodsId,
  ];
}
