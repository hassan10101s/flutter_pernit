import 'package:flutter_pernit/features/quality/data/models/product_quality_workflow_mappers.dart'
    as mapper;
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/features/quality/data/product_quality_workflow_data.dart';
import 'package:flutter_pernit/features/quality/data/datasources/production_quality_remote_data_source.dart';
import 'package:flutter_pernit/features/quality/domain/product_quality_workflow_domain.dart';

void main() {
  group('product quality decision rules', () {
    test(
      'only the requested batch can be decided, even when both samples are complete',
      () {
        final workspace = mapper.workspaceFromJson({
          'production_order': 1,
          'batches': [
            for (final id in [1, 2, 3]) {'id': id, 'undecided_bags': 4},
          ],
          'samples': [
            for (final id in [1, 2])
              {'id': id, 'finished_goods_batch': id, 'status': 'completed'},
          ],
        });
        expect(workspace.readyBatches.map((b) => b.id), [1, 2]);
        expect(workspace.decisionBatches(2).single.id, 2);
        expect(workspace.decisionBatches(3), isEmpty);
      },
    );

    test('partial rejection requires exact positive bag split', () {
      const valid = QualityDecisionBatchDraft(
        batchId: 7,
        lineDecision: 'partial_rejected',
        affectedRemainingBags: 20,
        acceptedBags: 12,
        rejectedBags: 8,
        rejectionReason: 'Eight bags are outside specification',
      );
      const invalid = QualityDecisionBatchDraft(
        batchId: 7,
        lineDecision: 'partial_rejected',
        affectedRemainingBags: 20,
        acceptedBags: 12,
        rejectedBags: 7,
        rejectionReason: 'Mismatch',
      );

      expect(valid.isValid, isTrue);
      expect(invalid.isValid, isFalse);
    });

    test('rejection requires a reason while acceptance does not', () {
      const accepted = QualityDecisionBatchDraft(
        batchId: 7,
        lineDecision: 'accepted',
        affectedRemainingBags: 20,
        acceptedBags: 20,
      );
      const rejected = QualityDecisionBatchDraft(
        batchId: 7,
        lineDecision: 'rejected',
        affectedRemainingBags: 20,
        rejectedBags: 20,
      );

      expect(accepted.isValid, isTrue);
      expect(rejected.isValid, isFalse);
    });
  });

  group('product quality HTTP contract', () {
    test('sample creation is minimal and completion is explicit', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductionQualityRemoteDataSource(_dioWith(adapter));

      await remote.createSample(productionOrderId: 40);
      await remote.completeSample(12);

      expect(adapter.requests.map((request) => request.path), [
        ApiConstants.productionLabSamples,
        '${ApiConstants.productionLabSamples}12/complete/',
      ]);
      expect(adapter.requests.first.data, {'production_order': 40, 'is_line_sample': true});
      expect(adapter.requests.last.data, isEmpty);
    });

    test('sample creation identifies the finished batch', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductionQualityRemoteDataSource(_dioWith(adapter));
      await remote.createSample(productionOrderId: 40, finishedGoodsBatchId: 9);
      expect(adapter.requests.single.data, {
        'production_order': 40,
        'finished_goods_batch': 9,
      });
    });

    test(
      'all analysis parameter pages are available for sample results',
      () async {
        final adapter = _RecordingAdapter();
        final remote = DioProductionQualityRemoteDataSource(_dioWith(adapter));
        final parameters = await remote.fetchAnalysisParameters();
        expect(parameters.map((parameter) => parameter['id']), [11, 12, 21]);
        expect(
          adapter.requests
              .where((r) => r.path == ApiConstants.productionAnalysisParameters)
              .length,
          2,
        );
      },
    );

    test('workspace and trace use canonical GET endpoints', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductQualityWorkflowRemoteDataSource(
        _dioWith(adapter),
      );

      await remote.getWorkspace(40);
      await remote.getTrace(9);

      expect(adapter.requests.map((request) => request.path), [
        ApiConstants.productionOrderQualityDecisionWorkspace(40),
        '${ApiConstants.finishedGoodsBatches}9/trace/',
      ]);
      expect(adapter.requests.map((request) => request.method).toSet(), {
        'GET',
      });
    });

    test('decision writes and dispositions are idempotent', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductQualityWorkflowRemoteDataSource(
        _dioWith(adapter),
      );

      await remote.createDecision(const {
        'production_order': 40,
        'overall_decision': 'partial_rejected',
        'batch_lines': [
          {
            'batch_id': 9,
            'line_decision': 'partial_rejected',
            'affected_remaining_bags': 20,
            'accepted_bags': 12,
            'rejected_bags': 8,
            'rejection_reason': 'Out of specification',
            'disposition': 'hold',
          },
        ],
      });
      await remote.reviseDecision(6, const {
        'decision_version': 1,
        'batch_lines': [],
      });
      await remote.resolveHold(14, const {'disposition': 'rework'});
      await remote.quarantine(9);

      expect(adapter.requests.map((request) => request.path), [
        ApiConstants.productQualityDecisions,
        '${ApiConstants.productQualityDecisions}6/',
        '${ApiConstants.productQualityDecisionLines}14/resolve-hold/',
        '${ApiConstants.finishedGoodsBatches}9/quarantine/',
      ]);
      expect(adapter.requests.map((request) => request.method), [
        'POST',
        'PUT',
        'POST',
        'POST',
      ]);
      for (final request in adapter.requests) {
        expect(request.extra[IdempotencyInterceptor.requiredExtraKey], isTrue);
      }
    });
  });
}

Dio _dioWith(HttpClientAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'https://pernit.test'))
    ..httpClientAdapter = adapter;
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add(options);
    final Map<String, dynamic> payload;
    if (options.path == ApiConstants.productionAnalysisParameters) {
      final isFirstPage = options.queryParameters['page'] == 1;
      payload = {
        'results': [
          {'id': isFirstPage ? 11 : 12},
        ],
        'next': isFirstPage ? 'https://pernit.test/parameters/?page=2' : null,
      };
    } else if (options.path == ApiConstants.productPhysicalAnalysisParameters) {
      payload = {
        'results': [
          {'id': 21},
        ],
        'next': null,
      };
    } else {
      payload = options.path.startsWith(ApiConstants.productionLabSamples)
          ? const <String, dynamic>{
              'id': 12,
              'production_order': 40,
              'production_order_no': 'PO-40',
              'status': 'pending',
              'created_at': '2026-07-14T08:00:00Z',
            }
          : const <String, dynamic>{};
    }
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
