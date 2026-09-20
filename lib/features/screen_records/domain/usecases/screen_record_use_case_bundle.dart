import '../repos/screen_record_repository.dart';
import 'add_screen_record_use_case.dart';
import 'delete_screen_record_use_case.dart';
import 'load_screen_records_use_case.dart';
import 'update_screen_record_use_case.dart';

class ScreenRecordUseCaseBundle {
  final LoadScreenRecordsUseCase load;
  final AddScreenRecordUseCase add;
  final UpdateScreenRecordUseCase update;
  final DeleteScreenRecordUseCase delete;

  ScreenRecordUseCaseBundle(ScreenRecordRepository repository)
    : load = LoadScreenRecordsUseCase(repository),
      add = AddScreenRecordUseCase(repository),
      update = UpdateScreenRecordUseCase(repository),
      delete = DeleteScreenRecordUseCase(repository);
}
