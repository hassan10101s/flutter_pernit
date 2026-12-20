import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/config/env_config.dart';
import 'package:flutter_pernit/core/errors/api_error_handler.dart';
import 'package:flutter_pernit/core/network/connection_checker.dart';
import 'package:flutter_pernit/core/pagination/paginated_page.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/features/production/data/datasources/production_silo_remote_data_source.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/features/production/production_feature.dart';

void main() {
  test('production order references use the creation date and full id', () {
    const original = '52fbaaad-9ccd-4b21-a1b7-c4cd2ce790cf';
    expect(
      productionOrderDisplayNo({
        'order_no': original,
        'created_at': '2026-12-12T00:24:00+02:00',
        'id': 241,
      }),
      '20261212-0241',
    );
    expect(
      productionOrderDisplayNo({'order_no': original, 'id': 10452}),
      'PO-10452',
    );
    expect(
      productionOrderDisplayNo({'order_no': 'PO-EXISTING', 'id': 4}),
      'PO-EXISTING',
    );
  });

  group('production workflow domain rules', () {
    const rework = EligibleMaterialSource(
      id: 22,
      sourceType: 'rework_lot',
      label: 'REWORK-22',
      rawMaterialName: 'Rework feed',
      receiptBatchCode: '',
      supplierLotNo: '',
      availableQuantityKg: '985',
      availableBags: 20,
      handlingMode: 'rework',
    );
    const bulk = EligibleMaterialSource(
      id: 3,
      sourceType: 'bulk_warehouse',
      label: 'Bulk warehouse',
      rawMaterialName: 'Corn',
      receiptBatchCode: '',
      supplierLotNo: '',
      availableQuantityKg: '8000',
      handlingMode: 'bulk',
    );

    test('rework requires bag count and independent actual weight', () {
      const valid = MaterialDeliveryDraft(
        requirementId: 91,
        siloId: 4,
        source: rework,
        quantity: '',
        unit: 'ton',
        bagCount: 20,
        actualQuantity: '0.985',
        weightImagePath: 'scale.jpg',
      );
      const missingActual = MaterialDeliveryDraft(
        requirementId: 91,
        siloId: 4,
        source: rework,
        quantity: '0.985',
        unit: 'ton',
        bagCount: 20,
        weightImagePath: 'scale.jpg',
      );

      expect(valid.isValid, isTrue);
      expect(missingActual.isValid, isFalse);
    });

    test('scale image is optional for packaged and rework loads', () {
      const packaged = EligibleMaterialSource(
        id: 63,
        sourceType: 'received_raw_material',
        label: 'RMREC-63',
        rawMaterialName: 'Corn',
        receiptBatchCode: 'RMREC-63',
        supplierLotNo: 'LOT-1',
        availableQuantityKg: '5000',
        handlingMode: 'packaged',
      );
      const packagedDraft = MaterialDeliveryDraft(
        siloId: 4,
        source: packaged,
        quantity: '2',
        unit: 'ton',
      );
      const reworkDraft = MaterialDeliveryDraft(
        siloId: 4,
        source: rework,
        quantity: '',
        unit: 'ton',
        bagCount: 20,
        actualQuantity: '0.985',
      );

      expect(packagedDraft.isValidLoad, isTrue);
      expect(reworkDraft.isValidLoad, isTrue);
    });

    test('eligible source maps supplier, receipt date and warehouse', () {
      final source = parseEligibleSource({
        'id': 63,
        'source_type': 'received_raw_material',
        'source_detail': {'display_name': 'RMREC-63'},
        'raw_material_name': 'Corn',
        'receipt_batch_code': 'RMREC-63',
        'supplier_lot_no': 'LOT-9',
        'available_quantity_kg': '5000',
        'handling_mode': 'packaged',
        'supplier_name': 'شركة النيل',
        'vehicle_arrived_at': '2026-12-01T08:30:00',
        'warehouse_name': 'مخزن الخامات الرئيسي',
      });

      expect(source.supplierName, 'شركة النيل');
      expect(source.receivedAt, DateTime(2026, 12, 1, 8, 30));
      expect(source.warehouseName, 'مخزن الخامات الرئيسي');
    });

    test('bulk is direct delivery only and requires no image', () {
      const draft = MaterialDeliveryDraft(
        requirementId: 91,
        siloId: 4,
        source: bulk,
        quantity: '8.750',
        unit: 'ton',
      );

      expect(bulk.canReserve, isFalse);
      expect(draft.isValid, isTrue);
    });

    test('ProductionCreateDraft enforces outputMode', () {
      const packedDraft = ProductionCreateDraft(
        productId: 1,
        formulaId: 1,
        plannedQuantity: '10',
        plannedUnit: 'ton',
        productionLineId: 1,
        warehouseId: 1,
        outputMode: 'packed',
      );
      const invalidModeDraft = ProductionCreateDraft(
        productId: 1,
        formulaId: 1,
        plannedQuantity: '10',
        plannedUnit: 'ton',
        productionLineId: 1,
        warehouseId: 1,
        outputMode: 'invalid',
      );

      expect(packedDraft.isValid, isTrue);
      expect(invalidModeDraft.isValid, isFalse);
    });
  });

  group('production workflow HTTP contract', () {
    test(
      'creation and writes use canonical endpoints and idempotency',
      () async {
        final adapter = _RecordingAdapter();
        final remote = DioProductionWorkflowRemoteDataSource(_dioWith(adapter));

        await remote.createOrder(const {
          'product': 8,
          'formula': 15,
          'planned_quantity': '10',
          'planned_unit': 'ton',
          'output_mode': 'packed',
          'production_line': 2,
          'warehouse': 5,
        });
        await remote.reserve(40, const {
          'items': [
            {
              'material_requirement': 91,
              'received_raw_material': 150,
              'quantity': '1000',
              'unit': 'kg',
            },
          ],
        });
        await remote.consume(40, const {
          'material_requirement': 91,
          'silo': 4,
          'quantity': '500',
          'unit': 'kg',
        });
        await remote.executeAction(40, 'start-production', const {});

        expect(adapter.requests.map((item) => item.path), [
          ApiConstants.productionOrders,
          ApiConstants.productionOrderReserveMaterials(40),
          ApiConstants.productionOrderMaterialConsumptions(40),
          ApiConstants.productionOrderAction(40, 'start-production'),
        ]);
        expect(adapter.requests.map((item) => item.method).toSet(), {'POST'});
        for (final request in adapter.requests) {
          expect(
            request.extra[IdempotencyInterceptor.requiredExtraKey],
            isTrue,
          );
        }
      },
    );

    test('eligible sources are requested by requirement and page', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductionWorkflowRemoteDataSource(_dioWith(adapter));

      await remote.getEligibleSources(40, 91, 3);

      final request = adapter.requests.single;
      expect(
        request.path,
        ApiConstants.productionOrderEligibleMaterialSources(40),
      );
      expect(request.queryParameters, {'material_requirement': 91, 'page': 3});
    });

    test(
      'standalone load uses the silo route without order or requirement fields',
      () async {
        final adapter = _RecordingAdapter(
          getPayload: const {
            'count': 1,
            'next': null,
            'results': [
              {
                'id': 63,
                'source_type': 'bulk_storage_silo',
                'source_warehouse': 12,
                'source_storage_silo': 63,
                'available_quantity_kg': '6000',
              },
            ],
          },
        );
        final repository = ProductionWorkflowRepositoryImpl(
          DioProductionWorkflowRemoteDataSource(_dioWith(adapter)),
          _Online(),
          const ApiErrorHandler(),
          _ConfiguredWorkflow(),
        );
        final sources = await repository.loadStandaloneSources(4, 10);
        final source =
            (sources as ApiSuccess<List<EligibleMaterialSource>>).data.single;
        final result = await repository.loadSiloMaterial(
          10,
          MaterialDeliveryDraft(
            siloId: 4,
            source: source,
            quantity: '4',
            unit: 'ton',
          ),
          'logical-fill',
        );
        expect(result, isA<ApiSuccess<bool>>());
        expect(adapter.requests.first.queryParameters, {
          'raw_material': 10,
          'page': 1,
        });
        final load = adapter.requests.last;
        expect(load.path, ApiConstants.productionSiloLoadMaterial(4));
        expect(load.headers[IdempotencyInterceptor.headerName], 'logical-fill');
        expect(Map.fromEntries((load.data as FormData).fields), {
          'raw_material': '10',
          'unit': 'ton',
          'source_warehouse': '12',
          'source_storage_silo': '63',
          'quantity': '4',
        });
      },
    );

    test('reads unpaginated silo layers and movements', () async {
      final adapter = _RecordingAdapter(
        getPayload: const [
          {'id': 41, 'available_quantity_kg': '60.5'},
          {'id': 42, 'available_quantity_kg': '10.25'},
        ],
      );
      final remote = DioProductionSiloRemoteDataSource(_dioWith(adapter));
      final layers = await remote.fetchStockLayers(4, page: 1);
      final movements = await remote.fetchMovements(4, page: 1);

      expect(layers.items.map((item) => item['id']), [41, 42]);
      expect(layers.hasMore, isFalse);
      expect(movements.totalCount, 2);
      expect(adapter.requests.map((request) => request.path), [
        ApiConstants.productionSiloStockLayers(4),
        ApiConstants.productionSiloMovements(4),
      ]);
    });

    test(
      'bulk delivery sends both warehouse and physical silo with no image',
      () async {
        final adapter = _RecordingAdapter(
          getPayload: const {
            'count': 1,
            'next': null,
            'results': [
              {
                'id': 63,
                'source_type': 'bulk_storage_silo',
                'source_warehouse': 12,
                'source_storage_silo': 63,
                'available_quantity_kg': '500',
              },
            ],
          },
        );
        final repository = ProductionWorkflowRepositoryImpl(
          DioProductionWorkflowRemoteDataSource(_dioWith(adapter)),
          _Online(),
          const ApiErrorHandler(),
          _ConfiguredWorkflow(),
        );
        final sources = await repository.loadEligibleSources(40, 91);
        final source =
            (sources as ApiSuccess<PaginatedPage<EligibleMaterialSource>>)
                .data
                .items
                .single;
        final result = await repository.deliver(
          40,
          MaterialDeliveryDraft(
            requirementId: 91,
            siloId: 4,
            source: source,
            quantity: '150',
            unit: 'kg',
          ),
        );
        expect(result, isA<ApiSuccess<bool>>());
        expect(source.canReserve, isFalse);
        final request = adapter.requests.last;
        final body = request.data as FormData;
        expect(
          Map.fromEntries(body.fields),
          containsPair('source_warehouse', '12'),
        );
        expect(
          Map.fromEntries(body.fields),
          containsPair('source_storage_silo', '63'),
        );
        expect(body.files, isEmpty);
      },
    );

    test('package spec lookup keeps only the requested product active '
        'specs when the endpoint ignores filters', () async {
      final adapter = _RecordingAdapter(
        getPayload: const {
          'count': 4,
          'next': null,
          'results': [
            {
              'id': 31,
              'product': 1,
              'name': 'Other product bag',
              'package_weight_kg': '25',
              'is_default': true,
              'is_active': true,
            },
            {
              'id': 32,
              'product': 8,
              'name': 'Bag 50kg',
              'package_weight_kg': '50',
              'is_default': true,
              'is_active': true,
            },
            {
              'id': 33,
              'product': 8,
              'name': 'Old bag',
              'package_weight_kg': '10',
              'is_default': false,
              'is_active': false,
            },
            {
              'id': 34,
              'product': 8,
              'name': 'Bag 25kg',
              'package_weight_kg': '25',
              'is_default': false,
              'is_active': true,
            },
          ],
        },
      );
      final repository = ProductionWorkflowRepositoryImpl(
        DioProductionWorkflowRemoteDataSource(_dioWith(adapter)),
        _Online(),
        const ApiErrorHandler(),
        _ConfiguredWorkflow(),
      );

      final result = await repository.searchLookups(
        ProductionWorkflowLookupType.packageSpecs,
        productId: 8,
      );

      final specs = (result as ApiSuccess<List<ProductionLookup>>).data;
      expect(specs.map((item) => item.id), [32, 34]);
      // The receive form defaults to the first choice; it must be a
      // spec of the order's own product, otherwise the server rejects
      // receive-finished-batch with 400 validation.failed.
      expect(specs.first.metadata['product'], '8');
    });

    test('packing silo create posts code name warehouse capacity to the '
        'packing-silos collection with its idempotency key', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductionWorkflowRemoteDataSource(_dioWith(adapter));

      await remote.postPacking(null, 'create', const {
        'code': 'PK-01',
        'name': 'Packing silo 1',
        'warehouse': 7,
        'capacity_kg': '50000',
      }, 'packing-create-key');

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, ApiConstants.packingSilos);
      expect(request.data, {
        'code': 'PK-01',
        'name': 'Packing silo 1',
        'warehouse': 7,
        'capacity_kg': '50000',
      });
      expect(
        request.headers[IdempotencyInterceptor.headerName],
        'packing-create-key',
      );
    });

    test('consumption reversal uses immutable correction endpoint', () async {
      final adapter = _RecordingAdapter();
      final remote = DioProductionWorkflowRemoteDataSource(_dioWith(adapter));

      await remote.reverseConsumption(40, 18, const {
        'quantity': '100',
        'unit': 'kg',
        'reason': 'Scale correction',
      });

      final request = adapter.requests.single;
      expect(
        request.path,
        ApiConstants.productionOrderReverseConsumption(40, 18),
      );
      expect(request.method, 'POST');
      expect(request.data, containsPair('reason', 'Scale correction'));
    });
  });
}

Dio _dioWith(HttpClientAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'https://pernit.test'))
    ..httpClientAdapter = adapter
    ..interceptors.add(IdempotencyInterceptor(IdempotencyKeyFactory()));
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final Object? getPayload;
  _RecordingAdapter({this.getPayload});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add(options);
    final payload = options.method == 'GET'
        ? getPayload ?? const {'count': 0, 'next': null, 'results': []}
        : const {
            'id': 40,
            'order_no': 'PO-40',
            'product': 8,
            'formula': 15,
            'production_line': 2,
            'warehouse_finished_goods': 5,
            'planned_quantity_kg': '10000',
            'status': 'planned',
            'runtime_status': 'not_started',
            'total_delivered_kg': '0',
            'total_consumed_kg': '0',
          };
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Online implements ConnectionChecker {
  @override
  Future<bool> get hasConnection async => true;
}

class _ConfiguredWorkflow implements EnvConfig {
  @override
  bool get hasApiBaseUrl => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
