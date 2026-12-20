import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../domain/entities/production_analysis_parameter_lookup.dart';
import '../../domain/entities/production_lab_sample.dart';
import '../../domain/entities/production_lab_result.dart';
import '../../domain/entities/production_order_lookup.dart';
import '../../domain/entities/production_quality_batch.dart';
import '../../domain/entities/production_quality_check.dart';
import '../../domain/usecases/create_production_lab_result_use_case.dart';
import '../../domain/usecases/create_production_lab_sample_use_case.dart';
import '../../domain/usecases/complete_production_lab_sample_use_case.dart';
import '../../domain/usecases/load_analysis_parameters_use_case.dart';
import '../../domain/usecases/load_production_lab_results_use_case.dart';
import '../../domain/usecases/load_production_lab_samples_use_case.dart';
import '../../domain/usecases/load_production_order_by_id_use_case.dart';
import '../../domain/usecases/load_pending_production_batches_use_case.dart';
import '../../domain/usecases/load_production_orders_use_case.dart';
import '../../domain/usecases/load_production_quality_checks_use_case.dart';
import 'production_quality_state.dart';

class ProductionQualityCubit extends SafeCubit<ProductionQualityState> {
  final LoadProductionLabSamplesUseCase _loadSamples;
  final CreateProductionLabSampleUseCase _createSample;
  final CompleteProductionLabSampleUseCase _completeSample;
  final LoadProductionLabResultsUseCase _loadResults;
  final CreateProductionLabResultUseCase _createResult;
  final LoadProductionQualityChecksUseCase _loadChecks;
  final LoadProductionOrdersUseCase _loadOrders;
  final LoadProductionOrderByIdUseCase _loadOrderById;
  final LoadAnalysisParametersUseCase _loadAnalysisParams;
  final LoadPendingProductionBatchesUseCase? _loadBatches;

  ProductionQualityCubit(
    this._loadSamples,
    this._createSample,
    this._completeSample,
    this._loadResults,
    this._createResult,
    this._loadChecks,
    this._loadOrders,
    this._loadOrderById,
    this._loadAnalysisParams, {
    LoadPendingProductionBatchesUseCase? loadBatches,
  }) : _loadBatches = loadBatches,
       super(const ProductionQualityInitial());

  Future<void> loadAll() async {
    safeEmit(const ProductionQualityLoading());

    final results = await Future.wait<ApiResult<dynamic>>([
      _loadSamples(page: 1),
      _loadResults(page: 1),
      _loadChecks(page: 1),
      _loadAnalysisParams(),
      _loadOrders(),
    ]);

    final samplesResult = results[0] as ApiResult<ProductionLabSamplePage>;
    final resultsResult = results[1] as ApiResult<ProductionLabResultPage>;
    final checksResult = results[2] as ApiResult<ProductionQualityCheckPage>;
    final paramsResult =
        results[3] as ApiResult<List<ProductionAnalysisParameterLookup>>;
    final ordersResult = results[4] as ApiResult<List<ProductionOrderLookup>>;

    switch ((
      samplesResult,
      resultsResult,
      checksResult,
      paramsResult,
      ordersResult,
    )) {
      case (
        ApiSuccess<ProductionLabSamplePage>(data: final samplesPage),
        ApiSuccess<ProductionLabResultPage>(data: final resultsPage),
        ApiSuccess<ProductionQualityCheckPage>(data: final checksPage),
        ApiSuccess<List<ProductionAnalysisParameterLookup>>(data: final params),
        ApiSuccess<List<ProductionOrderLookup>>(data: final orders),
      ):
        safeEmit(
          ProductionQualityLoaded(
            samples: samplesPage.items,
            samplesTotalCount: samplesPage.totalCount,
            samplesPage: samplesPage.page,
            samplesHasMore: samplesPage.hasMore,
            results: resultsPage.items,
            resultsTotalCount: resultsPage.totalCount,
            resultsPage: resultsPage.page,
            resultsHasMore: resultsPage.hasMore,
            checks: checksPage.items,
            checksTotalCount: checksPage.totalCount,
            checksPage: checksPage.page,
            checksHasMore: checksPage.hasMore,
            productionOrders: orders,
            analysisParameters: params,
          ),
        );
        await _loadBatchesIntoState();
      case (ApiFailure(:final failure), _, _, _, _):
        _emitError(failure);
      case (_, ApiFailure(:final failure), _, _, _):
        _emitError(failure);
      case (_, _, ApiFailure(:final failure), _, _):
        _emitError(failure);
      case (_, _, _, ApiFailure(:final failure), _):
        _emitError(failure);
      case (_, _, _, _, ApiFailure(:final failure)):
        _emitError(failure);
    }
  }

