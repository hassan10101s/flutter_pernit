import 'package:equatable/equatable.dart';

import '../../../core/domain/entities/workflow_info.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/pagination/paginated_page.dart';
import 'production_domain.dart';

class ProductionRequirement extends Equatable {
  final int id;
  final int rawMaterialId;
  final String rawMaterialName;
  final String requiredQuantityKg;

  const ProductionRequirement({
    required this.id,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.requiredQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    rawMaterialId,
    rawMaterialName,
    requiredQuantityKg,
  ];
}

class ProductionPhase extends Equatable {
  final int id;
  final int sequence;
  final int formulaId;
  final String formulaCode;
  final int formulaVersion;
  final String plannedInputKg;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final List<ProductionRequirement> requirements;

  const ProductionPhase({
    required this.id,
    required this.sequence,
    required this.formulaId,
    required this.formulaCode,
    required this.formulaVersion,
    required this.plannedInputKg,
    this.startedAt,
    this.endedAt,
    this.requirements = const [],
  });

  bool get isCurrent => endedAt == null;

  @override
  List<Object?> get props => [
    id,
    sequence,
    formulaId,
    formulaCode,
    formulaVersion,
    plannedInputKg,
    startedAt,
    endedAt,
    requirements,
  ];
}

class ProductionSiloBalance extends Equatable {
  final int id;
  final String code;
  final String name;
  final int? rawMaterialId;
  final String availableQuantityKg;

  const ProductionSiloBalance({
    required this.id,
    required this.code,
    required this.name,
    this.rawMaterialId,
    required this.availableQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    rawMaterialId,
    availableQuantityKg,
  ];
}

class ProductionDelivery extends Equatable {
  final int id;
  final int requirementId;
  final int siloId;
  final String sourceLabel;
  final String deliveredQuantityKg;
  final int? sourceBagCount;
  final String? nominalQuantityKg;
  final bool varianceWarning;
  final DateTime? recordedAt;

  const ProductionDelivery({
    required this.id,
    required this.requirementId,
    required this.siloId,
    required this.sourceLabel,
    required this.deliveredQuantityKg,
    this.sourceBagCount,
    this.nominalQuantityKg,
    this.varianceWarning = false,
    this.recordedAt,
  });

  @override
  List<Object?> get props => [
    id,
    requirementId,
    siloId,
    sourceLabel,
    deliveredQuantityKg,
    sourceBagCount,
    nominalQuantityKg,
    varianceWarning,
    recordedAt,
  ];
}

class ProductionConsumption extends Equatable {
  final int id;
  final int requirementId;
  final int siloId;
  final String rawMaterialName;
  final String consumedQuantityKg;
  final int? reversesConsumptionId;
  final bool varianceWarning;
  final DateTime? recordedAt;

  const ProductionConsumption({
    required this.id,
    required this.requirementId,
    required this.siloId,
    required this.rawMaterialName,
    required this.consumedQuantityKg,
    this.reversesConsumptionId,
    this.varianceWarning = false,
    this.recordedAt,
  });

  bool get isReversal => reversesConsumptionId != null;

  @override
  List<Object?> get props => [
    id,
    requirementId,
    siloId,
    rawMaterialName,
    consumedQuantityKg,
    reversesConsumptionId,
    varianceWarning,
    recordedAt,
  ];
}

class ProductionWorkflowOrder extends Equatable {
  final int id;
  final String orderNo;
  final int productId;
  final String productName;
  final int formulaId;
  final String formulaName;
  final int productionLineId;
  final String productionLineName;
  final int warehouseId;
  final String warehouseName;
  final String plannedQuantityKg;
  final String status;
  final String runtimeStatus;
  final String totalDeliveredKg;
  final String totalConsumedKg;
  final int actualRunningSeconds;
  final List<ProductionPhase> phases;
  final List<ProductionSiloBalance> silos;
  final List<ProductionDelivery> deliveries;
  final List<ProductionConsumption> consumptions;

  const ProductionWorkflowOrder({
    required this.id,
    required this.orderNo,
    required this.productId,
    required this.productName,
    required this.formulaId,
    required this.formulaName,
    required this.productionLineId,
    required this.productionLineName,
    required this.warehouseId,
    required this.warehouseName,
    required this.plannedQuantityKg,
    required this.status,
    required this.runtimeStatus,
    required this.totalDeliveredKg,
    required this.totalConsumedKg,
    required this.actualRunningSeconds,
    this.phases = const [],
    this.silos = const [],
    this.deliveries = const [],
    this.consumptions = const [],
  });

  List<ProductionRequirement> get currentRequirements => phases
      .where((phase) => phase.isCurrent)
      .expand((phase) => phase.requirements)
      .toList(growable: false);

  @override
  List<Object?> get props => [
    id,
    orderNo,
    productId,
    productName,
    formulaId,
    formulaName,
    productionLineId,
    productionLineName,
    warehouseId,
    warehouseName,
    plannedQuantityKg,
    status,
    runtimeStatus,
    totalDeliveredKg,
    totalConsumedKg,
    actualRunningSeconds,
    phases,
    silos,
    deliveries,
    consumptions,
  ];
}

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

  const ProductionCreateDraft({
    required this.productId,
    required this.formulaId,
    required this.plannedQuantity,
    required this.plannedUnit,
    required this.productionLineId,
    required this.warehouseId,
    this.scheduledStart,
    this.sourceSalesOrderId,
    this.notes,
  });

