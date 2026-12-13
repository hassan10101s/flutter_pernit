import '../../../../core/network/api_constants.dart';
import '../../../../core/screen_records/pernit_screen_record.dart';
import '../../../screen_records/data/repos/endpoint_screen_record_repository.dart';
import '../../../screen_records/data/repos/screen_record_repository_dependencies.dart';
import '../../../screen_records/domain/usecases/screen_record_use_case_bundle.dart';
import '../../../screen_records/presentation/bloc/screen_records_cubit.dart';

class RawStorageSiloRecordsCubit extends ScreenRecordsCubit {
  RawStorageSiloRecordsCubit(ScreenRecordRepositoryDependencies dependencies)
    : super(ScreenRecordUseCaseBundle(EndpointScreenRecordRepository(
        endpoint: ApiConstants.rawMaterialStorageSilos,
        initialRecords: const [],
        dependencies: dependencies,
      )));
}

class UnitsRecordsRepository extends EndpointScreenRecordRepository {
  UnitsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.units,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class UnitsRecordsCubit extends ScreenRecordsCubit {
  UnitsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class SopRecordsRepository extends EndpointScreenRecordRepository {
  SopRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.sopsLab,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class SopRecordsCubit extends ScreenRecordsCubit {
  SopRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class SopDetailsRecordsRepository extends EndpointScreenRecordRepository {
  SopDetailsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.sopDetailsLab,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class SopDetailsRecordsCubit extends ScreenRecordsCubit {
  SopDetailsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class WarehousesRecordsRepository extends EndpointScreenRecordRepository {
  WarehousesRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.warehouses,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class WarehousesRecordsCubit extends ScreenRecordsCubit {
  WarehousesRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class ProductsRecordsRepository extends EndpointScreenRecordRepository {
  ProductsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.products,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class ProductsRecordsCubit extends ScreenRecordsCubit {
  ProductsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class RawMaterialsRecordsRepository extends EndpointScreenRecordRepository {
  RawMaterialsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.rawMaterials,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class RawMaterialsRecordsCubit extends ScreenRecordsCubit {
  RawMaterialsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class ProductCategoriesRecordsRepository
    extends EndpointScreenRecordRepository {
  ProductCategoriesRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.productCategories,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class ProductCategoriesRecordsCubit extends ScreenRecordsCubit {
  ProductCategoriesRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class RawMaterialCategoriesRecordsRepository
    extends EndpointScreenRecordRepository {
  RawMaterialCategoriesRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.rawMaterialCategories,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class RawMaterialCategoriesRecordsCubit extends ScreenRecordsCubit {
  RawMaterialCategoriesRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class FormulasRecordsRepository extends EndpointScreenRecordRepository {
  FormulasRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.formulas,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class FormulasRecordsCubit extends ScreenRecordsCubit {
  FormulasRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class ProductionRulesRecordsRepository extends EndpointScreenRecordRepository {
  ProductionRulesRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.productionRules,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class ProductionRulesRecordsCubit extends ScreenRecordsCubit {
  ProductionRulesRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class LabParametersRecordsRepository extends EndpointScreenRecordRepository {
  LabParametersRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.parameterLabs,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class LabParametersRecordsCubit extends ScreenRecordsCubit {
  LabParametersRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class PhysicalLabsRecordsRepository extends EndpointScreenRecordRepository {
  PhysicalLabsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.physicalLabs,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class PhysicalLabsRecordsCubit extends ScreenRecordsCubit {
  PhysicalLabsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class AnalysisParametersRecordsRepository
    extends EndpointScreenRecordRepository {
  AnalysisParametersRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.analysisParametersRawMaterials,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class AnalysisParametersRecordsCubit extends ScreenRecordsCubit {
  AnalysisParametersRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class ReferenceMethodsRecordsRepository extends EndpointScreenRecordRepository {
  ReferenceMethodsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.referenceMethods,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class ReferenceMethodsRecordsCubit extends ScreenRecordsCubit {
  ReferenceMethodsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class PredictiveResultsRecordsRepository
    extends EndpointScreenRecordRepository {
  PredictiveResultsRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.predictiveResults,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class PredictiveResultsRecordsCubit extends ScreenRecordsCubit {
  PredictiveResultsRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class SuppliersRecordsRepository extends EndpointScreenRecordRepository {
  SuppliersRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.suppliers,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class SuppliersRecordsCubit extends ScreenRecordsCubit {
  SuppliersRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}

class CustomersRecordsRepository extends EndpointScreenRecordRepository {
  CustomersRecordsRepository(
    List<PernitScreenRecord> records, [
    ScreenRecordRepositoryDependencies? dependencies,
  ]) : super(
         endpoint: ApiConstants.customers,
         initialRecords: records,
         dependencies: dependencies,
       );
}

class CustomersRecordsCubit extends ScreenRecordsCubit {
  CustomersRecordsCubit(ScreenRecordUseCaseBundle bundle) : super(bundle);
}