  Future<void> loadSampleQueue() async {
    safeEmit(_tabLoading(isLoadingSamples: true));

    final results = await Future.wait<ApiResult<dynamic>>([
      _loadSamples(page: 1),
      _loadOrders(),
    ]);
    final samplesResult = results[0] as ApiResult<ProductionLabSamplePage>;
    final ordersResult = results[1] as ApiResult<List<ProductionOrderLookup>>;

    switch ((samplesResult, ordersResult)) {
      case (
        ApiSuccess<ProductionLabSamplePage>(data: final page),
        ApiSuccess<List<ProductionOrderLookup>>(data: final orders),
      ):
        safeEmit(
          _loaded(
            samples: page.items,
            samplesTotalCount: page.totalCount,
            samplesPage: page.page,
            samplesHasMore: page.hasMore,
            productionOrders: orders,
          ),
        );
        await _loadBatchesIntoState();
      case (ApiFailure(:final failure), _):
        _emitError(failure);
      case (_, ApiFailure(:final failure)):
        _emitError(failure);
    }
  }

  /// جلب دفعات الإنتاج المعلّقة للجودة؛ فشلها لا يعطّل بقية الشاشة.
  Future<void> _loadBatchesIntoState() async {
    final loadBatches = _loadBatches;
    if (loadBatches == null || isClosed) return;
    final result = await loadBatches();
    if (isClosed) return;
    switch (result) {
      case ApiSuccess<List<ProductionQualityBatch>>(:final data):
        safeEmit(_loaded(productionBatches: data));
      case ApiFailure<List<ProductionQualityBatch>>(failure: final failure):
        _emitError(failure);
    }
  }

  Future<void> loadSamples() async {
    safeEmit(_tabLoading(isLoadingSamples: true));

    final result = await _loadSamples(page: 1);
    switch (result) {
      case ApiSuccess<ProductionLabSamplePage>(data: final page):
        safeEmit(
          _loaded(
            samples: page.items,
            samplesTotalCount: page.totalCount,
            samplesPage: page.page,
            samplesHasMore: page.hasMore,
          ),
        );
      case ApiFailure<ProductionLabSamplePage>(failure: final failure):
        _emitError(failure);
    }
  }

  Future<void> loadMoreSamples() async {
    if (!state.samplesHasMore || state.isLoadingSamples) return;

    safeEmit(_tabLoading(isLoadingSamples: true));
    final result = await _loadSamples(page: state.samplesPage + 1);
    switch (result) {
      case ApiSuccess<ProductionLabSamplePage>(data: final page):
        safeEmit(
          _loaded(
            samples: [...state.samples, ...page.items],
            samplesTotalCount: page.totalCount,
            samplesPage: page.page,
            samplesHasMore: page.hasMore,
          ),
        );
      case ApiFailure<ProductionLabSamplePage>(failure: final failure):
        _emitError(failure);
    }
  }

