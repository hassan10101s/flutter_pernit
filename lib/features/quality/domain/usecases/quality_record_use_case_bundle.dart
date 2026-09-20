import '../../../screen_records/domain/usecases/screen_record_use_case_bundle.dart';
import '../../../../core/screen_records/pernit_screen_record.dart';
import '../repos/quality_record_repository_factory.dart';

class QualityRecordUseCaseBundle {
  final QualityRecordRepositoryFactory _factory;

  QualityRecordUseCaseBundle(this._factory);

  ScreenRecordUseCaseBundle create({
    required String endpoint,
    required List<PernitScreenRecord> records,
  }) {
    final repository = _factory.create(endpoint: endpoint, records: records);
    return ScreenRecordUseCaseBundle(repository);
  }
}
