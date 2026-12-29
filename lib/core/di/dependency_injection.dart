import '../../features/orders/data/warehouse.dart';
import '../../features/orders/domain/warehouse.dart';
import '../../features/orders/presentation/bloc/warehouse_cubit.dart';
import 'package:dio/dio.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../analytics/analytics_service.dart';
import '../data/repos/draft_repository_impl.dart';
import '../database/app_database.dart';
import '../domain/repos/draft_repository.dart';
import '../errors/api_result.dart';

import '../../features/home/data/dashboard_remote_data_source.dart';
import '../../features/home/data/dashboard_repository.dart';
import '../../features/home/domain/dashboard.dart';
import '../../features/home/presentation/bloc/dashboard_cubit.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repos/auth_repository_impl.dart';
import '../../features/auth/domain/repos/auth_repository.dart';
import '../../features/auth/domain/usecases/login_use_case.dart';
import '../../features/auth/domain/usecases/logout_use_case.dart';
import '../../features/auth/domain/usecases/restore_session_use_case.dart';
import '../../features/auth/domain/validators/login_validator.dart';
import '../../features/auth/presentation/bloc/auth_session_cubit.dart';
import '../../features/auth/presentation/bloc/auth_session_state.dart';
import '../../features/auth/presentation/bloc/login_cubit.dart';
import '../../features/auth/presentation/bloc/logout_cubit.dart';
import '../../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../../features/notifications/data/repos/notifications_repository_impl.dart';
import '../../features/notifications/domain/repos/notifications_repository.dart';
import '../../features/notifications/domain/usecases/get_unread_count_use_case.dart';
import '../../features/notifications/domain/usecases/load_notifications_use_case.dart';
import '../../features/notifications/domain/usecases/mark_all_notifications_read_use_case.dart';
import '../../features/notifications/domain/usecases/mark_notification_read_use_case.dart';
import '../../features/notifications/domain/usecases/register_push_device_use_case.dart';
import '../../features/notifications/domain/usecases/unregister_push_device_use_case.dart';
import '../../features/notifications/presentation/bloc/notification_cubit.dart';
import '../../features/raw_material_entry/data/datasources/raw_material_entry_remote_data_source.dart';
import '../../features/raw_material_entry/data/repos/raw_material_entry_repository_impl.dart';
import '../../features/raw_material_entry/domain/repos/raw_material_entry_repository.dart';
import '../../features/raw_material_entry/domain/usecases/raw_material_entry_use_cases.dart';
import '../../features/raw_material_entry/domain/usecases/raw_material_workflow_use_cases.dart';
import '../../features/raw_material_entry/presentation/bloc/raw_material_entry_cubit.dart';
import '../../features/raw_material_entry/presentation/bloc/raw_material_inventory_cubit.dart';
import '../../features/quality/data/datasources/production_quality_remote_data_source.dart';
import '../../features/quality/data/product_quality_workflow_data.dart';
import '../../features/quality/data/repos/production_quality_repository_impl.dart';
import '../../features/quality/data/repos/quality_record_repositories.dart';
import '../../features/quality/domain/repos/production_quality_repository.dart';
import '../../features/quality/domain/product_quality_workflow_domain.dart';
import '../../features/quality/domain/repos/quality_record_repository_factory.dart';
import '../../features/quality/domain/usecases/create_production_lab_result_use_case.dart';
import '../../features/quality/domain/usecases/create_production_lab_sample_use_case.dart';
import '../../features/quality/domain/usecases/complete_production_lab_sample_use_case.dart';
import '../../features/quality/domain/usecases/load_analysis_parameters_use_case.dart';
import '../../features/quality/domain/usecases/load_pending_production_batches_use_case.dart';
import '../../features/quality/domain/usecases/load_production_lab_results_use_case.dart';
import '../../features/quality/domain/usecases/load_production_lab_samples_use_case.dart';
import '../../features/quality/domain/usecases/load_production_order_by_id_use_case.dart'
    as qlty_ord;
import '../../features/quality/domain/usecases/load_production_orders_use_case.dart'
    as qlty_ords;
