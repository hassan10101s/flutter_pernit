import 'package:flutter/material.dart';
import 'package:flutter_pernit/design_system/widgets/pernit_segmented_control.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders item badge count', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: false,
        builder: (context, child) => MaterialApp(
          home: Scaffold(
            body: PernitSegmentedControl<int>(
              value: 0,
              onChanged: (_) {},
              items: const [
                PernitSegmentedControlItem(
                  value: 0,
                  icon: Icons.pending_actions_outlined,
                  label: 'Pending',
                  badgeCount: 2,
                ),
                PernitSegmentedControlItem(
                  value: 1,
                  icon: Icons.history_rounded,
                  label: 'History',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('2'), findsOneWidget);
  });
}
