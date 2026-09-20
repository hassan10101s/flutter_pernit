import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('SalesStatusCubit', () {
    test('loads order and emits OrderActionReady', () async {
      final repository = _SalesStatusRepository();
      final cubit = SalesStatusCubit(
        LoadSalesOrderByIdUseCase(repository),
        UpdateSalesOrderStatusUseCase(repository),
      );

      await cubit.load(15);

      expect(cubit.state, isA<OrderActionReady<SalesOrder>>());
      expect(cubit.state.item?.id, 15);
      expect(cubit.state.item?.status, 'open');
      await cubit.close();
    });

    test('emits OrderActionFailure on load error', () async {
      final repository = _SalesStatusRepository(fail: true);
      final cubit = SalesStatusCubit(
        LoadSalesOrderByIdUseCase(repository),
        UpdateSalesOrderStatusUseCase(repository),
      );

      await cubit.load(15);

      expect(cubit.state, isA<OrderActionFailure<SalesOrder>>());
      expect((cubit.state as OrderActionFailure<SalesOrder>).failure!.code,
          FailureCode.server);
      await cubit.close();
    });

    test('updates status successfully', () async {
      final repository = _SalesStatusRepository();
      final cubit = SalesStatusCubit(
        LoadSalesOrderByIdUseCase(repository),
        UpdateSalesOrderStatusUseCase(repository),
      );

      await cubit.load(15);
      expect(cubit.state, isA<OrderActionReady<SalesOrder>>());

      await cubit.updateStatus(15, 'loaded');

      expect(cubit.state, isA<OrderActionSuccess<SalesOrder>>());
      expect(cubit.state.item?.status, 'loaded');
      expect(repository.updatedId, 15);
      expect(repository.updatedStatus, 'loaded');
      await cubit.close();
    });

    test('updateStatus failure preserves original item', () async {
      final repository = _SalesStatusRepository(updateFail: true);
      final cubit = SalesStatusCubit(
        LoadSalesOrderByIdUseCase(repository),
        UpdateSalesOrderStatusUseCase(repository),
      );

      await cubit.load(15);

      await cubit.updateStatus(15, 'loaded');

      expect(cubit.state, isA<OrderActionFailure<SalesOrder>>());
      expect(cubit.state.item?.status, 'open');
      await cubit.close();
    });

    test('updateStatus is no-op when no order is loaded', () async {
      final repository = _SalesStatusRepository();
      final cubit = SalesStatusCubit(
        LoadSalesOrderByIdUseCase(repository),
        UpdateSalesOrderStatusUseCase(repository),
      );

      await cubit.updateStatus(15, 'shipped');

      expect(repository.updatedId, isNull);
      await cubit.close();
    });

    test('updateStatus returns void (fire-and-forget style)', () async {
      final repository = _SalesStatusRepository();
      final cubit = SalesStatusCubit(
        LoadSalesOrderByIdUseCase(repository),
        UpdateSalesOrderStatusUseCase(repository),
      );

      final result = cubit.updateStatus(15, 'delivered');

      expect(result, isA<Future<void>>());
      await cubit.close();
    });
  });
}

const _salesStatusOrder = SalesOrder(
  id: 15,
  orderNo: 'SO-001',
  customerId: 3,
  customerName: 'Acme Corp',
  warehouseSourceId: 1,
  status: 'open',
);

class _SalesStatusRepository implements SalesRepository {
  int? updatedId;
  String? updatedStatus;
  final bool fail;
  final bool updateFail;

  _SalesStatusRepository({this.fail = false, this.updateFail = false});

  @override
  Future<ApiResult<SalesOrder>> loadOrder(int id) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess(_salesStatusOrder);
  }

  @override
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) async {
    updatedId = id;
    updatedStatus = status;
    if (updateFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'updateFailed'));
    return ApiSuccess(_salesStatusOrder.copyWith(status: status));
  }

  @override
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(SalesOrderQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> updateOrder(int id, SalesOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrderDetail>> createDetail(SalesOrderDetailDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrderDetail>> updateDetail(int id, SalesOrderDetailDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteDetail(int id) => throw UnimplementedError();
}

extension on SalesOrder {
  SalesOrder copyWith({String? status}) {
    return SalesOrder(
      id: id,
      orderNo: orderNo,
      customerId: customerId,
      customerName: customerName,
      warehouseSourceId: warehouseSourceId,
      warehouseSourceName: warehouseSourceName,
      status: status ?? this.status,
      deliveryDate: deliveryDate,
      totalOrdered: totalOrdered,
      totalLoaded: totalLoaded,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
