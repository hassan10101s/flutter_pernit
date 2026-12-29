import 'dart:typed_data';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_pernit/features/orders/presentation/widgets/dispatch_steps.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/orders/domain/entities/sales_order_detail.dart';
import 'package:flutter_pernit/features/orders/presentation/screens/loading_screen.dart';

void main() {
  testWidgets(
    'dispatch validates localized amounts, retries safely and refreshes the line',
    (tester) async {
      final dio = Dio();
      final keys = <String>[];
      String status = 'draft';
      sl.registerSingleton<Dio>(dio);
      addTearDown(() => sl.unregister<Dio>());
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (r, h) {
            dynamic data;
            if (r.method == 'POST') {
              keys.add(r.extra[IdempotencyInterceptor.valueExtraKey] as String);
              if (keys.length == 1) {
                h.reject(
                  DioException(
                    requestOptions: r,
                    type: DioExceptionType.connectionError,
                  ),
                );
                return;
              }
              if (status == 'draft') {
                expect(r.data['quantity_tons'], '0.05');
                status = 'allocated';
                data = [];
              } else {
                final form = r.data as FormData;
                expect(
                  Map.fromEntries(form.fields)['actual_scale_weight_kg'],
                  '50',
                );
                expect(form.files.single.key, 'weighbridge_image');
                status = 'weighed';
                data = {'id': 4};
              }
            } else if (r.path.contains('sales-order-details')) {
              data = {
                'product': 3,
                'sales_order': 2,
                'remaining_quantity': status == 'completed' ? 0 : '0.05',
                'quantity': '0.05',
              };
            } else if (r.path.contains('sales-orders')) {
              data = {'warehouse_source': 1, 'status': 'partial'};
            } else if (r.path.contains('product-package-specs')) {
              data = [
                {'product': 3, 'id': 5, 'name': 'Bag', 'package_weight_kg': 25},
              ];
            } else {
              data = [
                {
                  'sales_order_detail': 1,
                  'id': 4,
                  'receipt_no': 'R',
                  'status': status,
                  'expected_weight_kg': 50,
                  if (status == 'weighed' || status == 'completed')
                    'actual_scale_weight_kg': 50,
                },
              ];
            }
            h.resolve(
              Response<dynamic>(requestOptions: r, data: data, statusCode: 200),
            );
          },
        ),
      );
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, child) => const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('en'),
            home: LoadingScreen(
              detail: SalesOrderDetail(
                id: 1,
                salesOrderId: 2,
                productId: 3,
                productName: 'P',
                quantity: '1',
                loadedQuantity: '0',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Bag').last);
      await tester.pumpAndSettle();
      for (final v in ['0', '-1', '0.03', '0.075', '1..2']) {
        await tester.enterText(find.byKey(const ValueKey('tons')), v);
        await tester.pump();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
      }
      await tester.enterText(find.byKey(const ValueKey('tons')), '٠٫٠٥');
      await tester.pump();
      for (final target in [
        find.text('Confirm loading from this source'),
        find.byIcon(Icons.refresh),
        find.text('Confirm loading from this source'),
      ]) {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }
      expect(keys, hasLength(2));
      expect(keys.first, keys.last);
      expect(find.textContaining('50 kg'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('kg')), '٥٠');
      await tester.pump();
      final weigh = find.text('Save weight and photo');
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      tester.widget<ScalePhotoField>(find.byType(ScalePhotoField)).onChanged((
        'scale.png',
        Uint8List.fromList([1, 2, 3]),
      ));
      await tester.pump();
      await tester.ensureVisible(weigh);
      await tester.tap(weigh);
      await tester.pumpAndSettle();
      expect(keys.last, isNot(keys.first));
      expect(find.text('Create packaged load'), findsNothing);
      expect(find.text('Waiting for gate entry or exit'), findsOneWidget);
      expect(find.text('Confirm exit and draft invoice'), findsNothing);
      // Only the gate can complete the receipt. Refresh the warehouse afterwards.
      status = 'completed';
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.text('Vehicle dispatched'), findsOneWidget);
      expect(find.text('No available loading action'), findsNothing);
      expect(keys, hasLength(3));
      expect(tester.takeException(), isNull);
    },
  );
}
