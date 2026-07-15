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

  testWidgets('purchase list renders server filters and order summary', (
    tester,
  ) async {
    final repository = _ScreenPurchaseRepository();
    sl.registerFactory<PurchaseListCubit>(
      () => PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      ),
    );

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PurchaseListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Purchase orders'), findsOneWidget);
    expect(find.text('Delta Supply'), findsOneWidget);
    expect(find.text('Ordered'), findsWidgets);
    expect(find.text('Open'), findsWidgets);
    expect(find.textContaining('Total quantity'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Closed'));
    await tester.pumpAndSettle();
    expect(repository.lastQuery?.isClosed, isTrue);
  });
}

class _OrderLookupRepository implements OrderLookupRepository {
  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({
    String? search,
  }) async => const ApiSuccess([OrderLookup(id: 7, label: 'Delta Supply')]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchWarehouses({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchFormulas({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchReceivedRawMaterials({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search}) async =>
      const ApiSuccess([]);
}

class _ScreenPurchaseRepository implements PurchaseRepository {
  PurchaseOrderQuery? lastQuery;

  @override
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(
    PurchaseOrderQuery query,
  ) async {
    lastQuery = query;
    return const ApiSuccess(
      OrderPage(
        items: [
          PurchaseOrder(
            id: 8,
            supplierId: 7,
            supplierName: 'Delta Supply',
            status: 'ordered',
            totalAmount: '1250.0000',
            totalQuantity: '10.000000',
            isClosed: false,
            createdByUsername: 'xx',
          ),
        ],
        totalCount: 1,
        page: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<bool>> deleteOrder(int id) async => const ApiSuccess(true);

  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) =>
      throw UnimplementedError();
  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(
    int id,
    PurchaseOrderDraft draft,
  ) => throw UnimplementedError();
  @override
  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) => throw UnimplementedError();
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
