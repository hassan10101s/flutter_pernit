import 'package:equatable/equatable.dart';

import 'downtime_record.dart';
import 'production_batch_summary.dart';
import 'production_consumption.dart';
import 'production_delivery.dart';
import 'production_phase.dart';
import 'production_requirement.dart';
import 'production_silo_balance.dart';

class ProductionWorkflowOrder extends Equatable {
  final int id;
  final String orderNo;
  final String? displayOrderNo;
  final int productId;
  final String productName;
  final int formulaId;
  final String formulaName;
  final int productionLineId;
  final String productionLineName;
  final int warehouseId;
  final String warehouseName;
  final String plannedQuantityKg;
  final String? plannedMaterialConsumptionKg;
  final String acceptedTons;
  final String rejectedTons;
  final String heldTons;
  final double packingFilledKg, packingRemainingKg;
  final String outputMode;
  final String status;
  final String runtimeStatus;
  final String totalDeliveredKg;
  final String totalConsumedKg;
  final int actualRunningSeconds;
  final List<ProductionPhase> phases;
  final List<ProductionSiloBalance> silos;
  final List<ProductionDelivery> deliveries;
  final List<ProductionConsumption> consumptions;
  final List<ProductionBatchSummary> batches;
  final List<DowntimeRecord> downtimes;

  const ProductionWorkflowOrder({
    required this.id,
    required this.orderNo,
    this.displayOrderNo,
    required this.productId,
    required this.productName,
    required this.formulaId,
    required this.formulaName,
    required this.productionLineId,
    required this.productionLineName,
    required this.warehouseId,
    required this.warehouseName,
    required this.plannedQuantityKg,
    this.plannedMaterialConsumptionKg,
    this.acceptedTons = '0',
    this.rejectedTons = '0',
    this.heldTons = '0',
    this.outputMode = 'packed',
    this.packingFilledKg = 0,
    this.packingRemainingKg = 0,
    required this.status,
    required this.runtimeStatus,
    required this.totalDeliveredKg,
    required this.totalConsumedKg,
    required this.actualRunningSeconds,
    this.phases = const [],
    this.silos = const [],
    this.deliveries = const [],
    this.consumptions = const [],
    this.batches = const [],
    this.downtimes = const [],
  });

  List<ProductionRequirement> get currentRequirements => phases
      .where((phase) => phase.isCurrent)
      .expand((phase) => phase.requirements)
      .toList(growable: false);

  @override
  List<Object?> get props => [
    id,
    orderNo,
    displayOrderNo,
    productId,
    productName,
    formulaId,
    formulaName,
    productionLineId,
    productionLineName,
    warehouseId,
    warehouseName,
    plannedQuantityKg,
    plannedMaterialConsumptionKg,
    acceptedTons,
    rejectedTons,
    heldTons,
    outputMode,
    packingFilledKg,
    packingRemainingKg,
    status,
    runtimeStatus,
    totalDeliveredKg,
    totalConsumedKg,
    actualRunningSeconds,
    phases,
    silos,
    deliveries,
    consumptions,
    batches,
    downtimes,
  ];
}