  Future<bool> createSample({
    required int productionOrderId,
    int? finishedGoodsBatchId,
  }) async {
    safeEmit(
      ProductionQualityCreating(
        samples: state.samples,
        samplesTotalCount: state.samplesTotalCount,
        samplesPage: state.samplesPage,
        samplesHasMore: state.samplesHasMore,
        results: state.results,
        resultsTotalCount: state.resultsTotalCount,
        resultsPage: state.resultsPage,
        resultsHasMore: state.resultsHasMore,
        checks: state.checks,
        checksTotalCount: state.checksTotalCount,
        checksPage: state.checksPage,
        checksHasMore: state.checksHasMore,
        productionOrders: state.productionOrders,
        productionBatches: state.productionBatches,
        isCreatingSample: true,
        creatingSampleOrderId: productionOrderId,
        analysisParameters: state.analysisParameters,
      ),
    );

    final result = await _createSample(
      productionOrderId,
      finishedGoodsBatchId: finishedGoodsBatchId,
    );
    switch (result) {
      case ApiSuccess<ProductionLabSample>():
        await loadSampleQueue();
        return true;
      case ApiFailure<ProductionLabSample>(failure: final failure):
        _emitError(failure);
        return false;
    }
  }

  Future<bool> completeSample(int sampleId) async {
    safeEmit(
      ProductionQualityCreating(
        samples: state.samples,
        samplesTotalCount: state.samplesTotalCount,
        samplesPage: state.samplesPage,
        samplesHasMore: state.samplesHasMore,
        results: state.results,
        resultsTotalCount: state.resultsTotalCount,
        resultsPage: state.resultsPage,
        resultsHasMore: state.resultsHasMore,
        checks: state.checks,
        checksTotalCount: state.checksTotalCount,
        checksPage: state.checksPage,
        checksHasMore: state.checksHasMore,
        productionOrders: state.productionOrders,
        productionBatches: state.productionBatches,
        isCreatingResult: true,
        analysisParameters: state.analysisParameters,
      ),
    );
    final result = await _completeSample(sampleId);
    switch (result) {
      case ApiSuccess<ProductionLabSample>():
        await loadSamples();
        await _loadBatchesIntoState();
        return true;
      case ApiFailure<ProductionLabSample>(failure: final failure):
        _emitError(failure);
        return false;
    }
  }

  Future<void> loadResults() async {
    safeEmit(_tabLoading(isLoadingResults: true));

    final result = await _loadResults(page: 1);
    switch (result) {
      case ApiSuccess<ProductionLabResultPage>(data: final page):
        safeEmit(
          _loaded(
            results: page.items,
            resultsTotalCount: page.totalCount,
            resultsPage: page.page,
            resultsHasMore: page.hasMore,
          ),
        );
      case ApiFailure<ProductionLabResultPage>(failure: final failure):
        _emitError(failure);
    }
  }

  Future<void> loadMoreResults() async {
    if (!state.resultsHasMore || state.isLoadingResults) return;

    safeEmit(_tabLoading(isLoadingResults: true));
    final result = await _loadResults(page: state.resultsPage + 1);
    switch (result) {
      case ApiSuccess<ProductionLabResultPage>(data: final page):
        safeEmit(
          _loaded(
            results: [...state.results, ...page.items],
            resultsTotalCount: page.totalCount,
            resultsPage: page.page,
            resultsHasMore: page.hasMore,
          ),
        );
      case ApiFailure<ProductionLabResultPage>(failure: final failure):
        _emitError(failure);
    }
  }

  Future<bool> createResult({
    required int sampleId,
    required int parameterId,
    required String value,
    bool isPhysical = false,
  }) async {
    final sample = state.samples.where((s) => s.id == sampleId).firstOrNull;
    if (sample == null) {
      _emitValidationError();
      return false;
    }

    final productId = await resolveOrderProductId(sample.productionOrderId);
    if (productId == null) {
      return false;
    }

    final parameter = state.analysisParameters
        .where((p) => p.id == parameterId && p.isPhysical == isPhysical)
        .firstOrNull;
    if (parameter == null || parameter.productId != productId) {
      _emitValidationError();
      return false;
    }

    safeEmit(
      ProductionQualityCreating(
        samples: state.samples,
        samplesTotalCount: state.samplesTotalCount,
        samplesPage: state.samplesPage,
        samplesHasMore: state.samplesHasMore,
        results: state.results,
        resultsTotalCount: state.resultsTotalCount,
        resultsPage: state.resultsPage,
        resultsHasMore: state.resultsHasMore,
        checks: state.checks,
        checksTotalCount: state.checksTotalCount,
        checksPage: state.checksPage,
        checksHasMore: state.checksHasMore,
        productionOrders: state.productionOrders,
        productionBatches: state.productionBatches,
        isCreatingResult: true,
        analysisParameters: state.analysisParameters,
      ),
    );

    final result = await _createResult(
      sampleId: sampleId,
      parameterId: parameterId,
      value: value,
      isPhysical: isPhysical,
    );
    switch (result) {
      case ApiSuccess<ProductionLabResult>():
        await loadResults();
        return true;
      case ApiFailure<ProductionLabResult>(failure: final failure):
        _emitError(failure);
        return false;
    }
  }

