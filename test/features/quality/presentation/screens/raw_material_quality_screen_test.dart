import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/domain/entities/workflow_info.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/quality/presentation/screens/raw_material_quality_screen.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry_lookup.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_workflow.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/repos/raw_material_entry_repository.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/usecases/raw_material_workflow_use_cases.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/bloc/raw_material_quality_cubit.dart';

void main() {
  tearDown(() async {
    await sl.reset();
  });

  testWidgets('sample circle confirms and takes another sample', (
    tester,
  ) async {
    final repository = _QualityRepository(
      entry: _labEntry,
      workflow: _workflow(laboratoryTestsComplete: false),
    );
    await _pumpQualityScreen(tester, repository);

    await tester.tap(find.byIcon(Icons.science_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Current sample count: 1'), findsOneWidget);
    expect(find.text('Would you like to take another sample?'), findsOneWidget);
    expect(repository.sampleCreationCount, 0);

    await tester.tap(find.text('Take sample'));
    await tester.pumpAndSettle();

    expect(repository.sampleCreationCount, 1);
  });

  testWidgets('laboratory circle opens analysis for the existing sample', (
    tester,
  ) async {
    final repository = _QualityRepository(
      entry: _labEntry,
      workflow: _workflow(laboratoryTestsComplete: false),
    );
    await _pumpQualityScreen(tester, repository);

    await tester.tap(find.byIcon(Icons.biotech_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Complete sample analysis'), findsOneWidget);
  });

  testWidgets('sample analysis picker displays the full sampler name', (
    tester,
  ) async {
    final repository = _QualityRepository(
      entry: _labEntry,
      workflow: _workflow(laboratoryTestsComplete: false),
      samples: const [_sample, _anotherSample],
    );
    await _pumpQualityScreen(tester, repository);

    await tester.tap(find.byIcon(Icons.biotech_outlined));
    await tester.pumpAndSettle();

    expect(find.textContaining('Amina Hassan'), findsOneWidget);
  });

  testWidgets('completed quality batch still appears read-only', (
    tester,
  ) async {
    final repository = _QualityRepository(
      entry: _completedEntry,
      workflow: _workflow(laboratoryTestsComplete: true),
    );
    await _pumpQualityScreen(tester, repository);

    expect(find.text('Quality completed'), findsOneWidget);
    expect(find.text('Corn'), findsWidgets);
  });

  testWidgets('completed decision can be edited from the card action', (
    tester,
  ) async {
    final repository = _QualityRepository(
      entry: _editableCompletedEntry,
      workflow: _workflow(laboratoryTestsComplete: true),
    );
    await _pumpQualityScreen(tester, repository);

    expect(find.text('Quality completed'), findsOneWidget);
    await tester.ensureVisible(find.text('Edit quality decision'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit quality decision'));
    await tester.pumpAndSettle();

    final commentsField = tester.widget<TextField>(find.byType(TextField));
    expect(commentsField.controller?.text, 'Old note');
  });

  testWidgets('decision circle opens the decision sheet in quality', (
    tester,
  ) async {
    final repository = _QualityRepository(
      entry: _decisionEntry,
      workflow: _workflow(
        laboratoryTestsComplete: true,
        actions: [_issueDecisionAction],
      ),
    );
    await _pumpQualityScreen(tester, repository);

    await tester.ensureVisible(find.byIcon(Icons.gavel_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.gavel_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
  });
}

Future<void> _pumpQualityScreen(
  WidgetTester tester,
  _QualityRepository repository,
) async {
  sl.registerFactory<RawMaterialQualityCubit>(
    () => RawMaterialQualityCubit(
      LoadRawMaterialWorkflowUseCase(repository),
      LoadRawMaterialSamplesUseCase(repository),
      TakeRawMaterialSampleUseCase(repository),
      LoadRawMaterialAnalysisUseCase(repository),
      SubmitRawMaterialAnalysisUseCase(repository),
      SubmitRawMaterialQualityDecisionUseCase(repository),
      LoadRawMaterialReceivingWorkflowUseCase(repository),
    ),
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: false,
      builder: (context, child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: RawMaterialQualityScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

WorkflowInfo _workflow({
  required bool laboratoryTestsComplete,
  List<WorkflowAction> actions = const [],
}) {
  return WorkflowInfo(
    status: 'lab_pending',
    progressPercent: '50',
    steps: {
      'basic_information': const WorkflowStep(completed: true),
      'sample': const WorkflowStep(completed: true),
      'laboratory_tests': WorkflowStep(completed: laboratoryTestsComplete),
      'quality_acceptance': const WorkflowStep(completed: false),
    },
    availableActions: actions,
    blockers: const [],
  );
}

const _issueDecisionAction = WorkflowAction(
  code: 'issue_quality_decision',
  method: 'POST',
  url: '/quality-checks/',
  allowed: true,
  requiredPermission: '',
  blockers: [],
);

class _QualityRepository
    implements RawMaterialEntryRepository, RawMaterialReceivingRepository {
  final RawMaterialEntry entry;
  final WorkflowInfo workflow;
  final List<RawMaterialSample> samples;
  var sampleCreationCount = 0;

  _QualityRepository({
    required this.entry,
    required this.workflow,
    this.samples = const [_sample],
  });

  @override
  Future<ApiResult<RawMaterialEntryPage>> fetchWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    required int page,
  }) async {
    return ApiSuccess(
      RawMaterialEntryPage(
        entries: [entry],
        totalCount: 1,
        page: page,
        hasNextPage: false,
      ),
    );
  }

  @override
  Future<ApiResult<RawMaterialSamplePage>> fetchSamples({
    int? batchId,
    required int page,
  }) async {
    final pageSamples = batchId == null
        ? samples
        : samples.where((sample) => sample.batchId == batchId).toList();
    return ApiSuccess(
      RawMaterialSamplePage(
        samples: pageSamples,
        totalCount: pageSamples.length,
        page: page,
        hasNextPage: false,
      ),
    );
  }

  @override
  Future<ApiResult<RawMaterialSample>> takeSample(int batchId) async {
    sampleCreationCount += 1;
    return const ApiSuccess(_sample);
  }

  @override
  Future<ApiResult<WorkflowInfo>> fetchReceivingWorkflow(int batchId) async {
    return ApiSuccess(workflow);
  }

  @override
  Future<ApiResult<RawMaterialAnalysisWorkspace>> fetchAnalysisWorkspace(
    int sampleId,
  ) async {
    return const ApiSuccess(_workspace);
  }

  @override
  Future<ApiResult<bool>> submitQualityDecision({
    required int batchId,
    required RawMaterialQualityDecision decision,
    String? comments,
  }) async {
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<RawMaterialAnalysisWorkspace>> submitAnalysis({
    required int sampleId,
    required RawMaterialAnalysisSubmission submission,
  }) async {
    return const ApiSuccess(_workspace);
  }

  @override
  Future<ApiResult<bool>> releaseVehicle(int batchId) async {
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<bool>> recordStorage(RawMaterialStorageDraft draft) async {
    return const ApiSuccess(true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _sample = RawMaterialSample(
  id: 15,
  batchId: 8,
  rawMaterialName: 'Corn',
  sampleNumber: 'SMPL-8',
  status: 'completed',
  createdAt: null,
  takenByName: 'Amina Hassan',
);

const _anotherSample = RawMaterialSample(
  id: 16,
  batchId: 8,
  rawMaterialName: 'Corn',
  sampleNumber: 'SMPL-9',
  status: 'completed',
  createdAt: null,
);

const _workspace = RawMaterialAnalysisWorkspace(
  sample: _sample,
  batchId: 8,
  rawMaterialName: 'Corn',
  supplierWeight: 10,
  unit: 'Ton',
  warehouseName: 'Main',
  chemicalParameters: [],
  physicalParameters: [],
  sops: [],
  isComplete: true,
);

const _labEntry = RawMaterialEntry(
  id: 8,
  rawMaterialId: 1,
  purchaseOrderDetailId: 2,
  warehouseId: 3,
  rawMaterialName: 'Corn',
  supplierName: 'Supplier',
  quantityFromSupplier: 10,
  unitName: 'Ton',
  warehouseName: 'Main',
  status: RawMaterialEntryStatus.labPending,
  isSampled: true,
  isLabDone: false,
  isQcDone: false,
  isInStock: false,
  acceptedQuantity: null,
  rejectedQuantity: null,
  availableQuantity: null,
  measuredQuantity: null,
  vehicleNo: null,
  driverName: null,
  lotNo: null,
  expiryDate: null,
  createdAt: null,
);

const _completedEntry = RawMaterialEntry(
  id: 8,
  rawMaterialId: 1,
  purchaseOrderDetailId: 2,
  warehouseId: 3,
  rawMaterialName: 'Corn',
  supplierName: 'Supplier',
  quantityFromSupplier: 10,
  unitName: 'Ton',
  warehouseName: 'Main',
  status: RawMaterialEntryStatus.approved,
  isSampled: true,
  isLabDone: true,
  isQcDone: true,
  isInStock: true,
  acceptedQuantity: null,
  rejectedQuantity: null,
  availableQuantity: null,
  measuredQuantity: null,
  vehicleNo: null,
  driverName: null,
  lotNo: null,
  expiryDate: null,
  createdAt: null,
);

final _editableCompletedEntry = RawMaterialEntry(
  id: 8,
  rawMaterialId: 1,
  purchaseOrderDetailId: 2,
  warehouseId: 3,
  rawMaterialName: 'Corn',
  supplierName: 'Supplier',
  quantityFromSupplier: 10,
  unitName: 'Ton',
  warehouseName: 'Main',
  status: RawMaterialEntryStatus.approved,
  isSampled: true,
  isLabDone: true,
  isQcDone: true,
  isInStock: false,
  acceptedQuantity: null,
  rejectedQuantity: null,
  availableQuantity: null,
  measuredQuantity: null,
  vehicleNo: null,
  driverName: null,
  lotNo: null,
  expiryDate: null,
  createdAt: null,
  metadata: EntryMetadata(
    samplingHistory: [],
    qcHistory: [
      QcRecord(
        qcId: 1,
        checkedByName: 'Inspector',
        qcStatus: 'accepted',
        timestamp: DateTime.utc(2026),
        comments: 'Old note',
      ),
    ],
  ),
);

const _decisionEntry = RawMaterialEntry(
  id: 8,
  rawMaterialId: 1,
  purchaseOrderDetailId: 2,
  warehouseId: 3,
  rawMaterialName: 'Corn',
  supplierName: 'Supplier',
  quantityFromSupplier: 10,
  unitName: 'Ton',
  warehouseName: 'Main',
  status: RawMaterialEntryStatus.qcPending,
  isSampled: true,
  isLabDone: true,
  isQcDone: false,
  isInStock: false,
  acceptedQuantity: null,
  rejectedQuantity: null,
  availableQuantity: null,
  measuredQuantity: null,
  vehicleNo: null,
  driverName: null,
  lotNo: null,
  expiryDate: null,
  createdAt: null,
);
