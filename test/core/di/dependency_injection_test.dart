import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/auth/token_manager.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/notifications/notification_lifecycle_coordinator.dart';
import 'package:flutter_pernit/core/notifications/push_notification_service.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/features/auth/domain/repos/auth_repository.dart';
import 'package:flutter_pernit/features/auth/presentation/bloc/auth_session_cubit.dart';
import 'package:flutter_pernit/features/auth/presentation/bloc/login_cubit.dart';
import 'package:flutter_pernit/features/orders/orders_feature.dart';
import 'package:flutter_pernit/features/production/production_feature.dart';
import 'package:flutter_pernit/features/quality/domain/repos/production_quality_repository.dart';
import 'package:flutter_pernit/features/quality/domain/repos/quality_record_repository_factory.dart';
import 'package:flutter_pernit/features/quality/presentation/bloc/production_quality_cubit.dart';
import 'package:flutter_pernit/features/quality/presentation/product_quality_workflow_presentation.dart';
import 'package:flutter_pernit/features/production/presentation/bloc/production_silo_detail_cubit.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/repos/raw_material_entry_repository.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/bloc/raw_material_entry_cubit.dart';

void main() {
  tearDown(() async {
    await sl.reset();
  });

  test('auth graph resolves registered dependencies', () {
    configureDependencies();

    expect(sl<TokenStore>(), same(sl<TokenManager>()));
    expect(sl<IdempotencyKeyFactory>(), isA<IdempotencyKeyFactory>());
    expect(sl<IdempotencyInterceptor>(), isA<IdempotencyInterceptor>());
    expect(sl<AuthRepository>(), isA<AuthRepository>());
    expect(sl<RawMaterialEntryRepository>(), isA<RawMaterialEntryRepository>());
    expect(sl<LoginCubit>(), isA<LoginCubit>());
    expect(sl<AuthSessionCubit>(), isA<AuthSessionCubit>());
    expect(sl<RawMaterialEntryCubit>(), isA<RawMaterialEntryCubit>());
    expect(sl<OrderLookupRepository>(), isA<OrderLookupRepository>());
    expect(sl<PurchaseRepository>(), isA<PurchaseRepository>());
    expect(sl<SalesRepository>(), isA<SalesRepository>());
    expect(sl<PurchaseListCubit>(), isA<PurchaseListCubit>());
    expect(sl<PurchaseFormCubit>(), isA<PurchaseFormCubit>());
    expect(sl<PurchaseDetailCubit>(), isA<PurchaseDetailCubit>());
    expect(sl<SalesListCubit>(), isA<SalesListCubit>());
    expect(sl<SalesFormCubit>(), isA<SalesFormCubit>());
    expect(sl<SalesDetailCubit>(), isA<SalesDetailCubit>());
    expect(sl<SalesStatusCubit>(), isA<SalesStatusCubit>());
    expect(sl<ProductionOrderRepository>(), isA<ProductionOrderRepository>());
    expect(sl<ProductionListCubit>(), isA<ProductionListCubit>());
    expect(sl<ProductionFormCubit>(), isA<ProductionFormCubit>());
    expect(sl<ProductionMaterialsCubit>(), isA<ProductionMaterialsCubit>());
    expect(sl<ProductionActionsCubit>(), isA<ProductionActionsCubit>());
    expect(
      sl<ProductionQualityRepository>(),
      isA<ProductionQualityRepository>(),
    );
    expect(
      sl<QualityRecordRepositoryFactory>(),
      isA<QualityRecordRepositoryFactory>(),
    );
    expect(sl<ProductionQualityCubit>(), isA<ProductionQualityCubit>());
    expect(
      sl<ProductQualityWorkflowCubit>(),
      isA<ProductQualityWorkflowCubit>(),
    );
    expect(sl<ProductionWorkflowCubit>(), isA<ProductionWorkflowCubit>());
    expect(
      sl<ProductionSiloDetailCubit>(),
      isA<ProductionSiloDetailCubit>(),
    );
    expect(sl<PushNotificationService>(), isA<PushNotificationService>());
    expect(
      sl<NotificationLifecycleCoordinator>(),
      isA<NotificationLifecycleCoordinator>(),
    );
  });
}