import '../../features/quality/domain/usecases/load_production_quality_checks_use_case.dart';
import '../../features/quality/presentation/bloc/production_quality_cubit.dart';
import '../../features/quality/presentation/product_quality_workflow_presentation.dart';
import '../../features/raw_material_entry/presentation/bloc/raw_material_quality_cubit.dart';
import '../../features/raw_material_entry/presentation/bloc/product_inventory_cubit.dart';
import '../../features/orders/orders_feature.dart';
import '../../features/orders/data/bulk_raw_sale_repository.dart';
import '../../features/orders/domain/bulk_raw_sale.dart';
import '../../features/orders/presentation/bloc/bulk_raw_sale_cubit.dart';
import '../../features/purchase_invoices/domain/invoice_intake.dart';
import '../../features/purchase_invoices/data/invoice_intake_repository.dart';
import '../../features/purchase_invoices/presentation/bloc/invoice_intake_cubit.dart';
import '../../features/settings/presentation/bloc/settings_record_cubits.dart';
import '../../features/catalog/catalog_feature.dart';
import '../../features/production/production_feature.dart';
import '../../features/production/data/datasources/production_silo_remote_data_source.dart';
import '../../features/production/data/repos/production_silo_repository_impl.dart';
import '../../features/production/domain/repos/production_silo_repository.dart';
import '../../features/production/domain/usecases/load_silos_use_case.dart';
import '../../features/production/domain/usecases/load_silo_use_case.dart';
import '../../features/production/domain/usecases/create_silo_use_case.dart';
import '../../features/production/domain/usecases/update_silo_use_case.dart';
import '../../features/production/domain/usecases/delete_silo_use_case.dart';
import '../../features/production/domain/usecases/load_silo_movements_use_case.dart';
import '../../features/production/domain/usecases/load_silo_stock_layers_use_case.dart';
import '../../features/production/domain/usecases/transfer_silo_use_case.dart';
import '../../features/production/domain/usecases/adjust_silo_stock_use_case.dart';
import '../../features/production/domain/usecases/return_silo_to_warehouse_use_case.dart';
import '../../features/production/domain/usecases/production_search_lines_usecase.dart';
import '../../features/production/domain/usecases/production_search_wip_warehouses_usecase.dart';
import '../../features/production/presentation/bloc/production_silo_cubit.dart';
import '../../features/production/presentation/bloc/production_silo_detail_cubit.dart';
import '../../features/payments/data/datasources/payment_remote_data_source.dart';
import '../../features/payments/data/repos/payment_repository_impl.dart';
import '../../features/payments/domain/repos/payment_repository.dart';
import '../../features/payments/domain/usecases/load_payments_use_case.dart';
import '../../features/payments/domain/usecases/create_payment_use_case.dart';
import '../../features/payments/domain/usecases/post_payment_use_case.dart';
import '../../features/payments/domain/usecases/delete_payment_use_case.dart';
import '../../features/payments/presentation/bloc/payment_cubit.dart';
import '../../features/purchase_invoices/data/datasources/purchase_invoice_remote_data_source.dart';
import '../../features/purchase_invoices/data/repos/purchase_invoice_repository_impl.dart';
import '../../features/purchase_invoices/domain/repos/purchase_invoice_repository.dart';
import '../../features/purchase_invoices/domain/usecases/load_purchase_invoices_use_case.dart';
import '../../features/purchase_invoices/domain/usecases/create_purchase_invoice_use_case.dart';
import '../../features/purchase_invoices/domain/usecases/update_purchase_invoice_use_case.dart';
import '../../features/purchase_invoices/domain/usecases/delete_purchase_invoice_use_case.dart';
import '../../features/purchase_invoices/presentation/bloc/purchase_invoice_cubit.dart';
import '../../features/sales_invoices/data/datasources/sales_invoice_remote_data_source.dart';
import '../../features/sales_invoices/data/repos/sales_invoice_repository_impl.dart';
import '../../features/sales_invoices/domain/repos/sales_invoice_repository.dart';
import '../../features/sales_invoices/domain/usecases/load_sales_invoices_use_case.dart';
import '../../features/sales_invoices/domain/usecases/load_sales_invoice_use_case.dart';
import '../../features/sales_invoices/domain/usecases/price_sales_invoice_use_case.dart';
import '../../features/sales_invoices/domain/usecases/post_sales_invoice_use_case.dart';
import '../../features/sales_invoices/presentation/bloc/sales_invoice_cubit.dart';
import '../../features/sales_invoices/presentation/bloc/sales_invoice_detail_cubit.dart';
import '../../features/production_lines/data/datasources/production_line_remote_data_source.dart';
import '../../features/production_lines/data/repos/production_line_repository_impl.dart';
import '../../features/production_lines/domain/repos/production_line_repository.dart';
import '../../features/production_lines/domain/usecases/load_lines_use_case.dart';
import '../../features/production_lines/domain/usecases/create_line_use_case.dart';
import '../../features/production_lines/domain/usecases/update_line_use_case.dart';
import '../../features/production_lines/domain/usecases/delete_line_use_case.dart';
import '../../features/production_lines/presentation/bloc/production_line_cubit.dart';
import '../../features/screen_records/data/datasources/screen_record_remote_data_source.dart';
import '../../features/screen_records/data/repos/screen_record_repository_dependencies.dart';
import '../auth/auth_interceptor.dart';
import '../auth/refresh_mutex.dart';
import '../auth/token_manager.dart';
import '../auth/token_refresh_gateway.dart';
import '../config/env_config.dart';
import '../errors/api_error_handler.dart';
import '../network/connection_checker.dart';
import '../network/idempotency_interceptor.dart';
import '../network/public_dio_factory.dart';
import '../network/secure_dio_factory.dart';
import '../network/websocket/notification_web_socket_service.dart';
import '../security/ssl_pinning_config.dart';
import '../notifications/local_notification_service.dart';
import '../notifications/notification_device_store.dart';
import '../notifications/notification_lifecycle_coordinator.dart';
import '../notifications/notification_router.dart';
import '../notifications/push_notification_service.dart';
import '../routing/app_router.dart';
import '../routing/auth_guard.dart';
import '../routing/permission_guard.dart';

