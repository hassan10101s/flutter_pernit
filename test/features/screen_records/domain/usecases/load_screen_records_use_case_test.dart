import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/screen_records/pernit_screen_record.dart';
import 'package:flutter_pernit/features/screen_records/domain/repos/screen_record_repository.dart';
import 'package:flutter_pernit/features/screen_records/domain/usecases/load_screen_records_use_case.dart';

void main() {
  test('load screen records delegates to repository', () async {
    final repository = _ScreenRecordRepository();
    final useCase = LoadScreenRecordsUseCase(repository);

    final result = await useCase();

    expect(result, isA<ApiSuccess<List<PernitScreenRecord>>>());
    final records = (result as ApiSuccess<List<PernitScreenRecord>>).data;
    expect(records, hasLength(1));
    expect(records.first.title, 'Sample 001');
    expect(repository.fetchCalls, 1);
  });
}

class _ScreenRecordRepository implements ScreenRecordRepository {
  var fetchCalls = 0;

  @override
  Future<ApiResult<List<PernitScreenRecord>>> fetchRecords() async {
    fetchCalls++;
    return const ApiSuccess([
      PernitScreenRecord.api(title: 'Sample 001', fields: {'id': '1', 'title': 'Sample 001'}),
    ]);
  }

  @override
  Future<ApiResult<List<PernitScreenRecord>>> addRecord(
    PernitScreenRecord record,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<PernitScreenRecord>>> updateRecord(
    int index,
    PernitScreenRecord record,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<PernitScreenRecord>>> deleteRecord(int index) =>
      throw UnimplementedError();
}
