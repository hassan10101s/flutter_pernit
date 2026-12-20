import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/data/models/workflow_info_model.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/design_system/tokens/pernit_colors.dart';
import 'package:flutter_pernit/design_system/status_indicators/pernit_status_badge.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_workflow.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/widgets/raw_material_entry_card.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/widgets/raw_material_workflow_card.dart';

void main() {
  testWidgets(
    'inventory milestones show real names and abbreviate long names',
    (tester) async {
      const longName = 'Amir Nakamura Bartholomew';
      final workflow = WorkflowInfoModel.fromJson({
        'steps': {
          'basic_information': {
            'completed': true,
            'actor_id': 42,
            'actor_name': longName,
          },
          'sample': {'completed': true, 'actor_id': 43, 'actor_name': 'Aya'},
          'laboratory_tests': {'completed': true, 'actor_id': 44},
        },
      }).toEntity();

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(800, 600),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: RawMaterialWorkflowCard(
                entry: _entry,
                statusLabel: 'Accepted',
                statusTone: PernitStatusBadgeTone.success,
                workflow: workflow,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Amir N…'), findsOneWidget);
      expect(find.byTooltip(longName), findsOneWidget);
      expect(find.text('Aya'), findsOneWidget);
      expect(find.text('User'), findsNothing);
    },
  );

  testWidgets('shows strict accepted receiving stages', (tester) async {
    await tester.pumpWidget(_app(_entry));
    await tester.pumpAndSettle();

    expect(find.text('RECORD STORAGE'), findsOneWidget);
    expect(find.text('Accepted — awaiting storage data'), findsOneWidget);
    expect(find.text('INVENTORY'), findsOneWidget);
    expect(find.text('VEHICLE EXIT'), findsOneWidget);
    expect(find.text('RELEASE VEHICLE'), findsNothing);
    expect(find.text('Completed'), findsNWidgets(2));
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
    expect(find.text('Awaiting vehicle exit'), findsOneWidget);
  });

  testWidgets('rejected entry marks every progress circle red', (tester) async {
    await tester.pumpWidget(
      _app(_entry.copyWith(status: RawMaterialEntryStatus.rejected)),
    );
    await tester.pumpAndSettle();

    final circles = tester.widgetList<Container>(find.byType(Container)).where((
      container,
    ) {
      final decoration = container.decoration;
      return decoration is BoxDecoration &&
          decoration.shape == BoxShape.circle &&
          container.constraints?.maxWidth == 40;
    }).toList();

    expect(circles, hasLength(7));
    for (final circle in circles) {
      expect((circle.decoration! as BoxDecoration).color, PernitColors.danger);
    }
    expect(find.text('Pending'), findsNothing);
  });

  testWidgets('shows a generic user label without exposing the user id', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_entry.copyWith(receivedById: 42)));
    await tester.pumpAndSettle();

    expect(find.text('User'), findsWidgets);
    expect(find.text('User #42'), findsNothing);
  });

  testWidgets('shows sampler and decision names with their timestamps', (
    tester,
  ) async {
    final sampleTime = DateTime.utc(2026, 7, 14, 8);
    final decisionTime = DateTime.utc(2026, 7, 14, 10);
    final entry = _entry.copyWith(
      status: RawMaterialEntryStatus.rejected,
      metadata: EntryMetadata(
        samplingHistory: [
          SamplingRecord(
            id: 1,
            takenBy: 'Sam Rivera',
            takenAt: sampleTime,
            sampleNo: 'S-1',
          ),
        ],
        qcHistory: [
          QcRecord(
            qcId: 1,
            checkedByName: 'QA Reviewer',
            qcStatus: 'rejected',
            timestamp: decisionTime,
          ),
        ],
      ),
    );
    await tester.pumpWidget(_app(entry));
    await tester.pumpAndSettle();

    expect(find.textContaining('By: Sam Rivera'), findsOneWidget);
    expect(find.textContaining('Rejected - By: QA Reviewer'), findsOneWidget);
    // Usernames also appear below the step circles, like the
    // receiving card in the raw-material warehouse.
    expect(find.text('Sam Rivera'), findsOneWidget);
    expect(find.text('QA Reviewer'), findsOneWidget);
    expect(find.text(_stepDateTime(sampleTime)), findsOneWidget);
    expect(find.text(_stepDateTime(decisionTime)), findsOneWidget);
  });

  testWidgets(
    'shows the receiving person name and arrival date below the circle',
    (tester) async {
      final arrivedAt = DateTime.utc(2026, 7, 14, 8, 30);
      final entry = _entry.copyWith(
        receivedById: 42,
        receivedByName: 'Mona Adel',
        createdAt: arrivedAt,
      );
      await tester.pumpWidget(_app(entry));
      await tester.pumpAndSettle();

      expect(find.text('Mona Adel'), findsOneWidget);
      expect(find.text(_stepDateTime(arrivedAt)), findsOneWidget);
    },
  );
}

String _stepDateTime(DateTime date) {
  final local = date.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')} '
      '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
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
    RawMaterialEntryStatus? status,
    int? receivedById,
    String? receivedByName,
    bool? isInStock,
    double? measuredQuantity,
    DateTime? measuredAt,
    DateTime? warehouseEnteredAt,
    DateTime? createdAt,
    EntryMetadata? metadata,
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
      status: status ?? this.status,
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
      createdAt: createdAt ?? this.createdAt,
      receivedById: receivedById ?? this.receivedById,
      receivedByName: receivedByName ?? this.receivedByName,
      measuredAt: measuredAt ?? this.measuredAt,
      warehouseEnteredAt: warehouseEnteredAt ?? this.warehouseEnteredAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
