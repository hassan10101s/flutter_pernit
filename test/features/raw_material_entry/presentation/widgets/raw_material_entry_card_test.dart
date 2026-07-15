import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/widgets/raw_material_entry_card.dart';

void main() {
  testWidgets('shows strict accepted receiving stages', (tester) async {
    await tester.pumpWidget(_app(_entry));
    await tester.pumpAndSettle();

    expect(find.text('RECORD WAREHOUSE AND LOT'), findsOneWidget);
    expect(find.text('Accepted — awaiting storage data'), findsOneWidget);
    expect(find.text('INVENTORY'), findsOneWidget);
    expect(find.text('RELEASE VEHICLE'), findsOneWidget);
    expect(find.text('Pending'), findsWidgets);

    await tester.pumpWidget(
      _app(
        _entry.copyWith(
          isInStock: true,
          measuredQuantity: 18,
          measuredAt: DateTime.utc(2026, 7, 14, 9),
          warehouseEnteredAt: DateTime.utc(2026, 7, 14, 8),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Received into inventory'), findsOneWidget);
    expect(find.text('Awaiting vehicle release'), findsOneWidget);
  });
}

Widget _app(RawMaterialEntry entry) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(body: RawMaterialEntryCard(entry: entry)),
  );
}

const _entry = RawMaterialEntry(
  id: 41,
  rawMaterialId: 3,
  purchaseOrderDetailId: 22,
  warehouseId: 4,
  rawMaterialName: 'Yellow Corn',
  supplierName: 'Delta Supply',
  quantityFromSupplier: 18,
  unitName: 'ton',
  warehouseName: 'Main Warehouse',
  status: RawMaterialEntryStatus.approved,
  isSampled: true,
  isLabDone: true,
  isQcDone: true,
  isInStock: false,
  acceptedQuantity: 18,
  rejectedQuantity: 0,
  availableQuantity: 18,
  measuredQuantity: null,
  vehicleNo: 'TRK-8',
  driverName: 'Hassan',
  lotNo: 'LOT-1',
  expiryDate: null,
  createdAt: null,
);

extension on RawMaterialEntry {
  RawMaterialEntry copyWith({
    bool? isInStock,
    double? measuredQuantity,
    DateTime? measuredAt,
    DateTime? warehouseEnteredAt,
  }) {
    return RawMaterialEntry(
      id: id,
      rawMaterialId: rawMaterialId,
      purchaseOrderDetailId: purchaseOrderDetailId,
      warehouseId: warehouseId,
      rawMaterialName: rawMaterialName,
      supplierName: supplierName,
      quantityFromSupplier: quantityFromSupplier,
      unitName: unitName,
      warehouseName: warehouseName,
      status: status,
      isSampled: isSampled,
      isLabDone: isLabDone,
      isQcDone: isQcDone,
      isInStock: isInStock ?? this.isInStock,
      acceptedQuantity: acceptedQuantity,
      rejectedQuantity: rejectedQuantity,
      availableQuantity: availableQuantity,
      measuredQuantity: measuredQuantity ?? this.measuredQuantity,
      vehicleNo: vehicleNo,
      driverName: driverName,
      lotNo: lotNo,
      expiryDate: expiryDate,
      createdAt: createdAt,
      measuredAt: measuredAt ?? this.measuredAt,
      warehouseEnteredAt: warehouseEnteredAt ?? this.warehouseEnteredAt,
    );
  }
}
