import '../../../../core/screen_records/pernit_screen_record.dart';
import '../../../screen_records/data/repos/endpoint_screen_record_repository.dart';
import '../../../screen_records/data/repos/screen_record_repository_dependencies.dart';
import '../../../screen_records/domain/repos/screen_record_repository.dart';
import '../../domain/repos/quality_record_repository_factory.dart';

class DataQualityRecordRepositoryFactory
    implements QualityRecordRepositoryFactory {
  final ScreenRecordRepositoryDependencies _dependencies;

  const DataQualityRecordRepositoryFactory(this._dependencies);

  @override
  ScreenRecordRepository create({
    required String endpoint,
    required List<PernitScreenRecord> records,
  }) {
    return EndpointScreenRecordRepository(
      endpoint: endpoint,
      initialRecords: records,
      dependencies: _dependencies,
    );
  }
}
