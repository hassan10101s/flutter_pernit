import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_analysis_parameter_lookup.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_lab_result.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_lab_sample.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_order_lookup.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_quality_batch.dart';
import 'package:flutter_pernit/features/quality/domain/entities/production_quality_check.dart';
import 'package:flutter_pernit/features/quality/domain/repos/production_quality_repository.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/create_production_lab_result_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/create_production_lab_sample_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/complete_production_lab_sample_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_analysis_parameters_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_pending_production_batches_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_lab_results_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_lab_samples_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_order_by_id_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_orders_use_case.dart';
import 'package:flutter_pernit/features/quality/domain/usecases/load_production_quality_checks_use_case.dart';
import 'package:flutter_pernit/features/quality/presentation/bloc/production_quality_cubit.dart';
import 'package:flutter_pernit/features/quality/presentation/screens/production_quality_screen.dart';

void main() {
  final sample = ProductionLabSample(
    id: 1,
    productionOrderId: 10,
    productionOrderCode: 'PO-001',
    status: 'pending',
    createdAt: DateTime(2026, 7, 1),
  );

  setUp(() {
    sl.allowReassignment = true;
    if (sl.isRegistered<ProductionQualityCubit>()) {
      sl.unregister<ProductionQualityCubit>();
    }
    sl.registerFactory<ProductionQualityCubit>(
      () => ProductionQualityCubit(
        _FakeLoadSamples(sample),
        _FakeCreateSample(),
        _FakeCompleteSample(),
        _FakeLoadResults(),
        _FakeCreateResult(),
        _FakeLoadChecks(),
        _FakeLoadOrders(),
        _FakeLoadOrderById(),
        _FakeLoadAnalysisParams(),
        loadBatches: _FakeLoadBatches(),
      ),
    );
  });

  tearDown(() async {
    if (sl.isRegistered<ProductionQualityCubit>()) {
      await sl.unregister<ProductionQualityCubit>();
    }
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(800, 600),
        builder: (_, _) => const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: Scaffold(body: ProductionQualityScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('both batches remain visible after an order-level sample', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.text('BATCH-20'), findsOneWidget);
    expect(find.text('BATCH-500'), findsOneWidget);
  });

  testWidgets('create-result sheet opens without ProviderNotFound', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Results'));
    await tester.pumpAndSettle();
    expect(find.text('Create result'), findsOneWidget);

    await tester.tap(find.text('Create result'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(CreateResultSheet), findsOneWidget);
    expect(find.text('Select sample'), findsOneWidget);
  });

  testWidgets('create-sample sheet opens without ProviderNotFound', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Sampled'));
    await tester.pumpAndSettle();

    final createButton = find.text('Create sample').first;
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(CreateSampleSheet), findsOneWidget);
    expect(find.text('Production order'), findsOneWidget);
  });
}

const _failure = Failure(
  code: FailureCode.unknown,
  messageKey: 'failureUnknown',
);

class _FakeRepo implements ProductionQualityRepository {
  @override
  Future<ApiResult<ProductionLabSamplePage>> loadSamples({
    required int page,
  }) async => ApiFailure(_failure);
  @override
  Future<ApiResult<ProductionLabSample>> createSample(
    int id, {
    int? finishedGoodsBatchId,
  }) async => ApiFailure(_failure);
  @override
  Future<ApiResult<ProductionLabSample>> completeSample(int id) async =>
      ApiFailure(_failure);
  @override
  Future<ApiResult<ProductionLabResultPage>> loadResults({
    required int page,
  }) async => ApiFailure(_failure);
  @override
  Future<ApiResult<ProductionLabResult>> createResult({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  }) async => ApiFailure(_failure);
  @override
  Future<ApiResult<ProductionQualityCheckPage>> loadChecks({
    required int page,
  }) async => ApiFailure(_failure);
  @override
  Future<ApiResult<List<ProductionOrderLookup>>> loadProductionOrders({
    String? search,
  }) async => ApiSuccess([]);
  @override
  Future<ApiResult<ProductionOrderLookup>> loadProductionOrderById(
    int id,
  ) async => ApiFailure(_failure);
  @override
  Future<ApiResult<List<ProductionAnalysisParameterLookup>>>
  loadAnalysisParameters() async => ApiSuccess([]);
  @override
  Future<ApiResult<List<ProductionQualityBatch>>> loadPendingBatches() async =>
      ApiSuccess([]);
}

