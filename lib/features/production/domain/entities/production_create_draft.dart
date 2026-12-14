import 'package:equatable/equatable.dart';

class ProductionCreateDraft extends Equatable {
  final int productId;
  final int formulaId;
  final String plannedQuantity;
  final String plannedUnit;
  final int productionLineId;
  final int warehouseId;
  final DateTime? scheduledStart;
  final int? sourceSalesOrderId;
  final String? notes;

  final String outputMode;

  const ProductionCreateDraft({
    required this.productId,
    required this.formulaId,
    required this.plannedQuantity,
    required this.plannedUnit,
    required this.productionLineId,
    required this.warehouseId,
    this.outputMode = 'silo',
    this.scheduledStart,
    this.sourceSalesOrderId,
    this.notes,
  });

  bool get isValid =>
      productId > 0 &&
      formulaId > 0 &&
      productionLineId > 0 &&
      warehouseId > 0 &&
      (outputMode == 'silo' ||
          outputMode == 'packed' ||
          outputMode == 'bulk') &&
      (plannedUnit == 'kg' || plannedUnit == 'ton') &&
      (double.tryParse(plannedQuantity) ?? 0) > 0;

  @override
  List<Object?> get props => [
    productId,
    formulaId,
    plannedQuantity,
    plannedUnit,
    productionLineId,
    warehouseId,
    outputMode,
    scheduledStart,
    sourceSalesOrderId,
    notes,
  ];
}
