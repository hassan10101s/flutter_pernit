import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/features/production/domain/production_workflow_domain.dart';
import 'package:flutter_pernit/features/production/data/models/production_workflow_mappers.dart';

void main() {
  group('ProductionBatchSummary', () {
    test('from parseBatchSummary maps all fields', () {
      final json = {
        'id': 42,
        'batch_code': 'BATCH-2024-001',
        'total_bags': 50,
        'qc_status': 'quality_hold',
      };
      final result = parseBatchSummary(json);
      expect(result.id, 42);
      expect(result.batchCode, 'BATCH-2024-001');
      expect(result.bagCount, 50);
      expect(result.qcStatus, 'quality_hold');
    });

    test('equals and hashcode use all properties', () {
      const a = ProductionBatchSummary(
        id: 1,
        batchCode: 'B-1',
        bagCount: 100,
        qcStatus: 'passed',
      );
      const b = ProductionBatchSummary(
        id: 1,
        batchCode: 'B-1',
        bagCount: 100,
        qcStatus: 'passed',
      );
      const c = ProductionBatchSummary(
        id: 2,
        batchCode: 'B-2',
        bagCount: 200,
        qcStatus: 'failed',
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(a.hashCode, isNot(equals(c.hashCode)));
    });

    test('parseBatchSummary handles null/missing values', () {
      final json = <String, dynamic>{};
      final result = parseBatchSummary(json);
      expect(result.id, 0);
      expect(result.batchCode, '');
      expect(result.bagCount, 0);
      expect(result.qcStatus, '');
    });

    test('parseBatchSummary string ints are parsed', () {
      final json = {
        'id': '42',
        'batch_code': 'B-002',
        'total_bags': '75',
        'qc_status': 'passed',
      };
      final result = parseBatchSummary(json);
      expect(result.id, 42);
      expect(result.bagCount, 75);
    });

    test('parseBatchSummary handles null fields gracefully', () {
      final json = {
        'id': null,
        'batch_code': null,
        'total_bags': null,
        'qc_status': null,
      };
      final result = parseBatchSummary(json);
      expect(result.id, 0);
      expect(result.batchCode, '');
      expect(result.bagCount, 0);
      expect(result.qcStatus, '');
    });

    test('parseBatchSummary extra fields are ignored', () {
      final json = {
        'id': 1,
        'batch_code': 'B-003',
        'total_bags': 10,
        'qc_status': 'failed',
        'extra_field': 'should_be_ignored',
        'nested': {'key': 'value'},
      };
      final result = parseBatchSummary(json);
      expect(result.id, 1);
      expect(result.batchCode, 'B-003');
      expect(result.qcStatus, 'failed');
    });
  });

  group('DowntimeRecord', () {
    test('from parseDowntime maps all fields', () {
      final json = {
        'id': 7,
        'category': 'breakdown',
        'reason': 'Motor failure',
        'started_at': '2024-06-15T08:30:00Z',
        'ended_at': '2024-06-15T09:15:00Z',
        'duration_seconds': 2700,
      };
      final result = parseDowntime(json);
      expect(result.id, 7);
      expect(result.category, 'breakdown');
      expect(result.reason, 'Motor failure');
      expect(result.startedAt, DateTime.utc(2024, 6, 15, 8, 30));
      expect(result.endedAt, DateTime.utc(2024, 6, 15, 9, 15));
      expect(result.durationSeconds, 2700);
    });

    test('parseDowntime handles missing endedAt', () {
      final json = {
        'id': 8,
        'category': 'maintenance',
        'reason': 'Scheduled check',
        'started_at': '2024-06-15T10:00:00Z',
      };
      final result = parseDowntime(json);
      expect(result.id, 8);
      expect(result.endedAt, isNull);
      expect(result.durationSeconds, isNull);
    });

    test('parseDowntime handles null fields gracefully', () {
      final json = {
        'id': null,
        'category': null,
        'reason': null,
        'started_at': null,
        'ended_at': null,
        'duration_seconds': null,
      };
      final result = parseDowntime(json);
      expect(result.id, 0);
      expect(result.category, '');
      expect(result.reason, '');
      expect(result.startedAt, DateTime(0));
      expect(result.endedAt, isNull);
      expect(result.durationSeconds, isNull);
    });

    test('parseDowntime handles invalid date string', () {
      final json = {
        'id': 9,
        'category': 'other',
        'reason': 'test',
        'started_at': 'not-a-date',
        'ended_at': 'also-not-a-date',
      };
      final result = parseDowntime(json);
      expect(result.startedAt, DateTime(0));
      expect(result.endedAt, isNull);
    });

    test('parseDowntime handles zero duration', () {
      final json = {
        'id': 10,
        'category': 'operational',
        'reason': 'Quick stop',
        'started_at': '2024-06-15T10:00:00Z',
        'ended_at': '2024-06-15T10:00:00Z',
        'duration_seconds': 0,
      };
      final result = parseDowntime(json);
      expect(result.durationSeconds, 0);
      expect(result.startedAt, result.endedAt);
    });

    test('parseDowntime handles string ints', () {
      final json = {
        'id': '11',
        'category': 'maintenance',
        'reason': 'string id test',
        'started_at': '2024-06-15T10:00:00Z',
        'duration_seconds': '3600',
      };
      final result = parseDowntime(json);
      expect(result.id, 11);
      expect(result.durationSeconds, 3600);
    });

    test('equals and hashcode use all properties', () {
      final a = DateTime(2024, 1, 1);
      final b = DateTime(2024, 6, 15);
      final r1 = DowntimeRecord(
        id: 1,
        category: 'breakdown',
        reason: 'Reason A',
        startedAt: a,
        durationSeconds: 100,
      );
      final r2 = DowntimeRecord(
        id: 1,
        category: 'breakdown',
        reason: 'Reason A',
        startedAt: a,
        durationSeconds: 100,
      );
      final r3 = DowntimeRecord(
        id: 2,
        category: 'maintenance',
        reason: 'Reason B',
        startedAt: b,
        durationSeconds: 200,
      );
      expect(r1, equals(r2));
      expect(r1.hashCode, equals(r2.hashCode));
      expect(r1, isNot(equals(r3)));
      expect(r1.hashCode, isNot(equals(r3.hashCode)));
    });
  });

  group('WorkflowOrder parseOrder', () {
    test('parses batches and downtimes from full JSON', () {
      final json = {
        'id': 1,
        'order_no': 'PO-001',
        'product': 10,
        'product_name_display': 'Test Product',
        'formula': 5,
        'formula_name': 'Formula A',
        'production_line': 3,
        'production_line_detail': {'display_name': 'Line 1'},
        'warehouse_finished_goods': 2,
        'warehouse_finished_goods_detail': {'display_name': 'WH-A'},
        'planned_quantity_kg': '1000.000',
        'status': 'in_progress',
        'runtime_status': 'running',
        'total_delivered_kg': '500.000',
        'total_consumed_kg': '300.000',
        'actual_running_seconds': 7200,
        'phases': [],
        'line_silo_balances': [],
        'material_deliveries': [],
        'material_consumptions': [],
        'finished_goods_batches': [
          {
            'id': 1,
            'batch_code': 'B-001',
            'total_bags': 50,
            'qc_status': 'quality_hold',
          },
        ],
        'downtime_records': [
          {
            'id': 1,
            'category': 'breakdown',
            'reason': 'Motor fault',
            'started_at': '2024-06-15T08:30:00Z',
            'ended_at': '2024-06-15T09:00:00Z',
            'duration_seconds': 1800,
          },
        ],
      };
      final order = parseOrder(json);
      expect(order.batches.length, 1);
      expect(order.batches.first.batchCode, 'B-001');
      expect(order.batches.first.qcStatus, 'quality_hold');
      expect(order.downtimes.length, 1);
      expect(order.downtimes.first.category, 'breakdown');
      expect(order.downtimes.first.durationSeconds, 1800);
    });

    test('handles missing batches and downtimes', () {
      final json = {
        'id': 1,
        'order_no': 'PO-001',
        'product': 10,
        'product_name_display': 'Test',
        'formula': 5,
        'formula_name': 'F1',
        'production_line': 3,
        'production_line_detail': {'display_name': 'L1'},
        'warehouse_finished_goods': 2,
        'warehouse_finished_goods_detail': {'display_name': 'WH'},
        'planned_quantity_kg': '1000',
        'status': 'planned',
        'runtime_status': 'idle',
        'total_delivered_kg': '0',
        'total_consumed_kg': '0',
        'actual_running_seconds': 0,
        'phases': [],
        'line_silo_balances': [],
        'material_deliveries': [],
        'material_consumptions': [],
      };
      final order = parseOrder(json);
      expect(order.batches, isEmpty);
      expect(order.downtimes, isEmpty);
    });

    test('handles null instead of list for batches and downtimes', () {
      final json = {
        'id': 1,
        'order_no': 'PO-002',
        'product': 11,
        'product_name_display': 'Null list test',
        'formula': 6,
        'formula_name': 'F2',
        'production_line': 4,
        'production_line_detail': {'display_name': 'L2'},
        'warehouse_finished_goods': 3,
        'warehouse_finished_goods_detail': {'display_name': 'WH2'},
        'planned_quantity_kg': '500',
        'status': 'planned',
        'runtime_status': 'idle',
        'total_delivered_kg': '0',
        'total_consumed_kg': '0',
        'actual_running_seconds': 0,
        'phases': [],
        'line_silo_balances': [],
        'material_deliveries': [],
        'material_consumptions': [],
        'finished_goods_batches': null,
        'downtime_records': null,
      };
      final order = parseOrder(json);
      expect(order.batches, isEmpty);
      expect(order.downtimes, isEmpty);
    });

    test('handles non-list types for batches and downtimes', () {
      final json = {
        'id': 1,
        'order_no': 'PO-003',
        'product': 12,
        'product_name_display': 'Wrong type test',
        'formula': 7,
        'formula_name': 'F3',
        'production_line': 5,
        'production_line_detail': {'display_name': 'L3'},
        'warehouse_finished_goods': 4,
        'warehouse_finished_goods_detail': {'display_name': 'WH3'},
        'planned_quantity_kg': '250',
        'status': 'planned',
        'runtime_status': 'idle',
        'total_delivered_kg': '0',
        'total_consumed_kg': '0',
        'actual_running_seconds': 0,
        'phases': [],
        'line_silo_balances': [],
        'material_deliveries': [],
        'material_consumptions': [],
        'finished_goods_batches': 'not_a_list',
        'downtime_records': 123,
      };
      final order = parseOrder(json);
      expect(order.batches, isEmpty);
      expect(order.downtimes, isEmpty);
    });

    test('order props include new fields', () {
      final json = {
        'id': 1,
        'order_no': 'PO-004',
        'product': 13,
        'product_name_display': 'Props test',
        'formula': 8,
        'formula_name': 'F4',
        'production_line': 6,
        'production_line_detail': {'display_name': 'L4'},
        'warehouse_finished_goods': 5,
        'warehouse_finished_goods_detail': {'display_name': 'WH4'},
        'planned_quantity_kg': '100',
        'status': 'planned',
        'runtime_status': 'idle',
        'total_delivered_kg': '0',
        'total_consumed_kg': '0',
        'actual_running_seconds': 0,
        'phases': [],
        'line_silo_balances': [],
        'material_deliveries': [],
        'material_consumptions': [],
        'finished_goods_batches': [
          {'id': 1, 'batch_code': 'B-PROPS', 'total_bags': 5, 'qc_status': 'passed'},
        ],
        'downtime_records': [
          {'id': 1, 'category': 'breakdown', 'reason': 'X', 'started_at': '2024-01-01T00:00:00Z'},
        ],
      };
      final a = parseOrder(json);
      final b = parseOrder(Map<String, dynamic>.from(json));
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a.batches, isNotEmpty);
      expect(a.downtimes, isNotEmpty);
    });
  });
}