  Future<List<ProductionOrderLookup>> searchProductionOrders({
    String? search,
  }) async {
    final result = await _loadOrders(search: search);
    switch (result) {
      case ApiSuccess<List<ProductionOrderLookup>>(data: final orders):
        return orders;
      case ApiFailure<List<ProductionOrderLookup>>(failure: final failure):
        _emitError(failure);
        return [];
    }
  }

  Future<ProductionOrderLookup?> loadProductionOrderById(int id) async {
    final result = await _loadOrderById(id);
    switch (result) {
      case ApiSuccess<ProductionOrderLookup>(data: final order):
        return order;
      case ApiFailure<ProductionOrderLookup>(failure: final failure):
        _emitError(failure);
        return null;
    }
  }

  Future<int?> resolveOrderProductId(int productionOrderId) async {
    final result = await _loadOrderById(productionOrderId);
    switch (result) {
      case ApiSuccess<ProductionOrderLookup>(data: final order):
        if (order.productId <= 0) {
          _emitValidationError();
          return null;
        }
        return order.productId;
      case ApiFailure<ProductionOrderLookup>(failure: final failure):
        _emitError(failure);
        return null;
    }
  }

  Future<void> loadAnalysisParameters() async {
    final result = await _loadAnalysisParams();
    switch (result) {
      case ApiSuccess<List<ProductionAnalysisParameterLookup>>(
        data: final params,
      ):
        safeEmit(_loaded(analysisParameters: params));
      case ApiFailure<List<ProductionAnalysisParameterLookup>>(
        failure: final failure,
      ):
        _emitError(failure);
    }
  }

  Future<int?> resolveProductIdForSample(int sampleId) async {
    final sample = state.samples.where((s) => s.id == sampleId).firstOrNull;
    if (sample == null) return null;
    final order = await loadProductionOrderById(sample.productionOrderId);
    if (order == null || order.productId <= 0) return null;
    return order.productId;
  }

  bool areParametersMatchingProduct(int productId) {
    return state.analysisParameters.any((p) => p.productId == productId);
  }

  Future<void> loadChecks() async {
    safeEmit(_tabLoading(isLoadingChecks: true));

    final result = await _loadChecks(page: 1);
    switch (result) {
      case ApiSuccess<ProductionQualityCheckPage>(data: final page):
        safeEmit(
          _loaded(
            checks: page.items,
            checksTotalCount: page.totalCount,
            checksPage: page.page,
            checksHasMore: page.hasMore,
          ),
        );
        await _loadBatchesIntoState();
      case ApiFailure<ProductionQualityCheckPage>(failure: final failure):
        _emitError(failure);
    }
  }

  Future<void> loadMoreChecks() async {
    if (!state.checksHasMore || state.isLoadingChecks) return;

    safeEmit(_tabLoading(isLoadingChecks: true));
    final result = await _loadChecks(page: state.checksPage + 1);
    switch (result) {
      case ApiSuccess<ProductionQualityCheckPage>(data: final page):
        safeEmit(
          _loaded(
            checks: [...state.checks, ...page.items],
            checksTotalCount: page.totalCount,
            checksPage: page.page,
            checksHasMore: page.hasMore,
          ),
        );
      case ApiFailure<ProductionQualityCheckPage>(failure: final failure):
        _emitError(failure);
    }
  }

