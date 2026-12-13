import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/domain/entities/workflow_info.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/design_system/status_indicators/pernit_status_badge.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/widgets/raw_material_workflow_card.dart';

void main() {
  testWidgets('uses entry icons and shows the awaiting weight status', (
    tester,
  ) async {
    String? tappedStep;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: false,
        builder: (context, child) => MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: RawMaterialWorkflowCard(
                entry: _entry,
                statusLabel: 'بانتظار الوزن',
                statusTone: PernitStatusBadgeTone.pending,
                workflow: _workflow,
                tappableStepCodes: const {'laboratory_tests'},
                onStepTap: (stepCode) => tappedStep = stepCode,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.local_shipping_outlined), findsWidgets);
    expect(find.byIcon(Icons.science_outlined), findsOneWidget);
    expect(find.byIcon(Icons.biotech_outlined), findsOneWidget);
    expect(find.byIcon(Icons.gavel_outlined), findsOneWidget);
    expect(find.byIcon(Icons.scale_outlined), findsWidgets);
    expect(find.text('بانتظار وزن الميزان'), findsOneWidget);
    expect(find.text('المعمل'), findsOneWidget);
    expect(find.text('سلمى'), findsOneWidget);
    expect(find.text('المستخدم'), findsNothing);
    expect(find.textContaining('#42'), findsNothing);

    await tester.tap(find.byIcon(Icons.science_outlined));
    expect(tappedStep, isNull);
    await tester.tap(find.byIcon(Icons.biotech_outlined));
    expect(tappedStep, 'laboratory_tests');
  });
}

const _entry = RawMaterialEntry(
  id: 8,
  rawMaterialId: 1,
  purchaseOrderDetailId: 2,
  warehouseId: 3,
  rawMaterialName: 'ذرة',
  supplierName: 'مورد',
  quantityFromSupplier: 10,
  unitName: 'طن',
  warehouseName: 'المخزن الرئيسي',
  status: RawMaterialEntryStatus.approved,
  isSampled: true,
  isLabDone: true,
  isQcDone: true,
  isInStock: false,
  acceptedQuantity: 10,
  rejectedQuantity: 0,
  availableQuantity: 10,
  measuredQuantity: null,
  vehicleNo: 'TRK-1',
  driverName: 'سائق',
  lotNo: 'LOT-1',
  expiryDate: null,
  createdAt: null,
);

final _workflow = WorkflowInfo(
  status: 'approved',
  progressPercent: '70',
  steps: {
    'basic_information': WorkflowStep(
      completed: true,
      actorId: 42,
      actorName: 'سلمى',
      at: DateTime.utc(2026, 12, 8, 8),
    ),
    'sample': WorkflowStep(completed: true),
    'laboratory_tests': WorkflowStep(completed: true),
    'quality_acceptance': WorkflowStep(completed: true),
    'storage': WorkflowStep(completed: true),
    'weight': WorkflowStep(completed: false),
    'vehicle_release': WorkflowStep(completed: false),
  },
  availableActions: [],
  blockers: [],
);
