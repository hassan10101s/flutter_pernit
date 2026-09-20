import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/screen_records/pernit_screen_record.dart';
import 'package:flutter_pernit/features/screen_records/data/repos/endpoint_screen_record_repository.dart';

void main() {
  group('EndpointScreenRecordRepository', () {
    test('returns initial records when remote is unavailable', () async {
      const initial = [
        PernitScreenRecord.api(title: 'Offline', fields: {'title': 'Offline'}),
      ];

      final repo = EndpointScreenRecordRepository(
        endpoint: '/test/',
        initialRecords: initial,
      );

      final result = await repo.fetchRecords();

      expect(result, isA<ApiSuccess<List<PernitScreenRecord>>>());
      expect(
        (result as ApiSuccess<List<PernitScreenRecord>>).data,
        hasLength(1),
      );
    });

    test('addRecord works without remote', () async {
      final repo = EndpointScreenRecordRepository(
        endpoint: '/test/',
        initialRecords: const [],
      );

      await repo.addRecord(
        const PernitScreenRecord.api(
          title: 'New',
          fields: {'title': 'New'},
        ),
      );

      final result = await repo.fetchRecords();
      expect(
        (result as ApiSuccess<List<PernitScreenRecord>>).data,
        hasLength(1),
      );
    });

    test('updateRecord validates index bounds', () async {
      final repo = EndpointScreenRecordRepository(
        endpoint: '/test/',
        initialRecords: const [
          PernitScreenRecord.api(title: 'A', fields: {'title': 'A'}),
        ],
      );

      await repo.updateRecord(
        5,
        const PernitScreenRecord.api(title: 'B', fields: {'title': 'B'}),
      );

      final result = await repo.fetchRecords();
      expect(
        (result as ApiSuccess<List<PernitScreenRecord>>).data.first.title,
        'A',
      );
    });

    test('deleteRecord validates index bounds', () async {
      final repo = EndpointScreenRecordRepository(
        endpoint: '/test/',
        initialRecords: const [
          PernitScreenRecord.api(title: 'X', fields: {'title': 'X'}),
        ],
      );

      await repo.deleteRecord(10);

      final result = await repo.fetchRecords();
      expect(
        (result as ApiSuccess<List<PernitScreenRecord>>).data,
        hasLength(1),
      );
    });
  });
}


