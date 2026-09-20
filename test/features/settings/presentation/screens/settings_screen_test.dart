import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/settings/presentation/screens/settings_screen.dart';

void main() {
  tearDown(() async {
    await sl.reset();
  });

  testWidgets(
    'settings units exposes missing API configuration instead of example data',
    (tester) async {
      configureDependencies();

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: false,
          builder: (context, child) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const Scaffold(
              body: SingleChildScrollView(child: SettingsScreen()),
            ),
          ),
        ),
      );

      expect(find.text('Core setup'), findsOneWidget);
      expect(find.text('Units'), findsWidgets);

      await tester.tap(find.text('Units').last);
      await tester.pumpAndSettle();

      expect(find.text('Current records'), findsOneWidget);
      expect(
        find.text('The API URL is not configured for this build.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('KG'), findsNothing);
    },
  );
}
