import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/core/screen_records/pernit_screen_record.dart';
import 'package:flutter_pernit/features/screen_records/domain/repos/screen_record_repository.dart';
import 'package:flutter_pernit/features/screen_records/domain/usecases/screen_record_use_case_bundle.dart';
import 'package:flutter_pernit/features/screen_records/presentation/bloc/screen_records_cubit.dart';
import 'package:flutter_pernit/features/screen_records/presentation/bloc/screen_records_state.dart';

void main() {
  group('ScreenRecordsCubit', () {
    late _ScreenRecordRepository repository;
    late _TestScreenRecordsCubit cubit;

    setUp(() {
      repository = _ScreenRecordRepository();
      cubit = _TestScreenRecordsCubit(ScreenRecordUseCaseBundle(repository));
    });

    tearDown(() {
      cubit.close();
    });

    test('initial state is ScreenRecordsInitial', () {
      expect(cubit.state, isA<ScreenRecordsInitial>());
    });

    test('load transitions through loading to loaded', () async {
      await cubit.load();

      expect(cubit.state, isA<ScreenRecordsLoaded>());
      final records = (cubit.state as ScreenRecordsLoaded).records;
      expect(records, hasLength(1));
      expect(records.first.title, 'Alpha');
    });

    test('addRecord success updates records', () async {
      await cubit.load();
      const newRecord = PernitScreenRecord.api(
        title: 'Beta',
        fields: {'title': 'Beta'},
      );

      await cubit.addRecord(newRecord);

      expect(cubit.state, isA<ScreenRecordsLoaded>());
      expect(
        (cubit.state as ScreenRecordsLoaded).records.map((r) => r.title),
        ['Alpha', 'Beta'],
      );
    });

    test('updateRecord success modifies existing record', () async {
      await cubit.load();
      const updated = PernitScreenRecord.api(
        title: 'Alpha Updated',
        fields: {'title': 'Alpha Updated'},
      );

      await cubit.updateRecord(0, updated);

      final records = (cubit.state as ScreenRecordsLoaded).records;
      expect(records.first.title, 'Alpha Updated');
    });

    test('deleteRecord success removes record', () async {
      await cubit.load();

      await cubit.deleteRecord(0);

      expect(cubit.state, isA<ScreenRecordsLoaded>());
      expect((cubit.state as ScreenRecordsLoaded).records, isEmpty);
    });

    test('load emits error on repository failure', () async {
      repository.failOnNextCall = true;

      await cubit.load();

      expect(cubit.state, isA<ScreenRecordsError>());
      expect(
        (cubit.state as ScreenRecordsError).failure.messageKey,
        'testFailure',
      );
    });
  });
}

class _ScreenRecordRepository implements ScreenRecordRepository {
  var failOnNextCall = false;
  final _records = <PernitScreenRecord>[
    const PernitScreenRecord.api(title: 'Alpha', fields: {'title': 'Alpha'}),
  ];

  @override
  Future<ApiResult<List<PernitScreenRecord>>> fetchRecords() async {
    if (failOnNextCall) {
      return const ApiFailure(
        Failure(code: FailureCode.unknown, messageKey: 'testFailure'),
      );
    }
    return ApiSuccess([..._records]);
  }

  @override
  Future<ApiResult<List<PernitScreenRecord>>> addRecord(
    PernitScreenRecord record,
  ) async {
    _records.add(record);
    return ApiSuccess([..._records]);
  }

  @override
  Future<ApiResult<List<PernitScreenRecord>>> updateRecord(
    int index,
    PernitScreenRecord record,
  ) async {
    _records[index] = record;
    return ApiSuccess([..._records]);
  }

  @override
  Future<ApiResult<List<PernitScreenRecord>>> deleteRecord(int index) async {
    _records.removeAt(index);
    return ApiSuccess([..._records]);
  }
}

class _TestScreenRecordsCubit extends ScreenRecordsCubit {
  _TestScreenRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}
