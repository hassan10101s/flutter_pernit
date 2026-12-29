import 'package:flutter/material.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/catalog/domain/catalog_domain.dart';
import 'package:flutter_pernit/features/catalog/presentation/bloc/catalog_cubits.dart';
import 'package:flutter_pernit/features/catalog/presentation/screens/catalog_screens.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Load implements LoadFormulasUseCase {
  final searches = <String?>[];
  @override
  Future<ApiResult<CatalogPage<Formula>>> call(FormulaQuery query) async {
    searches.add(query.search);
    return const ApiSuccess(
      CatalogPage<Formula>(items: [], count: 0, page: 1, hasMore: false),
    );
  }
}

void main() {
  for (final width in [320.0, 600.0]) {
    testWidgets('Formula search and filter remain usable at width $width', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(Size(width, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final load = _Load();
      sl.registerFactory<FormulaListCubit>(() => FormulaListCubit(load));
      addTearDown(() => sl.reset());
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, child) => const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('ar'),
            home: FormulaListScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(DropdownButton<String?>), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'ذرة');
      await tester.pump(const Duration(milliseconds: 410));
      expect(load.searches.last, 'ذرة');
      await tester.tap(find.byIcon(Icons.clear_rounded));
      await tester.pumpAndSettle();
      expect(load.searches.last, '');
      expect(tester.takeException(), isNull);
    });
  }
}
