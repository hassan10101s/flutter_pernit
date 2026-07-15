import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  tearDown(() => sl.reset());

  testWidgets('purchase create form exposes commercial status', (tester) async {
    final repository = _PurchaseScreensRepository();
    final lookups = _LookupRepository();
    sl.registerFactory<PurchaseFormCubit>(
      () => PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        CreatePurchaseOrderUseCase(repository),
        UpdatePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(lookups),
      ),
    );

    await tester.pumpWidget(_app(const PurchaseFormScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Create purchase order'), findsWidgets);
    expect(find.text('Commercial status'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Save order'), findsOneWidget);
  });

  testWidgets('closed purchase detail is read only', (tester) async {
    final repository = _PurchaseScreensRepository();
    final lookups = _LookupRepository();
    sl.registerFactory<PurchaseDetailCubit>(
      () => PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(lookups),
        SearchUnitsUseCase(lookups),
      ),
    );
    sl.registerFactory<PurchaseLifecycleCubit>(
      () => PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        ClosePurchaseOrderUseCase(repository),
        ReopenPurchaseOrderUseCase(repository),
      ),
    );

    await tester.pumpWidget(_app(const PurchaseDetailScreen(orderId: 8)));
    await tester.pumpAndSettle();

    expect(find.text('Delta Supply'), findsOneWidget);
    expect(
      find.text(
        'This purchase order is operationally closed. Its lines are read-only.',
      ),
      findsOneWidget,
    );
    expect(find.text('Yellow Corn'), findsOneWidget);
    expect(find.byTooltip('Add line item'), findsNothing);
    expect(find.byTooltip('Edit'), findsNothing);
  });
}

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

class _PurchaseScreensRepository implements PurchaseRepository {
  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) async {
    return const ApiSuccess(
      PurchaseOrder(
        id: 8,
        supplierId: 7,
        supplierName: 'Delta Supply',
        status: 'ordered',
        totalAmount: '1250.0000',
        totalQuantity: '10.000000',
        isClosed: true,
        createdByUsername: 'xx',
      ),
    );
  }

  @override
  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    return const ApiSuccess(
      OrderPage(
        items: [
          PurchaseOrderDetail(
            id: 12,
            purchaseOrderId: 8,
            rawMaterialId: 3,
            rawMaterialName: 'Yellow Corn',
            unitId: 2,
            unitName: 'kg',
            quantity: '10.000000',
            receivedQuantity: '2.000000',
            available: '8.000000',
            purchaseOrderIsClosed: true,
          ),
        ],
        totalCount: 1,
        page: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) async {
    return loadOrder(8);
  }

  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(
    int id,
    PurchaseOrderDraft draft,
  ) async => loadOrder(id);

  @override
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(
    PurchaseOrderQuery query,
  ) => throw UnimplementedError();
  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();
  @override
  Future<ApiResult<PurchaseOrderDetail>> createDetail(
    PurchaseOrderDetailDraft draft,
  ) => throw UnimplementedError();
  @override
  Future<ApiResult<PurchaseOrderDetail>> updateDetail(
    int id,
    PurchaseOrderDetailDraft draft,
  ) => throw UnimplementedError();
  @override
  Future<ApiResult<bool>> deleteDetail(int id) => throw UnimplementedError();
  @override
  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason}) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason}) =>
      throw UnimplementedError();
}

class _LookupRepository implements OrderLookupRepository {
  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search}) async {
    return const ApiSuccess([OrderLookup(id: 7, label: 'Delta Supply')]);
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({
    String? search,
  }) async => const ApiSuccess([OrderLookup(id: 3, label: 'Yellow Corn')]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search}) async =>
      const ApiSuccess([OrderLookup(id: 2, label: 'kg')]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search}) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<List<OrderLookup>>> searchWarehouses({String? search}) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<List<OrderLookup>>> searchFormulas({String? search}) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<List<OrderLookup>>> searchReceivedRawMaterials({
    String? search,
  }) => throw UnimplementedError();
}
