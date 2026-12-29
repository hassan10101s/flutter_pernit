import 'package:flutter_pernit/features/production/domain/entities/material_stock_origin.dart';
import 'package:flutter_pernit/features/production/domain/entities/packing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/domain/entities/workflow_info.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/core/pagination/paginated_page.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_lookup.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_silo.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_workflow_lookup_type.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_workflow_order.dart';
import 'package:flutter_pernit/features/production/domain/entities/eligible_material_source.dart';
import 'package:flutter_pernit/features/production/domain/entities/material_consumption_draft.dart';
import 'package:flutter_pernit/features/production/domain/entities/material_delivery_draft.dart';
import 'package:flutter_pernit/features/production/domain/entities/material_reservation_draft.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_create_draft.dart';
import 'package:flutter_pernit/features/production/domain/repos/production_workflow_repository.dart';
import 'package:flutter_pernit/features/production/domain/repos/production_silo_repository.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_production_workflow_usecase.dart';
import 'package:flutter_pernit/features/production/presentation/production_workflow_presentation.dart';

void main() {
  group('ProductionWorkflowCubit searchSilos', () {
    test('returns mapped lookup items from silo repository', () async {
      final siloRepo = _FakeProductionSiloRepository(
        fetchSilosResult: const ApiSuccess(
          PaginatedPage(
            items: [
              ProductionSilo(
                id: 1,
                code: 'S-001',
                name: 'Silo One',
                productionLineName: 'North',
                productionLine: 1,
                productionWipWarehouse: 1,
              ),
              ProductionSilo(
                id: 2,
                code: 'S-002',
                name: 'Silo Two',
                productionLine: 1,
                productionWipWarehouse: 1,
              ),
            ],
            page: 1,
            totalCount: 2,
            hasMore: false,
          ),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        siloRepo,
      );
      await cubit.close();

      final result = await cubit.searchSilos('test');

      expect(result, hasLength(2));
      expect(result[0].id, 1);
      expect(result[0].label, 'North • S-001 — Silo One');
      expect(result[1].id, 2);
      expect(result[1].label, '1 • S-002 — Silo Two');
    });

    test('returns empty list on repository failure', () async {
      final siloRepo = _FakeProductionSiloRepository(
        fetchSilosResult: const ApiFailure(
          Failure(code: FailureCode.server, messageKey: 'failureServer'),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        siloRepo,
      );
      await cubit.close();

      final result = await cubit.searchSilos('fail');

      expect(result, isEmpty);
    });
  });

  group('ProductionWorkflowCubit load', () {
    test('initial state is ProductionWorkflowReady with no order', () async {
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        _FakeProductionSiloRepository(),
      );

      expect(cubit.state, isA<ProductionWorkflowReady>());
      expect(cubit.state.order, isNull);
      expect(cubit.state.loading, isFalse);

      await cubit.close();
    });

    test('transitions through loading to ready on success', () async {
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        _FakeProductionSiloRepository(),
      );
      final states = <ProductionWorkflowState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load(1);
      await Future<void>.delayed(Duration.zero);

      expect(states.length, greaterThanOrEqualTo(2));
      expect(states[0], isA<ProductionWorkflowLoading>());
      expect(states.last, isA<ProductionWorkflowReady>());
      expect(states.last.order, isNotNull);
      expect(states.last.order!.orderNo, 'PO-001');

      await sub.cancel();
      await cubit.close();
    });

    test('transitions through loading to failure on API error', () async {
      final loadUseCase = _FakeLoadProductionWorkflowUseCase(
        result: const ApiFailure(
          Failure(code: FailureCode.server, messageKey: 'failureServer'),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        loadUseCase,
        _FakeProductionSiloRepository(),
      );
      final states = <ProductionWorkflowState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load(1);
      await Future<void>.delayed(Duration.zero);

      expect(states.any((s) => s is ProductionWorkflowLoading), isTrue);
      expect(states.last, isA<ProductionWorkflowFailure>());
      expect(
        (states.last as ProductionWorkflowFailure).failure!.messageKey,
        'failureServer',
      );

      await sub.cancel();
      await cubit.close();
    });
  });

  group('ProductionWorkflowCubit loadSources', () {
    test('returns eligible sources on success', () async {
      final repo = _FakeProductionWorkflowRepository(
        eligibleSourcesResult: const ApiSuccess(
          PaginatedPage(
            items: [
              EligibleMaterialSource(
                id: 1,
                sourceType: 'bulk_warehouse',
                label: 'Corn',
                rawMaterialName: 'Corn',
                receiptBatchCode: '',
                supplierLotNo: '',
                availableQuantityKg: '5000',
                handlingMode: 'bulk',
              ),
            ],
            page: 1,
            totalCount: 1,
            hasMore: false,
          ),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        repo,
        _FakeLoadProductionWorkflowUseCase(),
        _FakeProductionSiloRepository(),
      );

      final sources = await cubit.loadSources(1, 91);

      expect(sources, hasLength(1));
      expect(sources.first.id, 1);
      expect(sources.first.sourceType, 'bulk_warehouse');

      await cubit.close();
    });

    test('emits failure and returns empty on API error', () async {
      final repo = _FakeProductionWorkflowRepository(
        eligibleSourcesResult: const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        repo,
        _FakeLoadProductionWorkflowUseCase(),
        _FakeProductionSiloRepository(),
      );
      final states = <ProductionWorkflowState>[];
      final sub = cubit.stream.listen(states.add);

      final sources = await cubit.loadSources(1, 91);
      await Future<void>.delayed(Duration.zero);

      expect(sources, isEmpty);
      expect(states.any((s) => s.failure != null), isTrue);

      await sub.cancel();
      await cubit.close();
    });
  });

  group('ProductionWorkflowCubit write actions', () {
    test('action returns true and reloads order on success', () async {
      final repo = _FakeProductionWorkflowRepository(
        actionResult: const ApiSuccess(true),
      );
      final loadUseCase = _FakeLoadProductionWorkflowUseCase();
      final cubit = ProductionWorkflowCubit(
        repo,
        loadUseCase,
        _FakeProductionSiloRepository(),
      );

      await cubit.load(1);
      final ok = await cubit.action('start-production');

      expect(ok, isTrue);

      await cubit.close();
    });

    test('action returns false and emits failure on API error', () async {
      final repo = _FakeProductionWorkflowRepository(
        actionResult: const ApiFailure(
          Failure(code: FailureCode.conflict, messageKey: 'failureConflict'),
        ),
      );
      final loadUseCase = _FakeLoadProductionWorkflowUseCase();
      final cubit = ProductionWorkflowCubit(
        repo,
        loadUseCase,
        _FakeProductionSiloRepository(),
      );
      final states = <ProductionWorkflowState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load(1);
      final ok = await cubit.action('complete');
      await Future<void>.delayed(Duration.zero);

      expect(ok, isFalse);
      expect(states.any((s) => s is ProductionWorkflowFailure), isTrue);

      await sub.cancel();
      await cubit.close();
    });

    test('action returns false when no order loaded', () async {
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        _FakeProductionSiloRepository(),
      );

      final ok = await cubit.action('start');

      expect(ok, isFalse);

      await cubit.close();
    });
  });

  group('ProductionWorkflowCubit transferSilo', () {
    test('returns true on successful transfer', () async {
      final siloRepo = _FakeProductionSiloRepository(
        transferSiloResult: const ApiSuccess(
          ProductionSilo(
            id: 1,
            code: 'S-001',
            name: 'Dest',
            productionLine: 1,
            productionWipWarehouse: 1,
          ),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        siloRepo,
      );
      await cubit.close();

      final ok = await cubit.transferSilo(
        1,
        const SiloTransferDraft(
          destinationSilo: 2,
          quantity: 500,
          unit: MassUnit.kg,
          reason: 'Test transfer',
        ),
      );

      expect(ok, isTrue);
    });

    test('returns false and emits failure on API error', () async {
      final siloRepo = _FakeProductionSiloRepository(
        transferSiloResult: const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
      final cubit = ProductionWorkflowCubit(
        _FakeProductionWorkflowRepository(),
        _FakeLoadProductionWorkflowUseCase(),
        siloRepo,
      );
      final states = <ProductionWorkflowState>[];
      final sub = cubit.stream.listen(states.add);

      final ok = await cubit.transferSilo(
        1,
        const SiloTransferDraft(
          destinationSilo: 2,
          quantity: 200,
          unit: MassUnit.kg,
          reason: '',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(ok, isFalse);
      expect(states.any((s) => s.failure != null), isTrue);
      expect(
        states.whereType<ProductionWorkflowFailure>().first.failure!.messageKey,
        'failureValidation',
      );

      await sub.cancel();
      await cubit.close();
    });
  });
}

class _FakeProductionWorkflowRepository
    implements ProductionWorkflowRepository {
  @override
  Future<ApiResult<List<MaterialStockOrigin>>> loadOrigins({
    required bool returned,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<PackingBoard>> packingBoard() async =>
      (const ApiSuccess<PackingBoard>((
        silos: [],
        orders: [],
        specs: [],
        warehouses: [],
        fill: false,
        draw: false,
        create: false,
      )));
  @override
  Future<ApiResult<List<PackingEvent>>> packingHistory(int id) async =>
      const ApiSuccess([]);
  @override
  Future<ApiResult<bool>> packingWrite(
    int? id,
    String action,
    Map<String, dynamic> data,
    String key,
  ) async => const ApiSuccess(true);

  final ApiResult<PaginatedPage<EligibleMaterialSource>>? eligibleSourcesResult;
  final ApiResult<bool>? actionResult;

  _FakeProductionWorkflowRepository({
    this.eligibleSourcesResult,
    this.actionResult,
  });

  @override
  Future<ApiResult<ProductionWorkflowOrder>> loadOrder(int id) =>
      Future.value(const ApiSuccess(_sampleOrder));

  @override
  Future<ApiResult<WorkflowInfo>> loadWorkflow(int id) =>
      Future.value(const ApiSuccess(_sampleWorkflow));

  @override
  Future<ApiResult<ProductionWorkflowOrder>> createOrder(
    ProductionCreateDraft draft,
  ) => Future.value(const ApiSuccess(_sampleOrder));

  @override
  Future<ApiResult<List<ProductionLookup>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
    String? warehouseType,
  }) => Future.value(const ApiSuccess([]));

  @override
  Future<ApiResult<PaginatedPage<EligibleMaterialSource>>> loadEligibleSources(
    int orderId,
    int requirementId, {
    int page = 1,
  }) => Future.value(
    eligibleSourcesResult ??
        const ApiSuccess(
          PaginatedPage(items: [], page: 0, totalCount: 0, hasMore: false),
        ),
  );

  @override
  Future<ApiResult<bool>> reserve(
    int orderId,
    List<MaterialReservationDraft> items,
  ) => Future.value(actionResult ?? const ApiSuccess(true));

  @override
  Future<ApiResult<bool>> deliver(int orderId, MaterialDeliveryDraft draft) =>
      Future.value(actionResult ?? const ApiSuccess(true));

  @override
  Future<ApiResult<List<EligibleMaterialSource>>> loadStandaloneSources(
    int siloId,
    int materialId,
  ) async => const ApiSuccess([]);

  @override
  Future<ApiResult<bool>> loadSiloMaterial(
    int materialId,
    MaterialDeliveryDraft draft,
    String key,
  ) async => actionResult ?? const ApiSuccess(true);

  @override
  Future<ApiResult<ProductionMaterialAvailability>> checkMaterialAvailability(
    int orderId,
    int requirementId,
  ) async => const ApiSuccess((
    requiredKg: '10',
    warehouseKg: '10',
    lineSiloKg: '0',
    availableKg: '10',
    sufficient: true,
  ));

  @override
  Future<ApiResult<bool>> consume(
    int orderId,
    MaterialConsumptionDraft draft,
  ) => Future.value(actionResult ?? const ApiSuccess(true));

  @override
  Future<ApiResult<bool>> reverseConsumption(
    int orderId,
    int consumptionId, {
    required String quantity,
    required String unit,
    required String reason,
  }) => Future.value(actionResult ?? const ApiSuccess(true));

  @override
  Future<ApiResult<bool>> executeAction(
    int orderId,
    String action, {
    Map<String, dynamic>? data,
  }) => Future.value(actionResult ?? const ApiSuccess(true));

  static const _sampleOrder = ProductionWorkflowOrder(
    id: 1,
    orderNo: 'PO-001',
    productId: 10,
    productName: 'Test Product',
    formulaId: 5,
    formulaName: 'Formula A',
    productionLineId: 3,
    productionLineName: 'Line 1',
    warehouseId: 2,
    warehouseName: 'WH-A',
    plannedQuantityKg: '1000',
    status: 'in_progress',
    runtimeStatus: 'running',
    totalDeliveredKg: '500',
    totalConsumedKg: '300',
    actualRunningSeconds: 7200,
  );

  static const _sampleWorkflow = WorkflowInfo(
    status: 'in_progress',
    progressPercent: '',
    availableActions: [],
    blockers: [],
  );
}

class _FakeLoadProductionWorkflowUseCase extends LoadProductionWorkflowUseCase {
  final ApiResult<(ProductionWorkflowOrder, WorkflowInfo)>? result;

  _FakeLoadProductionWorkflowUseCase({this.result})
    : super(_FakeProductionWorkflowRepository());

  @override
  Future<ApiResult<(ProductionWorkflowOrder, WorkflowInfo)>> call(
    int id,
  ) async {
    return result ??
        const ApiSuccess((
          _FakeProductionWorkflowRepository._sampleOrder,
          _FakeProductionWorkflowRepository._sampleWorkflow,
        ));
  }
}

class _FakeProductionSiloRepository implements ProductionSiloRepository {
  final ApiResult<PaginatedPage<ProductionSilo>> fetchSilosResult;
  final ApiResult<ProductionSilo> transferSiloResult;

  _FakeProductionSiloRepository({
    this.fetchSilosResult = const ApiSuccess(
      PaginatedPage(items: [], page: 1, totalCount: 0, hasMore: false),
    ),
    this.transferSiloResult = const ApiSuccess(
      ProductionSilo(
        id: 0,
        code: '',
        name: '',
        productionLine: 0,
        productionWipWarehouse: 0,
      ),
    ),
  });

  @override
  Future<ApiResult<PaginatedPage<ProductionSilo>>> fetchSilos({
    int page = 1,
    String? search,
    int? productionLine,
  }) => Future.value(fetchSilosResult);

  @override
  Future<ApiResult<ProductionSilo>> transferSilo(
    int id,
    SiloTransferDraft draft,
  ) => Future.value(transferSiloResult);

  @override
  Future<ApiResult<ProductionSilo>> fetchSilo(int id) => Future.value(
    const ApiSuccess(
      ProductionSilo(
        id: 0,
        code: '',
        name: '',
        productionLine: 0,
        productionWipWarehouse: 0,
      ),
    ),
  );

  @override
  Future<ApiResult<ProductionSilo>> createSilo(ProductionSiloDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<ProductionSilo>> updateSilo(
    int id,
    ProductionSiloDraft draft,
  ) => throw UnimplementedError();

  @override
  Future<ApiResult<void>> deleteSilo(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<List<SiloMovement>>> fetchMovements(
    int siloId, {
    int page = 1,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<List<SiloStockLayer>>> fetchStockLayers(
    int siloId, {
    int page = 1,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<SiloMovement>> returnToWarehouse(
    int id,
    SiloWarehouseReturnDraft draft,
  ) => throw UnimplementedError();

  @override
  Future<ApiResult<SiloMovement>> adjustStock(
    int id,
    SiloAdjustmentDraft draft,
  ) => throw UnimplementedError();
}
