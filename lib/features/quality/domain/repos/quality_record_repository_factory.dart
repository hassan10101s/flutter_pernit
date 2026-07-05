import '../../../../core/screen_records/pernit_screen_record.dart';
import '../../../screen_records/domain/repos/screen_record_repository.dart';

abstract class QualityRecordRepositoryFactory {
  ScreenRecordRepository create({
    required String endpoint,
    required List<PernitScreenRecord> records,
  });
}
