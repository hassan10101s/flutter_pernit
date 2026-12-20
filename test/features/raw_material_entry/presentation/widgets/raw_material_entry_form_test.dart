import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/raw_material_entry/domain/entities/raw_material_entry_lookup.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/widgets/raw_material_entry_form.dart';

void main() {
  testWidgets(
    'shows supplier and available quantity in one line below the '
    'purchase order detail field once selected',
    (tester) async {
      await _pumpForm(tester);
      await _selectPurchaseOrderDetail(tester);
      await tester.pumpAndSettle();

      expect(find.text('Supplier: Delta Supply • Available: 18 ton'), findsOneWidget);
    },
  );

  testWidgets(
    'quantity above the available purchase-order quantity shows an '
    'explicit exceeds message while typing',
    (tester) async {
      await _pumpForm(tester);
      await _selectPurchaseOrderDetail(tester);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(2), '20');
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Quantity exceeds the available purchase order quantity '
          '(18 ton). Enter a quantity up to the available amount.',
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextFormField).at(2), '18');
      await tester.pumpAndSettle();

      expect(find.textContaining('exceeds the available'), findsNothing);
    },
  );
}

Future<void> _pumpForm(WidgetTester tester) async {
  RawMaterialEntryDraft? submitted;
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(800, 600),
      builder: (_, _) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RawMaterialEntryForm(
              lookups: const RawMaterialEntryLookups(
                purchaseOrderDetails: [
                  LookupOption(
                    id: 22,
                    label: 'PO-1 - Yellow Corn',
                    metadata: {
                      'supplierName': 'Delta Supply',
                      'availableQuantity': '18',
                      'unitName': 'ton',
                    },
                  ),
                ],
                drivers: [LookupOption(id: 1, label: 'Hassan')],
              ),
              isSubmitting: false,
              isRefreshingLookups: false,
              onRefreshLookups: () {},
              onSubmit: (draft) => submitted = draft,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() => expect(submitted, isNull));
}

Future<void> _selectPurchaseOrderDetail(WidgetTester tester) async {
  final field = find.widgetWithText(TextField, 'Purchase order detail');
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, 'PO-1');
  await tester.pumpAndSettle();
  await tester.tap(find.text('PO-1 - Yellow Corn').last);
  await tester.pumpAndSettle();
}
