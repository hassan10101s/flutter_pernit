import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/features/raw_material_entry/data/datasources/raw_material_entry_remote_data_source.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry_lookup.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_workflow.dart';

void main() {
  test('fetches received raw materials with status filter', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.receivedRawMaterials: {
          'count': 1,
          'results': [
            {
              'id': 1,
              'raw_material': 3,
              'raw_material_name': 'Yellow Corn',
              'status': 'arrived',
              'quantity_from_supplier': '12.00',
            },
          ],
        },
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    final entries = await dataSource.fetchEntries(
      status: RawMaterialEntryStatus.arrived,
    );

    expect(adapter.requests.single.path, ApiConstants.receivedRawMaterials);
    expect(adapter.requests.single.queryParameters, {
      'ordering': '-created_at',
      'status': 'arrived',
    });
    expect(entries.single.rawMaterialName, 'Yellow Corn');
  });

  test('sends pending and date filters to received materials', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.receivedRawMaterials: const {'results': []},
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));
    final after = DateTime.utc(2026, 7, 13, 10);
    final before = DateTime.utc(2026, 7, 14, 10);

    await dataSource.fetchFilteredEntries(
      pending: true,
      createdAfter: after,
      createdBefore: before,
    );

    expect(adapter.requests.single.queryParameters, {
      'ordering': '-created_at',
      'is_qc_done': false,
      'created_at_after': after.toIso8601String(),
      'created_at_before': before.toIso8601String(),
    });
  });

  test('fetches lookup data from each autocomplete endpoint', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.rawMaterials: {
          'results': [
            {'id': 3, 'short_code': 'RM-3', 'name': 'Yellow Corn'},
          ],
        },
        ApiConstants.warehouses: {
          'results': [
            {'id': 2, 'name': 'Main Warehouse'},
          ],
        },
        ApiConstants.purchaseOrderDetails: {
          'results': [
            {
              'id': 5,
              'purchase_order': 9,
              'raw_material_name': 'Yellow Corn',
              'supplier_name': 'Delta Supply',
            },
          ],
        },
        ApiConstants.allDrivers: {
          'results': [
            {'driver_name': 'Hassan'},
          ],
        },
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    final rawMaterials = await dataSource.fetchRawMaterials(search: 'corn');
    final warehouses = await dataSource.fetchWarehouses(search: 'main');
    final details = await dataSource.fetchPurchaseOrderDetails(search: 'corn');
    final drivers = await dataSource.fetchDrivers(search: 'has');

    expect(rawMaterials.single.label, 'RM-3 - Yellow Corn');
    expect(warehouses.single.label, 'Main Warehouse');
    expect(details.single.supplierName, 'Delta Supply');
    expect(drivers.single.label, 'Hassan');
    expect(adapter.requests.map((request) => request.path), [
      ApiConstants.rawMaterials,
      ApiConstants.warehouses,
      ApiConstants.purchaseOrderDetails,
      ApiConstants.allDrivers,
    ]);
  });

  test('loads all pages of receivable purchase lines', () async {
    final path = ApiConstants.purchaseOrderDetails;
    final adapter = _RecordingAdapter(
      payloads: {
        '$path?page=1': {
          'next': 'https://pernit.test$path?page=2',
          'results': [
            {'id': 1, 'available': '0'},
          ],
        },
        '$path?page=2': {
          'next': null,
          'results': [
            {'id': 16, 'available': '590', 'raw_material_name': 'New material'},
          ],
        },
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    final details = await dataSource.fetchPurchaseOrderDetails();

    expect(details.single.id, 16);
    expect(details.single.availableQuantity, '590');
    expect(adapter.requests.map((request) => request.queryParameters['page']), [
      1,
      2,
    ]);
    expect(
      adapter.requests.first.queryParameters['available_for_receiving'],
      true,
    );
  });

  test('fetches storage silos for the selected warehouse', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.rawMaterialStorageSilos: {
          'results': [
            {
              'id': 12,
              'code': 'S-12',
              'name': 'Bulk silo',
              'warehouse': 4,
              'warehouse_name': 'Raw warehouse',
            },
          ],
        },
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    final silos = await dataSource.fetchStorageSilos(warehouseId: 4);

    expect(adapter.requests.single.path, ApiConstants.rawMaterialStorageSilos);
    expect(adapter.requests.single.queryParameters, {
      'ordering': 'name',
      'page': 1,
      'warehouse': 4,
    });
    expect(silos.single.id, 12);
    expect(silos.single.label, 'S-12 - Bulk silo');
    expect(silos.single.metadata['warehouseId'], '4');

    final allSilos = await dataSource.fetchStorageSilos();

    expect(adapter.requests.last.queryParameters, {
      'ordering': 'name',
      'page': 1,
    });
    expect(allSilos.single.subtitle, 'Raw warehouse');
    expect(allSilos.single.metadata['warehouseId'], '4');
  });

  test(
    'posts raw material entry draft to received raw materials endpoint',
    () async {
      final adapter = _RecordingAdapter(
        payloads: {
          ApiConstants.receivedRawMaterials: {
            'id': 44,
            'raw_material': 3,
            'raw_material_name': 'Yellow Corn',
            'quantity_from_supplier': '14.00',
            'status': 'arrived',
          },
        },
      );
      final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

      final entry = await dataSource.createEntry(
        const RawMaterialEntryDraft(
          purchaseOrderDetailId: 22,
          quantityFromSupplier: 14,
          vehicleNo: 'TRK-8',
          driverName: 'Hassan',
        ),
      );

      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.first.path, ApiConstants.receivedRawMaterials);
      expect(adapter.requests.first.method, 'POST');
      expect(adapter.requests.first.data, {
        'purchase_order_line': 22,
        'quantity_from_supplier': '14.0',
        'vehicle_no': 'TRK-8',
        'driver_name': 'Hassan',
        'handling_mode': 'packaged',
      });
      expect(
        adapter.requests.first.extra[IdempotencyInterceptor.requiredExtraKey],
        isTrue,
      );
      expect(entry.id, 44);
    },
  );

  test('sends a UUID idempotency key for raw material storage', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.receivedRawMaterialAction(8, 'record-storage'): const {},
      },
    );
    final dio = _dioWith(adapter)
      ..interceptors.add(IdempotencyInterceptor(IdempotencyKeyFactory()));
    final dataSource = DioRawMaterialEntryRemoteDataSource(dio);

    await dataSource.recordStorage(
      const RawMaterialStorageDraft(
        batchId: 8,
        warehouseId: 4,
        supplierLotNo: 'LOT-8',
      ),
    );

    final request = adapter.requests.single;
    expect(
      request.path,
      ApiConstants.receivedRawMaterialAction(8, 'record-storage'),
    );
    expect(
      request.headers[IdempotencyInterceptor.headerName],
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
  });

  test('includes selected storage silo in receipt storage request', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.receivedRawMaterialAction(8, 'record-storage'): const {},
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    await dataSource.recordStorage(
      const RawMaterialStorageDraft(
        batchId: 8,
        warehouseId: 4,
        storageSiloId: 12,
        supplierLotNo: 'LOT-8',
      ),
    );

    expect(adapter.requests.single.data, {
      'warehouse': 4,
      'storage_silo': 12,
      'supplier_lot_no': 'LOT-8',
    });
  });

  test(
    'loads paginated quality workflow entries with server filters',
    () async {
      final adapter = _RecordingAdapter(
        payloads: {
          ApiConstants.receivedRawMaterials: {
            'count': 2,
            'next': 'https://pernit.test/page=2',
            'results': [
              {
                'id': 8,
                'raw_material_name': 'Corn',
                'quantity_from_supplier': '10',
                'status': 'approved',
              },
            ],
          },
        },
      );
      final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

      final page = await dataSource.fetchWorkflowEntries(
        status: RawMaterialEntryStatus.approved,
        isInStock: false,
        page: 1,
      );

      expect(adapter.requests.single.queryParameters, {
        'ordering': '-updated_at',
        'page': 1,
        'status': 'approved',
        'is_in_stock': false,
      });
      expect(page.totalCount, 2);
      expect(page.hasNextPage, isTrue);
      expect(page.entries.single.id, 8);
    },
  );

  test('creates a sample and loads the combined analysis workspace', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.rawMaterialLabSamples: {
          'id': 15,
          'received_raw_material': 8,
          'sample_no': 'SMPL-8',
          'status': 'pending',
        },
        ApiConstants.rawMaterialAnalysisWorkspace(15): _workspacePayload,
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    final sample = await dataSource.takeSample(8);
    final workspace = await dataSource.fetchAnalysisWorkspace(sample.id);

    expect(adapter.requests.first.method, 'POST');
    expect(adapter.requests.first.data, {'received_raw_material': 8});
    expect(workspace.chemicalParameters.single.name, 'Moisture');
    expect(workspace.physicalParameters.single.name, 'Color');
    expect(workspace.sops.single.documentNumber, 'SOP-1');
  });

  test('submits chemical and physical results in one request', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.rawMaterialAnalysisWorkspace(15): {
          ..._workspacePayload,
          'is_complete': true,
        },
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));

    final workspace = await dataSource.submitAnalysis(
      15,
      const RawMaterialAnalysisSubmission(
        chemicalResults: [
          ChemicalAnalysisResultDraft(parameterId: 2, value: 11.5),
        ],
        physicalResults: [
          PhysicalAnalysisResultDraft(parameterId: 4, value: 'Golden'),
        ],
      ),
    );

    expect(adapter.requests.single.data, {
      'chemical_results': [
        {'parameter': 2, 'value': 11.5},
      ],
      'physical_results': [
        {'physical_parameter': 4, 'value': 'Golden'},
      ],
    });
    expect(workspace.isComplete, isTrue);
  });

  test('posts accepted receiving steps with idempotency', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.receivedRawMaterialAction(8, 'create-quality-check'):
            const {},
        '${ApiConstants.receivedRawMaterials}8/': const {
          'id': 8,
          'entered_unit': 'ton',
        },
        ApiConstants.receivedRawMaterialAction(8, 'record-weight'): const {},
        ApiConstants.receivedRawMaterialAction(8, 'record-storage'): const {},
        ApiConstants.receivedRawMaterialAction(8, 'release-vehicle'): const {},
        '${ApiConstants.receivedRawMaterials}8/workflow/': const {
          'status': 'approved',
          'receiving_duration_seconds': null,
          'steps': {
            'basic_information': {
              'completed': true,
              'at': '2026-07-14T08:00:00Z',
              'actor_id': 4,
            },
            'sample': {
              'completed': true,
              'at': '2026-07-14T08:10:00Z',
              'actor_id': 5,
            },
            'laboratory_tests': {
              'completed': true,
              'at': '2026-07-14T09:00:00Z',
              'actor_id': 5,
            },
            'quality_acceptance': {
              'completed': true,
              'at': '2026-07-14T09:05:00Z',
              'actor_id': 6,
            },
            'storage': {
              'completed': true,
              'at': '2026-07-14T09:10:00Z',
              'actor_id': 7,
            },
            'weight': {
              'completed': true,
              'at': '2026-07-14T09:20:00Z',
              'actor_id': 7,
            },
            'vehicle_release': {
              'completed': false,
              'at': null,
              'actor_id': null,
            },
          },
          'available_actions': [
            {
              'code': 'release_vehicle',
              'method': 'POST',
              'url': '/v1/erp/received-raw-materials/8/release-vehicle/',
              'allowed': true,
              'required_permission':
                  'erpsystem.release_vehicle_receivedrawmaterial',
              'blockers': [],
            },
          ],
        },
      },
    );
    final dataSource = DioRawMaterialEntryRemoteDataSource(_dioWith(adapter));
    final tempDirectory = await Directory.systemTemp.createTemp(
      'pernit-scale-test',
    );
    final image = File('${tempDirectory.path}/scale.jpg');
    await image.writeAsBytes([1, 2, 3]);

    try {
      await dataSource.submitQualityDecision(
        batchId: 8,
        decision: RawMaterialQualityDecision.accepted,
        comments: 'All results reviewed',
      );
      await dataSource.recordStorage(
        const RawMaterialStorageDraft(
          batchId: 8,
          warehouseId: 4,
          supplierLotNo: 'LOT-8',
        ),
      );
      await dataSource.recordActualWeight(
        batchId: 8,
        measuredQuantity: 9.75,
        measuredImagePath: image.path,
      );
      await dataSource.releaseVehicle(batchId: 8);
      final workflow = await dataSource.fetchReceivingWorkflow(8);

      expect(adapter.requests.first.data, {
        'status': 'accepted',
        'comments': 'All results reviewed',
      });
      expect(
        adapter.requests.first.path,
        '/v1/erp/received-raw-materials/8/create-quality-check/',
      );
      expect(
        adapter.requests.first.extra[IdempotencyInterceptor.requiredExtraKey],
        isTrue,
      );
      final storageRequest = adapter.requests[1];
      expect(storageRequest.data, {'warehouse': 4, 'supplier_lot_no': 'LOT-8'});
      expect(
        storageRequest.extra[IdempotencyInterceptor.requiredExtraKey],
        isTrue,
      );
      final weightRequest = adapter.requests[3];
      final form = weightRequest.data as FormData;
      expect(Map<String, String>.fromEntries(form.fields), {
        'quantity': '9.75',
        'unit': 'ton',
      });
      expect(form.files.single.key, 'measured_image');
      expect(
        weightRequest.extra[IdempotencyInterceptor.requiredExtraKey],
        isTrue,
      );
      final releaseRequest = adapter.requests[4];
      expect(releaseRequest.data, isNull);
      expect(
        releaseRequest.extra[IdempotencyInterceptor.requiredExtraKey],
        isTrue,
      );
      expect(workflow.toEntity().allows('release_vehicle'), isTrue);
      expect(workflow.toEntity().nextIncompleteStep, 'vehicle_release');
      expect(workflow.toEntity().step('storage')?.actorId, 7);
    } finally {
      await tempDirectory.delete(recursive: true);
    }
  });
}