  ProductionQualityTabLoading _tabLoading({
    bool isLoadingSamples = false,
    bool isLoadingResults = false,
    bool isLoadingChecks = false,
  }) {
    return ProductionQualityTabLoading(
      samples: state.samples,
      samplesTotalCount: state.samplesTotalCount,
      samplesPage: state.samplesPage,
      samplesHasMore: state.samplesHasMore,
      results: state.results,
      resultsTotalCount: state.resultsTotalCount,
      resultsPage: state.resultsPage,
      resultsHasMore: state.resultsHasMore,
      checks: state.checks,
      checksTotalCount: state.checksTotalCount,
      checksPage: state.checksPage,
      checksHasMore: state.checksHasMore,
      productionOrders: state.productionOrders,
      productionBatches: state.productionBatches,
      isLoadingSamples: isLoadingSamples,
      isLoadingResults: isLoadingResults,
      isLoadingChecks: isLoadingChecks,
      analysisParameters: state.analysisParameters,
    );
  }

  ProductionQualityLoaded _loaded({
    List<ProductionLabSample>? samples,
    int? samplesTotalCount,
    int? samplesPage,
    bool? samplesHasMore,
    List<ProductionLabResult>? results,
    int? resultsTotalCount,
    int? resultsPage,
    bool? resultsHasMore,
    List<ProductionQualityCheck>? checks,
    int? checksTotalCount,
    int? checksPage,
    bool? checksHasMore,
    List<ProductionOrderLookup>? productionOrders,
    List<ProductionQualityBatch>? productionBatches,
    List<ProductionAnalysisParameterLookup>? analysisParameters,
  }) {
    return ProductionQualityLoaded(
      samples: samples ?? state.samples,
      samplesTotalCount: samplesTotalCount ?? state.samplesTotalCount,
      samplesPage: samplesPage ?? state.samplesPage,
      samplesHasMore: samplesHasMore ?? state.samplesHasMore,
      results: results ?? state.results,
      resultsTotalCount: resultsTotalCount ?? state.resultsTotalCount,
      resultsPage: resultsPage ?? state.resultsPage,
      resultsHasMore: resultsHasMore ?? state.resultsHasMore,
      checks: checks ?? state.checks,
      checksTotalCount: checksTotalCount ?? state.checksTotalCount,
      checksPage: checksPage ?? state.checksPage,
      checksHasMore: checksHasMore ?? state.checksHasMore,
      productionOrders: productionOrders ?? state.productionOrders,
      productionBatches: productionBatches ?? state.productionBatches,
      analysisParameters: analysisParameters ?? state.analysisParameters,
    );
  }

  void _emitError(Failure failure) {
    safeEmit(
      ProductionQualityError(
        failure: failure,
        samples: state.samples,
        samplesTotalCount: state.samplesTotalCount,
        samplesPage: state.samplesPage,
        samplesHasMore: state.samplesHasMore,
        results: state.results,
        resultsTotalCount: state.resultsTotalCount,
        resultsPage: state.resultsPage,
        resultsHasMore: state.resultsHasMore,
        checks: state.checks,
        checksTotalCount: state.checksTotalCount,
        checksPage: state.checksPage,
        checksHasMore: state.checksHasMore,
        productionOrders: state.productionOrders,
        productionBatches: state.productionBatches,
        analysisParameters: state.analysisParameters,
      ),
    );
  }

  void _emitValidationError() {
    safeEmit(
      ProductionQualityError(
        failure: const Failure(
          code: FailureCode.validation,
          messageKey: 'failureValidation',
        ),
        samples: state.samples,
        samplesTotalCount: state.samplesTotalCount,
        samplesPage: state.samplesPage,
        samplesHasMore: state.samplesHasMore,
        results: state.results,
        resultsTotalCount: state.resultsTotalCount,
        resultsPage: state.resultsPage,
        resultsHasMore: state.resultsHasMore,
        checks: state.checks,
        checksTotalCount: state.checksTotalCount,
        checksPage: state.checksPage,
        checksHasMore: state.checksHasMore,
        productionOrders: state.productionOrders,
        productionBatches: state.productionBatches,
        analysisParameters: state.analysisParameters,
      ),
    );
  }
}
