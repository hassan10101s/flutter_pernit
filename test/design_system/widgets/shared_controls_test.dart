import 'package:flutter/material.dart';
import 'package:flutter_pernit/design_system/forms/pernit_search_field.dart';
import 'package:flutter_pernit/design_system/widgets/pernit_bottom_segmented_bar.dart';
import 'package:flutter_pernit/design_system/widgets/pernit_segmented_control.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'clear cancels delayed search and appears without a parent rebuild',
    (tester) async {
      final queries = <String>[];
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PernitSearchField(
              controller: controller,
              padding: EdgeInsets.zero,
              onSearch: queries.add,
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.clear_rounded), findsNothing);
      await tester.enterText(find.byType(TextField), 'قمح');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.clear_rounded));
      await tester.pump(const Duration(seconds: 1));
      expect(queries, ['']);
      expect(find.byIcon(Icons.clear_rounded), findsNothing);
      await tester.enterText(find.byType(TextField), 'test');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(queries, ['']);
      expect(controller.text, 'test');
    },
  );

  for (final rtl in [true, false]) {
    testWidgets('compact controls, disabled actions and badges rtl=$rtl', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final taps = <int>[];
      final labels = rtl
          ? ['الإنتاج', 'المحجوز', 'الفروقات']
          : ['Production', 'On hold', 'Differences'];
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, child) => MaterialApp(
            home: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Scaffold(
                body: PernitSegmentedControl<int>(
                  value: 0,
                  onChanged: taps.add,
                  items: [
                    for (var i = 0; i < 3; i++)
                      PernitSegmentedControlItem(
                        value: i,
                        icon: Icons.inventory,
                        label: labels[i],
                        enabled: i != 1,
                      ),
                  ],
                ),
                bottomNavigationBar: PernitBottomSegmentedBar(
                  selectedIndex: 0,
                  onSelected: taps.add,
                  items: [
                    for (var i = 0; i < 3; i++)
                      PernitBottomSegmentedBarItem(
                        icon: Icons.inventory,
                        label: labels[i],
                        enabled: i != 1,
                        badgeCount: i == 2 ? 12 : 0,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('12'), findsOneWidget);
      for (final index in [1, 2]) {
        await tester.tap(find.text(labels[index]).first);
        await tester.tap(find.text(labels[index]).last);
      }
      expect(taps, [2, 2]);
    });
  }
}