class _FakeLoadSamples extends LoadProductionLabSamplesUseCase {
  _FakeLoadSamples(this._sample) : super(_FakeRepo());
  final ProductionLabSample _sample;
  @override
  Future<ApiResult<ProductionLabSamplePage>> call({required int page}) async =>
      ApiSuccess(
        ProductionLabSamplePage(
          items: [_sample],
          totalCount: 1,
          page: 1,
          hasMore: false,
        ),
      );
}

class _FakeCreateSample extends CreateProductionLabSampleUseCase {
  _FakeCreateSample() : super(_FakeRepo());
  @override
  Future<ApiResult<ProductionLabSample>> call(
    int productionOrderId, {
    int? finishedGoodsBatchId,
  }) async => ApiFailure(_failure);
}

class _FakeCompleteSample extends CompleteProductionLabSampleUseCase {
  _FakeCompleteSample() : super(_FakeRepo());
  @override
  Future<ApiResult<ProductionLabSample>> call(int sampleId) async =>
      ApiFailure(_failure);
}

class _FakeLoadResults extends LoadProductionLabResultsUseCase {
  _FakeLoadResults() : super(_FakeRepo());
  @override
  Future<ApiResult<ProductionLabResultPage>> call({required int page}) async =>
      ApiSuccess(
        const ProductionLabResultPage(
          items: [],
          totalCount: 0,
          page: 1,
          hasMore: false,
        ),
      );
}

class _FakeCreateResult extends CreateProductionLabResultUseCase {
  _FakeCreateResult() : super(_FakeRepo());
  @override
  Future<ApiResult<ProductionLabResult>> call({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  }) async => ApiFailure(_failure);
}

class _FakeLoadChecks extends LoadProductionQualityChecksUseCase {
  _FakeLoadChecks() : super(_FakeRepo());
  @override
  Future<ApiResult<ProductionQualityCheckPage>> call({
    required int page,
  }) async => ApiSuccess(
    const ProductionQualityCheckPage(
      items: [],
      totalCount: 0,
      page: 1,
      hasMore: false,
    ),
  );
}

class _FakeLoadOrders extends LoadProductionOrdersUseCase {
  _FakeLoadOrders() : super(_FakeRepo());
  @override
  Future<ApiResult<List<ProductionOrderLookup>>> call({String? search}) async =>
      ApiSuccess([]);
}

class _FakeLoadOrderById extends LoadProductionOrderByIdUseCase {
  _FakeLoadOrderById() : super(_FakeRepo());
  @override
  Future<ApiResult<ProductionOrderLookup>> call(int id) async =>
      ApiFailure(_failure);
}

class _FakeLoadAnalysisParams extends LoadAnalysisParametersUseCase {
  _FakeLoadAnalysisParams() : super(_FakeRepo());
  @override
  Future<ApiResult<List<ProductionAnalysisParameterLookup>>> call() async =>
      ApiSuccess([]);
}

class _FakeLoadBatches extends LoadPendingProductionBatchesUseCase {
  _FakeLoadBatches() : super(_FakeRepo());
  @override
  Future<ApiResult<List<ProductionQualityBatch>>> call() async =>
      const ApiSuccess([
        ProductionQualityBatch(
          id: 2,
          batchCode: 'BATCH-20',
          productionOrderId: 10,
          totalBags: 20,
          qcStatus: 'pending',
        ),
        ProductionQualityBatch(
          id: 3,
          batchCode: 'BATCH-500',
          productionOrderId: 10,
          totalBags: 500,
          qcStatus: 'pending',
        ),
      ]);
}
