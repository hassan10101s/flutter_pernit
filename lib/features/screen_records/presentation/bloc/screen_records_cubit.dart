import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/screen_records/pernit_screen_record.dart';
import '../../domain/usecases/screen_record_use_case_bundle.dart';
import 'screen_records_state.dart';

abstract class ScreenRecordsCubit extends SafeCubit<ScreenRecordsState> {
  final ScreenRecordUseCaseBundle _useCases;

  ScreenRecordsCubit(ScreenRecordUseCaseBundle useCases)
    : _useCases = useCases,
      super(const ScreenRecordsInitial());

  Future<void> load() async {
    safeEmit(ScreenRecordsLoading(records: state.records));

    final result = await _useCases.load();
    _emitResult(result);
  }

  Future<void> addRecord(PernitScreenRecord record) async {
    final result = await _useCases.add(record);
    _emitResult(result);
  }

  Future<void> updateRecord(int index, PernitScreenRecord record) async {
    final result = await _useCases.update(index, record);
    _emitResult(result);
  }

  Future<void> deleteRecord(int index) async {
    final result = await _useCases.delete(index);
    _emitResult(result);
  }

  void _emitResult(ApiResult<List<PernitScreenRecord>> result) {
    switch (result) {
      case ApiSuccess<List<PernitScreenRecord>>(data: final records):
        safeEmit(ScreenRecordsLoaded(records: records));
      case ApiFailure<List<PernitScreenRecord>>(failure: final failure):
        safeEmit(ScreenRecordsError(failure: failure, records: state.records));
    }
  }
}
