import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/design_system/forms/pernit_lookup_autocomplete_field.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  testWidgets('updates visible text when selected item changes externally', (
    tester,
  ) async {
    PernitLookupItem<int>? selected;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: false,
        builder: (context, child) => MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              return Scaffold(
                body: Column(
                  children: [
                    PernitLookupAutocompleteField<int>(
                      fetchItems: (_) async => const [],
                      selectedItem: selected,
                      onSelected: (item) => selected = item,
                      onCleared: () => selected = null,
                      labelText: 'Product',
                      hintText: 'Search product',
                      emptyText: 'No results',
                      errorText: 'Error',
                      loadingText: 'Loading',
                      retryText: 'Retry',
                    ),
                    TextButton(
                      onPressed: () => setState(
                        () => selected = const PernitLookupItem<int>(
                          value: 7,
                          label: 'Finished Feed 46%',
                        ),
                      ),
                      child: const Text('Load edit value'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Finished Feed 46%'), findsNothing);

    await tester.tap(find.text('Load edit value'));
    await tester.pump();

    expect(find.text('Finished Feed 46%'), findsOneWidget);
  });
}
