import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/features/raw_material_entry/data/models/raw_material_entry_lookup_model.dart';
import 'package:flutter_pernit/features/raw_material_entry/data/models/raw_material_entry_model.dart';
import 'package:flutter_pernit/features/raw_material_entry/data/models/raw_material_workflow_model.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry.dart';

void main() {
  test('maps received raw material json to entry entity', () {
    final model = RawMaterialEntryModel.fromJson(const {
      'id': 7,
      'raw_material': 3,
      'raw_material_name': 'Yellow Corn',
      'purchase_order': 12,
      'supplier_name': 'Delta Supply',
      'quantity_from_supplier': '20.50',
      'unit_name': 'ton',
      'supplier_lot_no': 'SUP-LOT-1',
      'measured_quantity_kg': '29850.000',
      'measured_image': '/media/weights/receipt.webp',
      'vehicle_arrived_at': '2026-07-14T08:00:00Z',
      'received_by': 4,
      'received_by_name': 'Receiver One',
      'storage_recorded_by': 7,
      'storage_recorded_by_name': 'Storage Keeper',
      'measured_by': 7,
      'measured_by_name': 'Weigher',
      'vehicle_released_by': 8,
      'vehicle_released_by_name': 'Gate Keeper',
      'receiving_duration_seconds': 5400,
      'warehouse': 5,
      'warehouse_name': 'Main Warehouse',
      'storage_silo': 11,
      'storage_silo_detail': {'id': 11, 'name': 'Silo A'},
      'status': 'qc_pending',
      'is_sampled': true,
      'is_lab_done': true,
      'is_qc_done': false,
      'is_in_stock': false,
      'accepted_quantity': '10.00',
      'rejected_quantity': '1.50',
      'available_quantity': '8.00',
      'measured_quantity': '19.50',
      'vehicle_no': 'TRK-1',
      'driver_name': 'Hassan',
      'lot_no': 'LOT-9',
      'expiry_date': '2026-10-12',
      'created_at': '2026-06-01T08:30:00Z',
    });

    final entry = model.toEntity();

    expect(entry.id, 7);
    expect(entry.rawMaterialId, 3);
    expect(entry.purchaseOrderDetailId, 12);
    expect(entry.rawMaterialName, 'Yellow Corn');
    expect(entry.lotNo, 'SUP-LOT-1');
    expect(entry.measuredQuantityKg, 29850);
    expect(entry.measuredImage, '/media/weights/receipt.webp');
    expect(entry.vehicleArrivedAt, DateTime.parse('2026-07-14T08:00:00Z'));
    expect(entry.vehicleReleasedById, 8);
    expect(entry.receivedByName, 'Receiver One');
    expect(entry.storageRecordedByName, 'Storage Keeper');
    expect(entry.measuredByName, 'Weigher');
    expect(entry.vehicleReleasedByName, 'Gate Keeper');
    expect(entry.receivingDurationSeconds, 5400);
    expect(entry.status, RawMaterialEntryStatus.qcPending);
    expect(entry.quantityFromSupplier, 20.5);
    expect(entry.acceptedQuantity, 10);
    expect(entry.expiryDate, DateTime(2026, 10, 12));
    expect(entry.warehouseId, 5);
    expect(entry.storageSiloId, 11);
    expect(entry.storageSiloName, 'Silo A');
  });

  test('maps sample and decision history using API timestamps', () {
    final model = RawMaterialEntryModel.fromJson(const {
      'id': 7,
      'metadata': {
        'sampling_history': [
          {
            'id': 1,
            'taken_by': 9,
            'taken_by_name': 'Sampled By',
            'created_at': '2026-07-14T08:00:00Z',
            'sample_no': 'S-1',
          },
        ],
        'qc_history': [
          {
            'qc_id': 2,
            'checked_by_name': 'Quality Reviewer',
            'status': 'rejected',
            'checked_at': '2026-07-14T10:00:00Z',
          },
        ],
      },
    });

    final metadata = model.toEntity().metadata!;

    expect(metadata.samplingHistory.single.takenBy, 'Sampled By');
    expect(metadata.samplingHistory.single.takenById, 9);
    expect(
      metadata.samplingHistory.single.takenAt,
      DateTime.parse('2026-07-14T08:00:00Z'),
    );
    expect(metadata.qcHistory.single.checkedByName, 'Quality Reviewer');
    expect(metadata.qcHistory.single.qcStatus, 'rejected');
    expect(
      metadata.qcHistory.single.timestamp,
      DateTime.parse('2026-07-14T10:00:00Z'),
    );
  });

  test('does not display legacy sampling username without full-name field', () {
    final model = RawMaterialEntryModel.fromJson(const {
      'id': 7,
      'metadata': {
        'sampling_history': [
          {
            'id': 1,
            'taken_by': 'legacy_username',
            'created_at': '2026-07-14T08:00:00Z',
            'sample_no': 'S-1',
          },
        ],
      },
    });

    final sample = model.toEntity().metadata!.samplingHistory.single;

    expect(sample.takenBy, '-');
    expect(sample.takenById, isNull);
  });

  test(
    'maps raw sample actor id and full name without using legacy username',
    () {
      final sample = RawMaterialSampleModel.fromJson(const {
        'id': 5,
        'received_raw_material': 7,
        'sampled_by': 14,
        'sampled_by_name': 'Amina Hassan',
        'taken_by': 'legacy_username',
        'sample_no': 'S-5',
        'status': 'pending',
        'created_at': '2026-07-14T08:00:00Z',
      });

      expect(sample.takenById, 14);
      expect(sample.takenByName, 'Amina Hassan');
    },
  );

  test('maps purchase order detail lookup with supplier and availability', () {
    final option = LookupOptionModel.purchaseOrderDetail(const {
      'id': 22,
      'purchase_order': 8,
      'supplier_name': 'Delta Supply',
      'raw_material': 3,
      'raw_material_name': 'Yellow Corn',
      'available': '18.00',
      'unit_name': 'ton',
    });

    expect(option.id, 22);
    expect(option.label, '8 - Yellow Corn');
    expect(option.supplierName, 'Delta Supply');
    expect(option.rawMaterialName, 'Yellow Corn');
    expect(option.unitName, 'ton');
    expect(option.availableQuantity, '18.00');
  });
}