  bool get isValid =>
      productId > 0 &&
      formulaId > 0 &&
      productionLineId > 0 &&
      warehouseId > 0 &&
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
    scheduledStart,
    sourceSalesOrderId,
    notes,
  ];
}

class EligibleMaterialSource extends Equatable {
  final int id;
  final String sourceType;
  final String label;
  final String rawMaterialName;
  final String receiptBatchCode;
  final String supplierLotNo;
  final String availableQuantityKg;
  final int? availableBags;
  final String handlingMode;

  const EligibleMaterialSource({
    required this.id,
    required this.sourceType,
    required this.label,
    required this.rawMaterialName,
    required this.receiptBatchCode,
    required this.supplierLotNo,
    required this.availableQuantityKg,
    this.availableBags,
    required this.handlingMode,
  });

  bool get canReserve => sourceType != 'bulk_warehouse';

  @override
  List<Object?> get props => [
    id,
    sourceType,
    label,
    rawMaterialName,
    receiptBatchCode,
    supplierLotNo,
    availableQuantityKg,
    availableBags,
    handlingMode,
  ];
}

class MaterialReservationDraft extends Equatable {
  final int requirementId;
  final EligibleMaterialSource source;
  final String quantity;
  final String unit;

  const MaterialReservationDraft({
    required this.requirementId,
    required this.source,
    required this.quantity,
    required this.unit,
  });

  bool get isValid =>
      requirementId > 0 &&
      source.canReserve &&
      (double.tryParse(quantity) ?? 0) > 0 &&
      (unit == 'kg' || unit == 'ton');

  @override
  List<Object?> get props => [requirementId, source, quantity, unit];
}

class MaterialDeliveryDraft extends Equatable {
  final int requirementId;
  final int siloId;
  final EligibleMaterialSource source;
  final String quantity;
  final String unit;
  final int? bagCount;
  final String? actualQuantity;
  final String? weightImagePath;
  final String? notes;

  const MaterialDeliveryDraft({
    required this.requirementId,
    required this.siloId,
    required this.source,
    required this.quantity,
    required this.unit,
    this.bagCount,
    this.actualQuantity,
    this.weightImagePath,
    this.notes,
  });

  bool get isRework => source.sourceType == 'rework_lot';
  bool get isBulk => source.sourceType == 'bulk_warehouse';

  bool get isValid {
    if (requirementId <= 0 || siloId <= 0 || (unit != 'kg' && unit != 'ton')) {
      return false;
    }
    if (isRework) {
      return (bagCount ?? 0) > 0 &&
          (double.tryParse(actualQuantity ?? '') ?? 0) > 0 &&
          (weightImagePath?.trim().isNotEmpty ?? false);
    }
    return (double.tryParse(quantity) ?? 0) > 0 &&
        (isBulk || (weightImagePath?.trim().isNotEmpty ?? false));
  }

  @override
  List<Object?> get props => [
    requirementId,
    siloId,
    source,
    quantity,
    unit,
    bagCount,
    actualQuantity,
    weightImagePath,
    notes,
  ];
}

class MaterialConsumptionDraft extends Equatable {
  final int requirementId;
  final int siloId;
  final String quantity;
  final String unit;
  final String? notes;

  const MaterialConsumptionDraft({
    required this.requirementId,
    required this.siloId,
    required this.quantity,
    required this.unit,
    this.notes,
  });

  bool get isValid =>
      requirementId > 0 &&
      siloId > 0 &&
      (double.tryParse(quantity) ?? 0) > 0 &&
      (unit == 'kg' || unit == 'ton');

  @override
  List<Object?> get props => [requirementId, siloId, quantity, unit, notes];
}

enum ProductionWorkflowLookupType {
  products,
  formulas,
  productionLines,
  warehouses,
  salesOrders,
  packageSpecs,
}

abstract class ProductionWorkflowRepository {
  Future<ApiResult<ProductionWorkflowOrder>> loadOrder(int id);
  Future<ApiResult<WorkflowInfo>> loadWorkflow(int id);
  Future<ApiResult<ProductionWorkflowOrder>> createOrder(
    ProductionCreateDraft draft,
  );
  Future<ApiResult<List<ProductionLookup>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
  });
  Future<ApiResult<PaginatedPage<EligibleMaterialSource>>> loadEligibleSources(
    int orderId,
    int requirementId, {
    int page = 1,
  });
  Future<ApiResult<bool>> reserve(
    int orderId,
    List<MaterialReservationDraft> items,
  );
  Future<ApiResult<bool>> deliver(int orderId, MaterialDeliveryDraft draft);
  Future<ApiResult<bool>> consume(int orderId, MaterialConsumptionDraft draft);
  Future<ApiResult<bool>> reverseConsumption(
    int orderId,
    int consumptionId, {
    required String quantity,
    required String unit,
    required String reason,
  });
  Future<ApiResult<bool>> executeAction(
    int orderId,
    String action, {
    Map<String, dynamic>? data,
  });
}

class LoadProductionWorkflowUseCase {
  final ProductionWorkflowRepository _repository;
  const LoadProductionWorkflowUseCase(this._repository);
  Future<ApiResult<(ProductionWorkflowOrder, WorkflowInfo)>> call(
    int id,
  ) async {
    final order = await _repository.loadOrder(id);
    if (order case ApiFailure(:final failure)) return ApiFailure(failure);
    final workflow = await _repository.loadWorkflow(id);
    if (workflow case ApiFailure(:final failure)) return ApiFailure(failure);
    return ApiSuccess((
      (order as ApiSuccess).data,
      (workflow as ApiSuccess).data,
    ));
  }
}
