import 'package:dio/dio.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/core/value_objects/erp_decimal.dart';
import 'package:flutter_pernit/features/orders/data/bulk_raw_sale_repository.dart';
import 'package:flutter_pernit/features/orders/domain/bulk_raw_sale.dart';
import 'package:flutter_pernit/features/orders/presentation/bloc/bulk_raw_sale_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'bulk source compares available kilograms against exact localized quantities',
    () {
      final source = BulkStockSource(4, 'DDGS', ErpDecimal.parse('39.970'));
      expect(source.covers(ErpDecimal.parse('39.97'), BulkSaleUnit.kg), isTrue);
      expect(
        source.covers(
          ErpDecimal.tryParseLocalized('٠٫٠٣٩٩٧')!,
          BulkSaleUnit.ton,
        ),
        isTrue,
      );
      expect(
        source.covers(ErpDecimal.parse('0.04'), BulkSaleUnit.ton),
        isFalse,
      );
      expect(
        source.covers(ErpDecimal.parse('40.060'), BulkSaleUnit.kg),
        isFalse,
      );
    },
  );

  test(
    'the sale retains exact weights and silo setup converts localized tons',
    () {
      final draft = _draft();
      expect(draft.isValid, isTrue);
      expect(
        BulkRawSaleDraft.validQuantity(
          ErpDecimal.parse('0.0000001'),
          BulkSaleUnit.ton,
        ),
        isFalse,
      );
      expect(
        BulkRawSaleDraft.validQuantity(
          ErpDecimal.parse('0.0001'),
          BulkSaleUnit.kg,
        ),
        isFalse,
      );
      expect(ErpDecimal.tryParseLocalizedTonsAsKg('١٠٠٫٥')?.value, '100500');
      expect(
        ErpDecimal.tryParseLocalizedTonsAsKg('0.000000001')?.value,
        '0.000001',
      );
      expect(ErpDecimal.tryParseLocalizedTonsAsKg('1000000000'), isNull);
    },
  );

  test(
    'retry uses the same logical operation after an uncertain response',
    () async {
      final repository = _TimedOutOnce();
      final cubit = BulkRawSaleCubit(
        CompleteBulkRawSale(repository),
        IdempotencyKeyFactory(),
      );
      addTearDown(cubit.close);
      final draft = _draft();
      await cubit.submit(draft);
      expect(cubit.state, isA<BulkRawSalePending>());
      await cubit.submit(_draft());
      expect(repository.keys, hasLength(1));
      await cubit.retry();
      expect(repository.keys, hasLength(2));
      expect(repository.keys.toSet(), hasLength(1));
      expect(repository.drafts, [same(draft), same(draft)]);
      expect((cubit.state as BulkRawSaleCompleted).receipt.number, 'RMS-1');
    },
  );

  test(
    'multipart request sends the chosen silo without a photo and idempotency key',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid'))
        ..interceptors.add(IdempotencyInterceptor(IdempotencyKeyFactory()))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (request, handler) {
              expect(request.path, '${ApiConstants.warehouseOps}request-raw/');
              expect(request.method, 'POST');
              expect(
                request.headers[IdempotencyInterceptor.headerName],
                'logical-sale',
              );
              final payload = request.data as FormData;
              expect(Map.fromEntries(payload.fields), {
                'customer': '1',
                'raw_material': '2',
                'warehouse': '3',
                'storage_silo': '4',
                'quantity': '0.125',
                'unit': 'ton',
                'vehicle_no': 'TRK-1',
                'driver_name': 'Driver',
                'reason': 'Sale',
              });
              expect(payload.files, isEmpty);
              handler.resolve(
                Response(
                  requestOptions: request,
                  statusCode: 201,
                  data: <String, dynamic>{'number': 'RMS-1'},
                ),
              );
            },
          ),
        );
      final result = await BulkRawSaleRemoteDataSource(
        dio,
      ).submit(_draft(), 'logical-sale');
      expect(result.number, 'RMS-1');
      expect(result.number, 'RMS-1');
    },
  );
}

BulkRawSaleDraft _draft() => BulkRawSaleDraft(
  customerId: 1,
  materialId: 2,
  warehouseId: 3,
  siloId: 4,
  quantity: ErpDecimal.tryParseLocalized('٠٫١٢٥')!,
  unit: BulkSaleUnit.ton,
  vehicle: 'TRK-1',
  driver: 'Driver',
  reason: 'Sale',
);

class _TimedOutOnce implements BulkRawSaleRepository {
  final keys = <String>[];
  final drafts = <BulkRawSaleDraft>[];

  @override
  Future<ApiResult<BulkRawSaleReceipt>> submit(
    BulkRawSaleDraft draft,
    String key,
  ) async {
    keys.add(key);
    drafts.add(draft);
    return keys.length == 1
        ? const ApiFailure(
            Failure(code: FailureCode.timeout, messageKey: 'failureTimeout'),
          )
        : const ApiSuccess(BulkRawSaleReceipt(number: 'RMS-1'));
  }
}