const _workspacePayload = {
  'sample': {'id': 15, 'sample_no': 'SMPL-8', 'status': 'pending'},
  'batch': {
    'id': 8,
    'status': 'lab_pending',
    'raw_material_id': 1,
    'raw_material_name': 'Corn',
    'supplier_weight': '10',
    'unit': 'Ton',
    'warehouse_name': 'Main',
  },
  'chemical_parameters': [
    {
      'id': 2,
      'name': 'Moisture',
      'unit': '%',
      'normal_min': '10',
      'normal_max': '13',
      'rejected_min': '8',
      'rejected_max': '15',
      'value': null,
      'sop': null,
      'sop_name': null,
      'sop_document_number': null,
      'is_within_range': null,
    },
  ],
  'physical_parameters': [
    {
      'id': 4,
      'name': 'Color',
      'reference': 'Golden',
      'rejected_reference': 'Dark',
      'value': null,
    },
  ],
  'sops': [
    {
      'id': 3,
      'title': 'Moisture method',
      'document_number': 'SOP-1',
      'reference_method': 'Oven',
    },
  ],
  'is_complete': false,
};

Dio _dioWith(HttpClientAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'https://pernit.test'))
    ..httpClientAdapter = adapter;
}

class _RecordingAdapter implements HttpClientAdapter {
  final Map<String, Object?> payloads;
  final requests = <RequestOptions>[];

  _RecordingAdapter({required this.payloads});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(
        payloads['${options.path}?page=${options.queryParameters['page']}'] ??
            payloads[options.path] ??
            const {},
      ),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
