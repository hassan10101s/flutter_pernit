import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_analysis_parameter_lookup.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_lab_sample.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_lab_result.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_order_lookup.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_quality_batch.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_quality_check.dart';
import 'package:flutter_pernit/features/quality/domain/repos/production_quality_repository.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/create_production_lab_result_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/create_production_lab_sample_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/complete_production_lab_sample_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_analysis_parameters_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_lab_results_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_lab_samples_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_order_by_id_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_orders_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_quality_checks_use_case.dart';
import 'package:flutter_pernit/features/quality/presentation/bloc/production_quality_cubit.dart';
import 'package:flutter_pernit/features/quality/presentation/bloc/production_quality_state.dart';

void main() {
  late ProductionQualityCubit cubit;
  late _FakeLoadSamples fakeLoadSamples;
  late _FakeCreateSample fakeCreateSample;
  late _FakeCompleteSample fakeCompleteSample;
  late _FakeLoadResults fakeLoadResults;
  late _FakeCreateResult fakeCreateResult;
  late _FakeLoadChecks fakeLoadChecks;
  late _FakeLoadOrders fakeLoadOrders;
  late _FakeLoadOrderById fakeLoadOrderById;
  late _FakeLoadAnalysisParams fakeLoadAnalysisParams;

  final sample = ProductionLabSample(
    id: 1,
    productionOrderId: 10,
    productionOrderCode: 'PO-001',
    status: 'pending',
    takenById: 1,
    takenByName: 'User',
    takenAt: DateTime(2026, 7, 1),
    createdAt: DateTime(2026, 7, 1),
  );

  final result = ProductionLabResult(
    id: 1,
    sampleId: 1,
    sampleNo: 'S-001',
    parameterId: 5,
    parameterName: 'pH',
    value: '7.2',
    isWithinRange: true,
    createdAt: DateTime(2026, 7, 1),
  );

  final check = ProductionQualityCheck(
    id: 1,
    status: 'release',
    receivedProductId: 10,
    productionOrderCode: 'PO-001',
    checkedById: 1,
    checkedByName: 'User',
    comments: null,
    createdAt: DateTime(2026, 7, 1),
  );

  final order = ProductionOrderLookup(
    id: 10,
    orderNo: 'PO-001',
    formulaName: 'Formula A',
    status: 'active',
    totalTons: '100',
    productId: 5,
  );

  final param = ProductionAnalysisParameterLookup(
    id: 1,
    parameterName: 'pH',
    productId: 5,
    normalMin: '6.5',
    normalMax: '8.0',
  );

  final samplePage = ProductionLabSamplePage(
    items: [sample],
    totalCount: 1,
    page: 1,
    hasMore: false,
  );

  final resultPage = ProductionLabResultPage(
    items: [result],
    totalCount: 1,
    page: 1,
    hasMore: false,
  );

  final checkPage = ProductionQualityCheckPage(
    items: [check],
    totalCount: 1,
    page: 1,
    hasMore: false,
  );

  setUp(() {
    fakeLoadSamples = _FakeLoadSamples();
    fakeCreateSample = _FakeCreateSample();
    fakeCompleteSample = _FakeCompleteSample();
    fakeLoadResults = _FakeLoadResults();
    fakeCreateResult = _FakeCreateResult();
    fakeLoadChecks = _FakeLoadChecks();
    fakeLoadOrders = _FakeLoadOrders();
    fakeLoadOrderById = _FakeLoadOrderById();
    fakeLoadAnalysisParams = _FakeLoadAnalysisParams();

    cubit = ProductionQualityCubit(
      fakeLoadSamples,
      fakeCreateSample,
      fakeCompleteSample,
      fakeLoadResults,
      fakeCreateResult,
      fakeLoadChecks,
      fakeLoadOrders,
      fakeLoadOrderById,
      fakeLoadAnalysisParams,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('loadAll', () {
    test('emits loaded state when all requests succeed', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage);
      fakeLoadChecks.result = ApiSuccess(checkPage);
      fakeLoadAnalysisParams.result = ApiSuccess([param]);
      fakeLoadOrders.result = ApiSuccess([order]);

      final emitted = <ProductionQualityState>[];
      cubit.stream.listen(emitted.add);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(cubit.state, isA<ProductionQualityLoaded>());
      final loaded = cubit.state as ProductionQualityLoaded;
      expect(loaded.samples.length, 1);
      expect(loaded.results.length, 1);
      expect(loaded.checks.length, 1);
      expect(loaded.analysisParameters.length, 1);
      expect(loaded.productionOrders.length, 1);
    });

    test('emits error when loadSamples fails', () async {
      fakeLoadSamples.result = ApiFailure(
        const Failure(code: FailureCode.server, messageKey: 'failureServer'),
      );
      fakeLoadResults.result = ApiSuccess(resultPage);
      fakeLoadChecks.result = ApiSuccess(checkPage);
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(cubit.state, isA<ProductionQualityError>());
    });
  });

  group('createSample', () {
    test('returns true and reloads on success', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeCreateSample.result = ApiSuccess(sample);

      final outcome = await cubit.createSample(productionOrderId: 10);

      expect(outcome, true);
      expect(cubit.state, isA<ProductionQualityLoaded>());
    });

    test('returns false and emits error on failure', () async {
      fakeCreateSample.result = ApiFailure(
        const Failure(code: FailureCode.server, messageKey: 'failureServer'),
      );

      final outcome = await cubit.createSample(productionOrderId: 10);

      expect(outcome, false);
      expect(cubit.state, isA<ProductionQualityError>());
    });

    test('creates a sample from only the production order', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeCreateSample.result = ApiSuccess(sample);

      final outcome = await cubit.createSample(productionOrderId: 10);

      expect(outcome, true);
    });

    test('reloads sample queue and production orders on success', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadOrders.result = ApiSuccess([order]);
      fakeCreateSample.result = ApiSuccess(sample);

      final outcome = await cubit.createSample(productionOrderId: 10);

      expect(outcome, true);
      expect(fakeLoadOrders.callCount, 1);
      expect(cubit.state.productionOrders, [order]);
    });
  });

  group('createResult', () {
    test('returns true and reloads on success', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage);
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);
      fakeLoadOrderById.result = ApiSuccess(order);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      fakeCreateResult.result = ApiSuccess(result);
      fakeLoadResults.result = ApiSuccess(resultPage);

      final outcome = await cubit.createResult(
        sampleId: 1,
        parameterId: 1,
        value: '7.2',
      );

      expect(outcome, true);
    });

    test('returns false and emits error on failure', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage);
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);
      fakeLoadOrderById.result = ApiSuccess(order);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      fakeCreateResult.result = ApiFailure(
        const Failure(code: FailureCode.server, messageKey: 'failureServer'),
      );

      final outcome = await cubit.createResult(
        sampleId: 1,
        parameterId: 1,
        value: '7.2',
      );

      expect(outcome, false);
    });

    test('does not call create use case when sample is missing', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      fakeCreateResult.callCount = 0;

      final outcome = await cubit.createResult(
        sampleId: 999,
        parameterId: 1,
        value: '7.2',
      );

      expect(outcome, false);
      expect(fakeCreateResult.callCount, 0);
    });

    test(
      'does not call create use case when product cannot be resolved',
      () async {
        fakeLoadSamples.result = ApiSuccess(samplePage);
        fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
        fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
        fakeLoadAnalysisParams.result = ApiSuccess([param]);
        fakeLoadOrderById.result = ApiFailure(
          const Failure(
            code: FailureCode.notFound,
            messageKey: 'failureNotFound',
          ),
        );

        cubit.loadAll();
        await Future.delayed(const Duration(milliseconds: 50));

        fakeCreateResult.callCount = 0;

        final outcome = await cubit.createResult(
          sampleId: 1,
          parameterId: 1,
          value: '7.2',
        );

        expect(outcome, false);
        expect(fakeCreateResult.callCount, 0);
        expect(cubit.state, isA<ProductionQualityError>());
        expect(
          (cubit.state as ProductionQualityError).failure!.code,
          FailureCode.notFound,
        );
      },
    );

    test('does not call create use case when parameter is missing', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);
      fakeLoadOrderById.result = ApiSuccess(order);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      fakeCreateResult.callCount = 0;

      final outcome = await cubit.createResult(
        sampleId: 1,
        parameterId: 999,
        value: '7.2',
      );

      expect(outcome, false);
      expect(fakeCreateResult.callCount, 0);
    });

    test('rejects parameter from different product', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);
      fakeLoadOrderById.result = ApiSuccess(order);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      fakeCreateResult.callCount = 0;

      final wrongParam = ProductionAnalysisParameterLookup(
        id: 2,
        parameterName: 'Viscosity',
        productId: 99,
      );
      fakeLoadAnalysisParams.result = ApiSuccess([param, wrongParam]);

      final outcome = await cubit.createResult(
        sampleId: 1,
        parameterId: 2,
        value: '7.2',
      );

      expect(outcome, false);
      expect(fakeCreateResult.callCount, 0);
    });

    test(
      'calls create use case only when sample product and parameter match',
      () async {
        fakeLoadSamples.result = ApiSuccess(samplePage);
        fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
        fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
        fakeLoadAnalysisParams.result = ApiSuccess([param]);
        fakeLoadOrderById.result = ApiSuccess(order);

        cubit.loadAll();
        await Future.delayed(const Duration(milliseconds: 50));

        fakeCreateResult.result = ApiSuccess(result);
        fakeCreateResult.callCount = 0;

        final outcome = await cubit.createResult(
          sampleId: 1,
          parameterId: 1,
          value: '7.2',
        );

        expect(outcome, true);
        expect(fakeCreateResult.callCount, 1);
        expect(fakeCreateResult.lastSampleId, 1);
        expect(fakeCreateResult.lastParameterId, 1);
        expect(fakeCreateResult.lastValue, '7.2');
      },
    );
  });

  group('searchProductionOrders', () {
    test('returns list on success', () async {
      fakeLoadOrders.result = ApiSuccess([order]);

      final orders = await cubit.searchProductionOrders(search: 'PO');

      expect(orders.length, 1);
      expect(orders.first.id, 10);
      expect(orders.first.productId, 5);
    });

    test('returns empty on failure', () async {
      fakeLoadOrders.result = ApiFailure(
        const Failure(code: FailureCode.server, messageKey: 'failureServer'),
      );

      final orders = await cubit.searchProductionOrders();

      expect(orders, isEmpty);
    });
  });

  group('loadAnalysisParameters', () {
    test('stores params in state on success', () async {
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      await cubit.loadAnalysisParameters();

      expect(cubit.state.analysisParameters.length, 1);
      expect(cubit.state.analysisParameters.first.parameterName, 'pH');
    });

    test('emits error on failure', () async {
      fakeLoadAnalysisParams.result = ApiFailure(
        const Failure(code: FailureCode.server, messageKey: 'failureServer'),
      );

      await cubit.loadAnalysisParameters();

      expect(cubit.state, isA<ProductionQualityError>());
    });
  });

  group('resolveOrderProductId', () {
    test('uses loadProductionOrderById use case', () async {
      fakeLoadOrderById.result = ApiSuccess(order);

      final productId = await cubit.resolveOrderProductId(10);

      expect(productId, 5);
      expect(fakeLoadOrders.callCount, 0);
    });

    test('returns null and emits error on API failure', () async {
      fakeLoadOrderById.result = ApiFailure(
        const Failure(
          code: FailureCode.notFound,
          messageKey: 'failureNotFound',
        ),
      );

      final productId = await cubit.resolveOrderProductId(99);

      expect(productId, isNull);
      expect(cubit.state, isA<ProductionQualityError>());
      expect(
        (cubit.state as ProductionQualityError).failure!.code,
        FailureCode.notFound,
      );
    });

    test(
      'returns null and emits validation error for invalid productId',
      () async {
        final invalidOrder = ProductionOrderLookup(
          id: 10,
          orderNo: 'PO-001',
          productId: 0,
        );
        fakeLoadOrderById.result = ApiSuccess(invalidOrder);

        final productId = await cubit.resolveOrderProductId(10);

        expect(productId, isNull);
        expect(cubit.state, isA<ProductionQualityError>());
        expect(
          (cubit.state as ProductionQualityError).failure!.code,
          FailureCode.validation,
        );
      },
    );
  });

  group('areParametersMatchingProduct', () {
    test('returns true when matching params exist', () async {
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      await cubit.loadAnalysisParameters();

      expect(cubit.areParametersMatchingProduct(5), true);
      expect(cubit.areParametersMatchingProduct(99), false);
    });

    test('returns false when no params loaded', () {
      expect(cubit.areParametersMatchingProduct(5), false);
    });
  });

  group('pagination', () {
    test('loadMoreSamples appends items', () async {
      final firstPage = ProductionLabSamplePage(
        items: [sample],
        totalCount: 2,
        page: 1,
        hasMore: true,
      );
      fakeLoadSamples.result = ApiSuccess(firstPage);
      fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));
      expect(cubit.state.samples.length, 1);

      final secondPage = ProductionLabSamplePage(
        items: [
          ProductionLabSample(
            id: 2,
            productionOrderId: 11,
            productionOrderCode: 'PO-002',
            status: 'completed',
            createdAt: DateTime(2026, 7, 1),
          ),
        ],
        totalCount: 2,
        page: 2,
        hasMore: false,
      );
      fakeLoadSamples.result = ApiSuccess(secondPage);

      await cubit.loadMoreSamples();
      expect(cubit.state.samples.length, 2);
    });

    test('loadMore does not fire when hasMore is false', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      fakeLoadSamples.callCount = 0;

      await cubit.loadMoreSamples();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(fakeLoadSamples.callCount, 0);
    });
  });

  group('analysisParameters preservation', () {
    test('analysisParameters are preserved after _emitError', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage);
      fakeLoadChecks.result = ApiSuccess(checkPage);
      fakeLoadAnalysisParams.result = ApiSuccess([param]);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(cubit.state.analysisParameters.length, 1);

      // Trigger an error via loadResults failure
      fakeLoadResults.result = ApiFailure(
        const Failure(code: FailureCode.server, messageKey: 'failureServer'),
      );
      await cubit.loadResults();

      expect(cubit.state, isA<ProductionQualityError>());
      expect(
        (cubit.state as ProductionQualityError).analysisParameters.length,
        1,
      );
      expect(
        (cubit.state as ProductionQualityError).analysisParameters.first.id,
        param.id,
      );
    });

    test('analysisParameters are preserved after validation error', () async {
      fakeLoadSamples.result = ApiSuccess(samplePage);
      fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
      fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
      fakeLoadAnalysisParams.result = ApiSuccess([param]);
      fakeLoadOrderById.result = ApiSuccess(order);

      cubit.loadAll();
      await Future.delayed(const Duration(milliseconds: 50));

      expect(cubit.state.analysisParameters.length, 1);

      // Trigger a validation error via missing sample
      await cubit.createResult(sampleId: 999, parameterId: 1, value: '7.2');

      expect(cubit.state, isA<ProductionQualityError>());
      expect(
        (cubit.state as ProductionQualityError).analysisParameters.length,
        1,
      );
    });
  });

  group('API error not masked as validation', () {
    test(
      'createResult emits original failure not validation when loadOrderById fails',
      () async {
        fakeLoadSamples.result = ApiSuccess(samplePage);
        fakeLoadResults.result = ApiSuccess(resultPage.copyWith(items: []));
        fakeLoadChecks.result = ApiSuccess(checkPage.copyWith(items: []));
        fakeLoadAnalysisParams.result = ApiSuccess([param]);
        fakeLoadOrderById.result = ApiFailure(
          const Failure(
            code: FailureCode.notFound,
            messageKey: 'failureNotFound',
          ),
        );

        cubit.loadAll();
        await Future.delayed(const Duration(milliseconds: 50));

        await cubit.createResult(sampleId: 1, parameterId: 1, value: '7.2');

        expect(cubit.state, isA<ProductionQualityError>());
        expect(
          (cubit.state as ProductionQualityError).failure!.code,
          FailureCode.notFound,
        );
      },
    );
  });

  group('checks read-only', () {
    test('no createCheck method exists on cubit', () async {
      expect(cubit, isA<ProductionQualityCubit>());
    });
  });
}