final sl = GetIt.instance;

void configureDependencies() {
  sl
    ..registerLazySingleton<EnvConfig>(() => EnvConfig.instance)
    ..registerLazySingleton<FirebaseAnalytics>(() => FirebaseAnalytics.instance)
    ..registerLazySingleton<AnalyticsService>(
      () => AnalyticsService(sl<FirebaseAnalytics>()),
    )
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<TokenManager>(() => TokenManager(sl()))
    ..registerLazySingleton<TokenStore>(() => sl<TokenManager>())
    ..registerLazySingleton<RefreshMutex>(() => RefreshMutex())
    ..registerLazySingleton<PublicDioFactory>(() => PublicDioFactory(sl()))
    ..registerLazySingleton<DioAuthRemoteDataSource>(
      () => DioAuthRemoteDataSource(sl<PublicDioFactory>().create()),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => sl<DioAuthRemoteDataSource>(),
    )
    ..registerLazySingleton<TokenRefreshGateway>(
      () => sl<DioAuthRemoteDataSource>(),
    )
    ..registerLazySingleton<AuthInterceptor>(
      () => AuthInterceptor(sl(), sl(), sl()),
    )
    ..registerLazySingleton<IdempotencyKeyFactory>(
      () => IdempotencyKeyFactory(),
    )
    ..registerLazySingleton<AppDatabase>(() => AppDatabase.defaults(sl()))
    ..registerLazySingleton<DraftRepository>(
      () => DraftRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<IdempotencyInterceptor>(
      () => IdempotencyInterceptor(sl()),
    )
    ..registerLazySingleton<SslPinningConfig>(() {
      final env = sl<EnvConfig>().environmentName.trim().toLowerCase();
      return (env == 'prod' || env == 'production')
          ? SslPinningConfig.strict
          : SslPinningConfig.allowAll;
    })
    ..registerLazySingleton<SecureDioFactory>(
      () => SecureDioFactory(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<Dio>(() => sl<SecureDioFactory>().create())
    ..registerLazySingleton<DashboardRemoteDataSource>(
      () => DashboardRemoteDataSource(sl(), sl(), sl<TokenStore>()),
    )
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<DashboardUseCase>(() => DashboardUseCase(sl()))
    ..registerFactory<DashboardCubit>(() => DashboardCubit(sl()))
    ..registerLazySingleton<ConnectionChecker>(
      () => RemoteConnectionChecker(sl()),
    )
    ..registerLazySingleton<ApiErrorHandler>(() => const ApiErrorHandler())
    // Payments
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => DioPaymentRemoteDataSource(sl()),
    )
    ..registerLazySingleton<PaymentRepository>(
      () => PaymentRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadPaymentsUseCase>(
      () => LoadPaymentsUseCase(sl()),
    )
    ..registerLazySingleton<CreatePaymentUseCase>(
      () => CreatePaymentUseCase(sl()),
    )
    ..registerLazySingleton<DeletePaymentUseCase>(
      () => DeletePaymentUseCase(sl()),
    )
    ..registerLazySingleton<PostPaymentUseCase>(() => PostPaymentUseCase(sl()))
    ..registerFactory<PaymentCubit>(() => PaymentCubit(sl(), sl(), sl(), sl()))
    // Purchase Invoices
    ..registerLazySingleton<PurchaseInvoiceRemoteDataSource>(
      () => DioPurchaseInvoiceRemoteDataSource(sl()),
    )
    ..registerLazySingleton<PurchaseInvoiceRepository>(
      () => PurchaseInvoiceRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadPurchaseInvoicesUseCase>(
      () => LoadPurchaseInvoicesUseCase(sl()),
    )
    ..registerLazySingleton<CreatePurchaseInvoiceUseCase>(
      () => CreatePurchaseInvoiceUseCase(sl()),
    )
    ..registerLazySingleton<UpdatePurchaseInvoiceUseCase>(
      () => UpdatePurchaseInvoiceUseCase(sl()),
    )
    ..registerLazySingleton<DeletePurchaseInvoiceUseCase>(
      () => DeletePurchaseInvoiceUseCase(sl()),
    )
    ..registerFactory<PurchaseInvoiceCubit>(
      () => PurchaseInvoiceCubit(sl(), sl(), sl(), sl()),
    )
    // Sales Invoices
    ..registerLazySingleton<SalesInvoiceRemoteDataSource>(
      () => DioSalesInvoiceRemoteDataSource(sl()),
    )
    ..registerLazySingleton<SalesInvoiceRepository>(
      () => SalesInvoiceRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadSalesInvoicesUseCase>(
      () => LoadSalesInvoicesUseCase(sl()),
    )
    ..registerLazySingleton<LoadSalesInvoiceUseCase>(
      () => LoadSalesInvoiceUseCase(sl()),
    )
    ..registerLazySingleton<PriceSalesInvoiceUseCase>(
      () => PriceSalesInvoiceUseCase(sl()),
    )
    ..registerLazySingleton<PostSalesInvoiceUseCase>(
      () => PostSalesInvoiceUseCase(sl()),
    )
    ..registerFactory<SalesInvoiceCubit>(() => SalesInvoiceCubit(sl()))
    ..registerFactory<SalesInvoiceDetailCubit>(
      () => SalesInvoiceDetailCubit(sl(), sl(), sl()),
    )
    ..registerLazySingleton<ScreenRecordRemoteDataSource>(
      () => DioScreenRecordRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ScreenRecordRepositoryDependencies>(
      () => ScreenRecordRepositoryDependencies(
        remoteDataSource: sl(),
        apiErrorHandler: sl(),
        envConfig: sl(),
      ),
    )
    ..registerLazySingleton<QualityRecordRepositoryFactory>(
      () => DataQualityRecordRepositoryFactory(sl()),
    )
    ..registerLazySingleton<RawMaterialEntryRemoteDataSource>(
      () => DioRawMaterialEntryRemoteDataSource(sl()),
    )
    ..registerLazySingleton<RawMaterialEntryRepository>(
      () => RawMaterialEntryRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<RawMaterialReceivingRepository>(
      () => sl<RawMaterialEntryRepository>() as RawMaterialReceivingRepository,
    )
    ..registerLazySingleton<LoadRawMaterialEntriesUseCase>(
      () => LoadRawMaterialEntriesUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialEntryLookupsUseCase>(
      () => LoadRawMaterialEntryLookupsUseCase(sl()),
    )
    ..registerLazySingleton<CreateRawMaterialEntryUseCase>(
      () => CreateRawMaterialEntryUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialWorkflowUseCase>(
      () => LoadRawMaterialWorkflowUseCase(sl()),
    )
    ..registerLazySingleton<TakeRawMaterialSampleUseCase>(
      () => TakeRawMaterialSampleUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialSamplesUseCase>(
      () => LoadRawMaterialSamplesUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialAnalysisUseCase>(
      () => LoadRawMaterialAnalysisUseCase(sl()),
    )
    ..registerLazySingleton<SubmitRawMaterialAnalysisUseCase>(
      () => SubmitRawMaterialAnalysisUseCase(sl()),
    )
    ..registerLazySingleton<SubmitRawMaterialQualityDecisionUseCase>(
      () => SubmitRawMaterialQualityDecisionUseCase(sl()),
    )
    ..registerLazySingleton<RecordRawMaterialActualWeightUseCase>(
      () => RecordRawMaterialActualWeightUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialReceivingWorkflowUseCase>(
      () => LoadRawMaterialReceivingWorkflowUseCase(sl()),
    )
    ..registerLazySingleton<ReleaseRawMaterialVehicleUseCase>(
      () => ReleaseRawMaterialVehicleUseCase(sl()),
    )
    ..registerLazySingleton<RecordRawMaterialStorageUseCase>(
      () => RecordRawMaterialStorageUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialStorageWarehousesUseCase>(
      () => LoadRawMaterialStorageWarehousesUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialStorageSilosUseCase>(
      () => LoadRawMaterialStorageSilosUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialStockUseCase>(
      () => LoadRawMaterialStockUseCase(sl()),
    )
    ..registerLazySingleton<LoadRawMaterialStockMovementsUseCase>(
      () => LoadRawMaterialStockMovementsUseCase(sl()),
    )
    ..registerLazySingleton<CreateRawMaterialStockMovementUseCase>(
      () => CreateRawMaterialStockMovementUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductStockUseCase>(
      () => LoadProductStockUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductStockMovementsUseCase>(
      () => LoadProductStockMovementsUseCase(sl()),
    )
    ..registerLazySingleton<CreateProductStockMovementUseCase>(
      () => CreateProductStockMovementUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductStockLookupsUseCase>(
      () => LoadProductStockLookupsUseCase(sl()),
    )
    ..registerLazySingleton<AddProductStockUseCase>(
      () => AddProductStockUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionStockReceiveCandidatesUseCase>(
      () => LoadProductionStockReceiveCandidatesUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionStockReceiveDetailUseCase>(
      () => LoadProductionStockReceiveDetailUseCase(sl()),
    )
    ..registerLazySingleton<ReceiveProductionFinishedGoodsUseCase>(
      () => ReceiveProductionFinishedGoodsUseCase(sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<LoginValidator>(() => const LoginValidator())
    ..registerLazySingleton<LoginUseCase>(() => LoginUseCase(sl(), sl()))
    ..registerLazySingleton<LogoutUseCase>(() => LogoutUseCase(sl()))
    ..registerLazySingleton<RestoreSessionUseCase>(
      () => RestoreSessionUseCase(sl()),
    )
    ..registerLazySingleton<AuthSessionCubit>(() => AuthSessionCubit(sl()))
    ..registerFactory<LoginCubit>(() => LoginCubit(sl(), sl()))
    ..registerFactory<LogoutCubit>(() => LogoutCubit(sl(), sl(), sl()))
    ..registerFactory<NotificationCubit>(
      () => NotificationCubit(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<RawMaterialEntryCubit>(
      () => RawMaterialEntryCubit(sl(), sl(), sl()),
    )
    ..registerFactory<RawMaterialQualityCubit>(
      () => RawMaterialQualityCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<RawMaterialInventoryCubit>(
      () => RawMaterialInventoryCubit(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
      ),
    )
    ..registerFactory<ProductInventoryCubit>(
      () =>
          ProductInventoryCubit(sl(), sl(), sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<ProductionQualityRemoteDataSource>(
      () => DioProductionQualityRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductionQualityRepository>(
      () => ProductionQualityRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadProductionLabSamplesUseCase>(
      () => LoadProductionLabSamplesUseCase(sl()),
    )
    ..registerLazySingleton<CreateProductionLabSampleUseCase>(
      () => CreateProductionLabSampleUseCase(sl()),
    )
    ..registerLazySingleton<CompleteProductionLabSampleUseCase>(
      () => CompleteProductionLabSampleUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionLabResultsUseCase>(
      () => LoadProductionLabResultsUseCase(sl()),
    )
    ..registerLazySingleton<CreateProductionLabResultUseCase>(
      () => CreateProductionLabResultUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionQualityChecksUseCase>(
      () => LoadProductionQualityChecksUseCase(sl()),
    )
    ..registerLazySingleton<qlty_ords.LoadProductionOrdersUseCase>(
      () => qlty_ords.LoadProductionOrdersUseCase(sl()),
    )
    ..registerLazySingleton<qlty_ord.LoadProductionOrderByIdUseCase>(
      () => qlty_ord.LoadProductionOrderByIdUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionOrdersUseCase>(
      () => LoadProductionOrdersUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionOrderByIdUseCase>(
      () => LoadProductionOrderByIdUseCase(sl()),
    )
    ..registerLazySingleton<LoadAnalysisParametersUseCase>(
      () => LoadAnalysisParametersUseCase(sl()),
    )
    ..registerLazySingleton<LoadPendingProductionBatchesUseCase>(
      () => LoadPendingProductionBatchesUseCase(sl()),
    )
    ..registerFactory<ProductionQualityCubit>(
      () => ProductionQualityCubit(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        loadBatches: sl(),
      ),
    )
    ..registerLazySingleton<ProductQualityWorkflowRemoteDataSource>(
      () => DioProductQualityWorkflowRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductQualityWorkflowRepository>(
      () => ProductQualityWorkflowRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<LoadProductQualityWorkspaceUseCase>(
      () => LoadProductQualityWorkspaceUseCase(sl()),
    )
    ..registerFactory<ProductQualityWorkflowCubit>(
      () => ProductQualityWorkflowCubit(sl(), sl()),
    )
    ..registerLazySingleton<NotificationDeviceStore>(
      () => SecureNotificationDeviceStore(sl()),
    )
    ..registerLazySingleton<NotificationWebSocketService>(
      () => NotificationWebSocketService(sl(), sl(), sl()),
    )
    ..registerLazySingleton<LocalNotificationService>(
      () => LocalNotificationService(sl()),
    )
    ..registerLazySingleton<PushNotificationService>(
      () => PushNotificationService(),
    )
    ..registerLazySingleton<NotificationLifecycleCoordinator>(
      () => NotificationLifecycleCoordinator(
        sl<PushNotificationService>(),
        ({
          required String token,
          required String platform,
          required String environment,
          required String appVersion,
          required String locale,
          required String timezone,
        }) async {
          final result = await sl<RegisterPushDeviceUseCase>().call(
            token: token,
            platform: platform,
            environment: environment,
            appVersion: appVersion,
            locale: locale,
            timezone: timezone,
          );
          return switch (result) {
            ApiSuccess<int>(data: final id) => id,
            _ => null,
          };
        },
        (String token) async {
          await sl<UnregisterPushDeviceUseCase>().call(token);
        },
        sl(),
        sl(),
        sl(),
        sl(),
      ),
    )
    ..registerLazySingleton<AuthGuard>(
      () => AuthGuard(
        () => sl<AuthSessionCubit>().state is AuthSessionAuthenticated,
      ),
    )
    ..registerLazySingleton<PermissionGuard>(
      () => PermissionGuard(
        (permissions) {
          if (!sl.isRegistered<AuthSessionCubit>()) return true;
          final state = sl<AuthSessionCubit>().state;
          return state is AuthSessionAuthenticated &&
              state.session.user.hasAllPermissions(permissions);
        },
        (groups) {
          if (!sl.isRegistered<AuthSessionCubit>()) return true;
          final state = sl<AuthSessionCubit>().state;
          return state is AuthSessionAuthenticated &&
              state.session.user.hasAnyGroup(groups);
        },
      ),
    )
    ..registerLazySingleton<AppRouter>(() => AppRouter(sl(), sl()))
    ..registerLazySingleton<NotificationRouter>(() => NotificationRouter())
    ..registerLazySingleton<DioNotificationRemoteDataSource>(
      () => DioNotificationRemoteDataSource(sl()),
    )
    ..registerLazySingleton<NotificationRemoteDataSource>(
      () => sl<DioNotificationRemoteDataSource>(),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadNotificationsUseCase>(
      () => LoadNotificationsUseCase(sl()),
    )
    ..registerLazySingleton<GetUnreadCountUseCase>(
      () => GetUnreadCountUseCase(sl()),
    )
    ..registerLazySingleton<MarkNotificationReadUseCase>(
      () => MarkNotificationReadUseCase(sl()),
    )
    ..registerLazySingleton<MarkAllNotificationsReadUseCase>(
      () => MarkAllNotificationsReadUseCase(sl()),
    )
    ..registerLazySingleton<RegisterPushDeviceUseCase>(
      () => RegisterPushDeviceUseCase(sl()),
    )
    ..registerLazySingleton<UnregisterPushDeviceUseCase>(
      () => UnregisterPushDeviceUseCase(sl()),
    )
    // Orders - Lookups
    ..registerLazySingleton<OrderLookupRemoteDataSource>(
      () => DioOrderLookupRemoteDataSource(sl()),
    )
    ..registerLazySingleton<OrderLookupRepository>(
      () => OrderLookupRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<SearchSuppliersUseCase>(
      () => SearchSuppliersUseCase(sl()),
    )
    ..registerLazySingleton<SearchCustomersUseCase>(
      () => SearchCustomersUseCase(sl()),
    )
    ..registerLazySingleton<SearchRawMaterialsUseCase>(
      () => SearchRawMaterialsUseCase(sl()),
    )
    ..registerLazySingleton<SearchProductsUseCase>(
      () => SearchProductsUseCase(sl()),
    )
    ..registerLazySingleton<SearchWarehousesUseCase>(
      () => SearchWarehousesUseCase(sl()),
    )
    ..registerLazySingleton<SearchFormulasUseCase>(
      () => SearchFormulasUseCase(sl()),
    )
    ..registerLazySingleton<SearchReceivedRawMaterialsUseCase>(
      () => SearchReceivedRawMaterialsUseCase(sl()),
    )
    ..registerLazySingleton<SearchUnitsUseCase>(() => SearchUnitsUseCase(sl()))
    // Catalog - Products and atomic formula versions
    ..registerLazySingleton<CatalogRemoteDataSource>(
      () => DioCatalogRemoteDataSource(sl()),
    )
    ..registerLazySingleton<CatalogRepository>(
      () => CatalogRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<LoadProductsUseCase>(
      () => LoadProductsUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductUseCase>(() => LoadProductUseCase(sl()))
    ..registerLazySingleton<SaveProductUseCase>(() => SaveProductUseCase(sl()))
    ..registerLazySingleton<DeleteProductUseCase>(
      () => DeleteProductUseCase(sl()),
    )
    ..registerLazySingleton<SaveProductPackageUseCase>(
      () => SaveProductPackageUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductPackagesUseCase>(
      () => LoadProductPackagesUseCase(sl()),
    )
    ..registerLazySingleton<DeleteProductPackageUseCase>(
      () => DeleteProductPackageUseCase(sl()),
    )
    ..registerLazySingleton<LoadFormulasUseCase>(
      () => LoadFormulasUseCase(sl()),
    )
    ..registerLazySingleton<LoadFormulaUseCase>(() => LoadFormulaUseCase(sl()))
    ..registerLazySingleton<SaveFormulaUseCase>(() => SaveFormulaUseCase(sl()))
    ..registerLazySingleton<DeleteFormulaUseCase>(
      () => DeleteFormulaUseCase(sl()),
    )
    ..registerLazySingleton<FormulaActionUseCase>(
      () => FormulaActionUseCase(sl()),
    )
    ..registerLazySingleton<SearchCatalogLookupsUseCase>(
      () => SearchCatalogLookupsUseCase(sl()),
    )
    ..registerFactory<ProductListCubit>(() => ProductListCubit(sl(), sl()))
    ..registerFactory<ProductFormCubit>(
      () => ProductFormCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<FormulaListCubit>(() => FormulaListCubit(sl()))
    ..registerFactory<FormulaFormCubit>(
      () => FormulaFormCubit(sl(), sl(), sl(), sl(), sl()),
    )
    // Orders - Purchases
    ..registerLazySingleton<PurchaseRemoteDataSource>(
      () => DioPurchaseRemoteDataSource(sl()),
    )
    ..registerLazySingleton<PurchaseRepository>(
      () => PurchaseRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<LoadPurchaseOrdersUseCase>(
      () => LoadPurchaseOrdersUseCase(sl()),
    )
    ..registerLazySingleton<LoadPurchaseOrderByIdUseCase>(
      () => LoadPurchaseOrderByIdUseCase(sl()),
    )
    ..registerLazySingleton<CreatePurchaseOrderUseCase>(
      () => CreatePurchaseOrderUseCase(sl()),
    )
    ..registerLazySingleton<UpdatePurchaseOrderUseCase>(
      () => UpdatePurchaseOrderUseCase(sl()),
    )
    ..registerLazySingleton<DeletePurchaseOrderUseCase>(
      () => DeletePurchaseOrderUseCase(sl()),
    )
    ..registerLazySingleton<LoadPurchaseOrderDetailsUseCase>(
      () => LoadPurchaseOrderDetailsUseCase(sl()),
    )
    ..registerLazySingleton<CreatePurchaseOrderDetailUseCase>(
      () => CreatePurchaseOrderDetailUseCase(sl()),
    )
    ..registerLazySingleton<UpdatePurchaseOrderDetailUseCase>(
      () => UpdatePurchaseOrderDetailUseCase(sl()),
    )
    ..registerLazySingleton<DeletePurchaseOrderDetailUseCase>(
      () => DeletePurchaseOrderDetailUseCase(sl()),
    )
    ..registerLazySingleton<ClosePurchaseOrderUseCase>(
      () => ClosePurchaseOrderUseCase(sl()),
    )
    ..registerLazySingleton<ReopenPurchaseOrderUseCase>(
      () => ReopenPurchaseOrderUseCase(sl()),
    )
    ..registerFactory<PurchaseListCubit>(
      () => PurchaseListCubit(sl(), sl(), sl()),
    )
    ..registerFactory<PurchaseLifecycleCubit>(
      () => PurchaseLifecycleCubit(sl(), sl(), sl()),
    )
    ..registerFactory<PurchaseDetailCubit>(
      () => PurchaseDetailCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<PurchaseFormCubit>(
      () => PurchaseFormCubit(sl(), sl(), sl(), sl()),
    )
    // Orders - Sales
    ..registerLazySingleton<SalesRemoteDataSource>(
      () => DioSalesRemoteDataSource(sl()),
    )
    ..registerLazySingleton<SalesRepository>(
      () => SalesRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<LoadSalesOrdersUseCase>(
      () => LoadSalesOrdersUseCase(sl()),
    )
    ..registerLazySingleton<LoadSalesOrderByIdUseCase>(
      () => LoadSalesOrderByIdUseCase(sl()),
    )
    ..registerLazySingleton<CreateSalesOrderUseCase>(
      () => CreateSalesOrderUseCase(sl()),
    )
    ..registerLazySingleton<UpdateSalesOrderUseCase>(
      () => UpdateSalesOrderUseCase(sl()),
    )
    ..registerLazySingleton<DeleteSalesOrderUseCase>(
      () => DeleteSalesOrderUseCase(sl()),
    )
    ..registerLazySingleton<LoadSalesOrderDetailsUseCase>(
      () => LoadSalesOrderDetailsUseCase(sl()),
    )
    ..registerLazySingleton<CreateSalesOrderDetailUseCase>(
      () => CreateSalesOrderDetailUseCase(sl()),
    )
    ..registerLazySingleton<UpdateSalesOrderDetailUseCase>(
      () => UpdateSalesOrderDetailUseCase(sl()),
    )
    ..registerLazySingleton<DeleteSalesOrderDetailUseCase>(
      () => DeleteSalesOrderDetailUseCase(sl()),
    )
    ..registerLazySingleton<UpdateSalesOrderStatusUseCase>(
      () => UpdateSalesOrderStatusUseCase(sl()),
    )
    ..registerLazySingleton<WarehouseRemoteDataSource>(
      () => WarehouseRemoteDataSource(sl()),
    )
    ..registerLazySingleton<WarehouseRepository>(
      () => WarehouseRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<WarehouseWorkflow>(() => WarehouseWorkflow(sl()))
    ..registerFactory<WarehouseCubit>(() => WarehouseCubit(sl()))
    ..registerLazySingleton<BulkRawSaleRemoteDataSource>(
      () => BulkRawSaleRemoteDataSource(sl()),
    )
    ..registerLazySingleton<BulkRawSaleRepository>(
      () => BulkRawSaleRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<CompleteBulkRawSale>(
      () => CompleteBulkRawSale(sl()),
    )
    ..registerFactory<BulkRawSaleCubit>(() => BulkRawSaleCubit(sl(), sl()))
    ..registerLazySingleton<InvoiceIntakeRemoteDataSource>(
      () => InvoiceIntakeRemoteDataSource(sl()),
    )
    ..registerLazySingleton<InvoiceIntakeRepository>(
      () => InvoiceIntakeRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<InvoiceIntake>(() => InvoiceIntake(sl()))
    ..registerFactory<InvoiceIntakeCubit>(() => InvoiceIntakeCubit(sl(), sl()))
    ..registerFactory<RawStorageSiloRecordsCubit>(
      () => RawStorageSiloRecordsCubit(sl()),
    )
    ..registerFactory<SalesListCubit>(() => SalesListCubit(sl(), sl()))
    ..registerFactory<SalesDetailCubit>(
      () => SalesDetailCubit(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<SalesFormCubit>(
      () => SalesFormCubit(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<SalesStatusCubit>(() => SalesStatusCubit(sl(), sl()))
    // Production Orders
    ..registerLazySingleton<ProductionOrderRemoteDataSource>(
      () => DioProductionOrderRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductionLookupRemoteDataSource>(
      () => DioProductionLookupRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductionOrderRepository>(
      () => ProductionOrderRepositoryImpl(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<CreateProductionOrderUseCase>(
      () => CreateProductionOrderUseCase(sl()),
    )
    ..registerLazySingleton<UpdateProductionOrderUseCase>(
      () => UpdateProductionOrderUseCase(sl()),
    )
    ..registerLazySingleton<DeleteProductionOrderUseCase>(
      () => DeleteProductionOrderUseCase(sl()),
    )
    ..registerLazySingleton<LoadProductionMaterialsUseCase>(
      () => LoadProductionMaterialsUseCase(sl()),
    )
    ..registerLazySingleton<CreateProductionMaterialUseCase>(
      () => CreateProductionMaterialUseCase(sl()),
    )
    ..registerLazySingleton<UpdateProductionMaterialUseCase>(
      () => UpdateProductionMaterialUseCase(sl()),
    )
    ..registerLazySingleton<DeleteProductionMaterialUseCase>(
      () => DeleteProductionMaterialUseCase(sl()),
    )
    ..registerLazySingleton<ReserveMaterialsUseCase>(
      () => ReserveMaterialsUseCase(sl()),
    )
    ..registerLazySingleton<UpdateProductionStatusUseCase>(
      () => UpdateProductionStatusUseCase(sl()),
    )
    ..registerLazySingleton<ProductionSearchProductsUseCase>(
      () => ProductionSearchProductsUseCase(sl()),
    )
    ..registerLazySingleton<ProductionSearchFormulasUseCase>(
      () => ProductionSearchFormulasUseCase(sl()),
    )
    ..registerLazySingleton<ProductionSearchWarehousesUseCase>(
      () => ProductionSearchWarehousesUseCase(sl()),
    )
    ..registerLazySingleton<ProductionSearchLinesUseCase>(
      () => ProductionSearchLinesUseCase(sl()),
    )
    ..registerLazySingleton<ProductionSearchWipWarehousesUseCase>(
      () => ProductionSearchWipWarehousesUseCase(sl()),
    )
    ..registerLazySingleton<ProductionSearchReceivedRawMaterialsUseCase>(
      () => ProductionSearchReceivedRawMaterialsUseCase(sl()),
    )
    ..registerFactory<ProductionListCubit>(
      () => ProductionListCubit(sl(), sl()),
    )
    ..registerFactory<ProductionMaterialsCubit>(
      () => ProductionMaterialsCubit(sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<ProductionFormCubit>(
      () => ProductionFormCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerFactory<ProductionActionsCubit>(
      () => ProductionActionsCubit(sl(), sl(), sl()),
    )
    ..registerLazySingleton<ProductionWorkflowRemoteDataSource>(
      () => DioProductionWorkflowRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductionWorkflowRepository>(
      () => ProductionWorkflowRepositoryImpl(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<PackingCubit>(() => PackingCubit(sl()))
    ..registerLazySingleton<LoadProductionWorkflowUseCase>(
      () => LoadProductionWorkflowUseCase(sl()),
    )
    ..registerFactory<ProductionWorkflowCubit>(
      () => ProductionWorkflowCubit(sl(), sl(), sl()),
    )
    ..registerFactory<ProductionCreateCubit>(() => ProductionCreateCubit(sl()))
    // Production Silos
    ..registerLazySingleton<ProductionSiloRemoteDataSource>(
      () => DioProductionSiloRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductionSiloRepository>(
      () => ProductionSiloRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadSilosUseCase>(() => LoadSilosUseCase(sl()))
    ..registerLazySingleton<LoadSiloUseCase>(() => LoadSiloUseCase(sl()))
    ..registerLazySingleton<CreateSiloUseCase>(() => CreateSiloUseCase(sl()))
    ..registerLazySingleton<UpdateSiloUseCase>(() => UpdateSiloUseCase(sl()))
    ..registerLazySingleton<DeleteSiloUseCase>(() => DeleteSiloUseCase(sl()))
    ..registerLazySingleton<LoadSiloMovementsUseCase>(
      () => LoadSiloMovementsUseCase(sl()),
    )
    ..registerLazySingleton<LoadSiloStockLayersUseCase>(
      () => LoadSiloStockLayersUseCase(sl()),
    )
    ..registerLazySingleton<TransferSiloUseCase>(
      () => TransferSiloUseCase(sl()),
    )
    ..registerLazySingleton<ReturnSiloToWarehouseUseCase>(
      () => ReturnSiloToWarehouseUseCase(sl()),
    )
    ..registerFactory<ProductionSiloCubit>(
      () => ProductionSiloCubit(sl(), sl(), sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<AdjustSiloStockUseCase>(
      () => AdjustSiloStockUseCase(sl()),
    )
    ..registerFactory<ProductionSiloDetailCubit>(
      () => ProductionSiloDetailCubit(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
      ),
    )
    // Production Lines
    ..registerLazySingleton<ProductionLineRemoteDataSource>(
      () => DioProductionLineRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProductionLineRepository>(
      () => ProductionLineRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<LoadLinesUseCase>(() => LoadLinesUseCase(sl()))
    ..registerLazySingleton<CreateLineUseCase>(() => CreateLineUseCase(sl()))
    ..registerLazySingleton<UpdateLineUseCase>(() => UpdateLineUseCase(sl()))
    ..registerLazySingleton<DeleteLineUseCase>(() => DeleteLineUseCase(sl()))
    ..registerFactory<ProductionLineCubit>(
      () => ProductionLineCubit(sl(), sl(), sl(), sl()),
    );
}