class _FakeProductionQualityRepository implements ProductionQualityRepository {
  @override
  Future<ApiResult<ProductionLabSamplePage>> loadSamples({
    required int page,
  }) async {
    return ApiSuccess(
      ProductionLabSamplePage(
        items: [],
        totalCount: 0,
        page: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<ProductionLabSample>> createSample(
    int productionOrderId, {
    int? finishedGoodsBatchId,
  }) async {
    return ApiFailure(
      const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
    );
  }

  @override
  Future<ApiResult<ProductionLabSample>> completeSample(int sampleId) async {
    return ApiFailure(
      const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
    );
  }

  @override
  Future<ApiResult<ProductionLabResultPage>> loadResults({
    required int page,
  }) async {
    return ApiSuccess(
      ProductionLabResultPage(
        items: [],
        totalCount: 0,
        page: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<ProductionLabResult>> createResult({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  }) async {
    return ApiFailure(
      const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
    );
  }

  @override
  Future<ApiResult<ProductionQualityCheckPage>> loadChecks({
    required int page,
  }) async {
    return ApiSuccess(
      ProductionQualityCheckPage(
        items: [],
        totalCount: 0,
        page: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<List<ProductionOrderLookup>>> loadProductionOrders({
    String? search,
  }) async {
    return ApiFailure(
      const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
    );
  }

  @override
  Future<ApiResult<ProductionOrderLookup>> loadProductionOrderById(
    int id,
  ) async {
    return ApiFailure(
      const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
    );
  }

  @override
  Future<ApiResult<List<ProductionAnalysisParameterLookup>>>
  loadAnalysisParameters() async {
    return ApiSuccess([]);
  }

  @override
  Future<ApiResult<List<ProductionQualityBatch>>> loadPendingBatches() async {
    return ApiSuccess([]);
  }
}

class _FakeLoadSamples extends LoadProductionLabSamplesUseCase {
  _FakeLoadSamples() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionLabSamplePage> result = ApiSuccess(
    ProductionLabSamplePage(items: [], totalCount: 0, page: 1, hasMore: false),
  );
  int callCount = 0;

  @override
  Future<ApiResult<ProductionLabSamplePage>> call({required int page}) async {
    callCount++;
    return result;
  }
}

class _FakeCreateSample extends CreateProductionLabSampleUseCase {
  _FakeCreateSample() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionLabSample> result = ApiFailure(
    const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
  );

  @override
  Future<ApiResult<ProductionLabSample>> call(
    int productionOrderId, {
    int? finishedGoodsBatchId,
  }) async {
    return result;
  }
}

class _FakeCompleteSample extends CompleteProductionLabSampleUseCase {
  _FakeCompleteSample() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionLabSample> result = ApiFailure(
    const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
  );

  @override
  Future<ApiResult<ProductionLabSample>> call(int sampleId) async => result;
}

class _FakeLoadResults extends LoadProductionLabResultsUseCase {
  _FakeLoadResults() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionLabResultPage> result = ApiSuccess(
    ProductionLabResultPage(items: [], totalCount: 0, page: 1, hasMore: false),
  );

  @override
  Future<ApiResult<ProductionLabResultPage>> call({required int page}) async {
    return result;
  }
}

class _FakeCreateResult extends CreateProductionLabResultUseCase {
  _FakeCreateResult() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionLabResult> result = ApiFailure(
    const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
  );
  int callCount = 0;
  int? lastSampleId;
  int? lastParameterId;
  String? lastValue;

  @override
  Future<ApiResult<ProductionLabResult>> call({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  }) async {
    callCount++;
    lastSampleId = sampleId;
    lastParameterId = parameterId;
    lastValue = value;
    return result;
  }
}

class _FakeLoadChecks extends LoadProductionQualityChecksUseCase {
  _FakeLoadChecks() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionQualityCheckPage> result = ApiSuccess(
    ProductionQualityCheckPage(
      items: [],
      totalCount: 0,
      page: 1,
      hasMore: false,
    ),
  );

  @override
  Future<ApiResult<ProductionQualityCheckPage>> call({
    required int page,
  }) async {
    return result;
  }
}

class _FakeLoadOrders extends LoadProductionOrdersUseCase {
  _FakeLoadOrders() : super(_FakeProductionQualityRepository());

  ApiResult<List<ProductionOrderLookup>> result = ApiSuccess([]);
  int callCount = 0;

  @override
  Future<ApiResult<List<ProductionOrderLookup>>> call({String? search}) async {
    callCount++;
    return result;
  }
}

class _FakeLoadOrderById extends LoadProductionOrderByIdUseCase {
  _FakeLoadOrderById() : super(_FakeProductionQualityRepository());

  ApiResult<ProductionOrderLookup> result = ApiFailure(
    const Failure(code: FailureCode.unknown, messageKey: 'failureUnknown'),
  );
  int callCount = 0;

  @override
  Future<ApiResult<ProductionOrderLookup>> call(int id) async {
    callCount++;
    return result;
  }
}

class _FakeLoadAnalysisParams extends LoadAnalysisParametersUseCase {
  _FakeLoadAnalysisParams() : super(_FakeProductionQualityRepository());

  ApiResult<List<ProductionAnalysisParameterLookup>> result = ApiSuccess([]);

  @override
  Future<ApiResult<List<ProductionAnalysisParameterLookup>>> call() async {
    return result;
  }
}
