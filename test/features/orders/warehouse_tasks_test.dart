import 'package:flutter_pernit/design_system/widgets/pernit_progress_stepper.dart';
import 'package:flutter_pernit/design_system/widgets/pernit_workflow_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_pernit/features/production/domain/entities/packing.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_production_workflow_usecase.dart';
import 'package:flutter_pernit/features/production/presentation/production_workflow_presentation.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/bloc/product_inventory_cubit.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/bloc/product_inventory_state.dart';
import 'package:flutter_pernit/features/raw_material_entry/presentation/screens/product_inventory_screen.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/orders/domain/warehouse.dart';
import 'package:flutter_pernit/features/orders/presentation/bloc/warehouse_cubit.dart';
import 'package:flutter_pernit/features/orders/presentation/screens/warehouse_tasks.dart';
import 'package:flutter_pernit/features/orders/presentation/widgets/dispatch_steps.dart';

class _Repo implements WarehouseRepository {
  bool blocked = false;
  String current = "draft";
  final calls = <WarehouseCommand>[];
  WarehouseTask item(String status) => (
    id: 7,
    blocked: blocked,
    invoiceId: null,
    number: 'LOT-7',
    name: 'Feed',
    source: 'Warehouse A',
    customer: 'Test',
    status: status,
    vehicle: 'A-1',
    driver: 'QA',
    quantity: '40',
    actual: '39',
    receipt: status == 'received' ? 'WR-00000001' : '',
    package: '',
    line: null,
  );
  @override
  Future<ApiResult<WarehousePage>> fetch(WarehouseList list, int page) async =>
      ApiSuccess((
        rows: [item(list == WarehouseList.history ? 'received' : current)],
        more: false,
      ));
  @override
  Future<ApiResult<WarehouseTask>> submit(
    WarehouseCommand command,
    String key,
  ) async {
    calls.add(command);
    return ApiSuccess(
      item(
        current = switch (command.action) {
          WarehouseAction.receive => 'received',
          WarehouseAction.rawArrive => 'arrived',
          WarehouseAction.rawLoad => 'loading',
          WarehouseAction.rawWeigh => 'weighed',
          WarehouseAction.rawExit => 'completed',
        },
      ),
    );
  }
}

class _Stock extends Cubit<ProductInventoryState>
    implements ProductInventoryCubit {
  _Stock() : super(const ProductInventoryInitial());
  @override
  Future<void> load({bool keepCurrentData = true}) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Board implements LoadProductionWorkflowUseCase {
  @override
  Future<ApiResult<PackingBoard>> board() async => const ApiSuccess((
    silos: [
      PackingBin(
        id: 7,
        warehouse: 1,
        revision: 2,
        productId: 4,
        name: 'BIN-7',
        code: 'S7',
        warehouseName: 'Warehouse A',
        product: 'Feed',
        capacity: 1000,
        layers: [(id: 1, orderId: 3, order: 'PO-1', kg: 100.0)],
      ),
    ],
    orders: <PackingOrder>[],
    specs: <PackingSpec>[],
    warehouses: <PackingWarehouse>[],
    create: true,
    fill: true,
    draw: true,
  ));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repo repo;
  setUp(() {
    repo = _Repo();
    sl.registerFactory<WarehouseCubit>(
      () => WarehouseCubit(WarehouseWorkflow(repo)),
    );
  });
  tearDown(() => sl.unregister<WarehouseCubit>());
  Future<void> open(
    WidgetTester tester,
    bool loads, {
    bool gate = false,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ar'),
          home: Scaffold(
            body: WarehouseTasksPanel(
              loads: loads,
              gateList: gate ? WarehouseList.raw : null,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'intake saves physical count independently and shows generated number',
    (tester) async {
      await open(tester, false);
      await tap(tester, 'تأكيد الاستلام');
      await tester.enterText(find.byKey(const ValueKey('amount')), '٣٩');
      await tester.pump();
      await tap(tester, 'تأكيد الاستلام');
      expect(repo.calls.single.fields['received_bags'], '39');
      expect(find.textContaining('WR-00000001'), findsOneWidget);
    },
  );
  testWidgets(
    'blocked silo hides loading actions at both the gate and warehouse',
    (tester) async {
      repo.blocked = true;
      await open(tester, true, gate: true);
      expect(find.textContaining('التحميل موقوف'), findsOneWidget);
      expect(find.text('تسجيل وصول السيارة وتصديق الطلب'), findsNothing);
      repo.current = 'arrived';
      await open(tester, true);
      await tap(tester, 'خامات سائبة');
      expect(find.textContaining('التحميل موقوف'), findsOneWidget);
      expect(find.text('متابعة التحميل'), findsNothing);
      expect(repo.calls, isEmpty);
    },
  );
  testWidgets('bulk dispatch follows the four stages on a narrow Arabic screen', (
    tester,
  ) async {
    await open(tester, true);
    await tap(tester, 'خامات سائبة');
    expect(find.text('متابعة التحميل'), findsNothing);
    expect(find.byType(PernitProgressStepper), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNothing);
    expect(find.byType(PernitWorkflowCard), findsOneWidget);
    await open(tester, true, gate: true);
    await tap(tester, 'تسجيل وصول السيارة وتصديق الطلب');
    await tap(tester, 'تسجيل وصول السيارة وتصديق الطلب');
    expect(find.text('تأكيد التحميل من هذا المكان'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await open(tester, true);
    await tap(tester, 'خامات سائبة');
    await tap(tester, 'متابعة التحميل');
    await tap(tester, 'تأكيد التحميل من هذا المكان');
    await tester.enterText(find.byKey(const ValueKey('amount')), '٣٩');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    tester.widget<ScalePhotoField>(find.byType(ScalePhotoField)).onChanged((
      'weight.png',
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      ),
    ));
    await tester.pumpAndSettle();
    await tap(tester, 'تسجيل الوزن والصورة');
    await tap(
      tester,
      AppLocalizations.of(
        tester.element(find.byType(AlertDialog).first),
      )!.commonConfirm,
    );
    const exit = 'تأكيد خروج السيارة وإصدار مسودة الفاتورة';
    expect(find.text(exit), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await open(tester, true, gate: true);
    await tap(tester, exit);
    await tap(tester, exit);
    expect(repo.calls.map((c) => c.action), WarehouseAction.values.skip(1));
    expect(repo.calls[2].photo, isNotNull);
    expect(find.text('تم تسجيل الخروج'), findsOneWidget);
  });

  testWidgets(
    'warehouse has three tabs and a read-only silo overview even for admin',
    (tester) async {
      sl.registerFactory<PackingCubit>(() => PackingCubit(_Board()));
      addTearDown(() => sl.unregister<PackingCubit>());
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ar'),
            home: Scaffold(
              body: BlocProvider<ProductInventoryCubit>(
                create: (_) => _Stock(),
                child: const ProductInventoryPanel(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('حركة يدوية'), findsNothing);
      await tap(tester, 'استلام منتج');
      expect(find.text('تأكيد الاستلام'), findsOneWidget);
      await tap(tester, 'التحميلات');
      expect(find.text('خامات سائبة'), findsOneWidget);
      await tester.tap(find.text('المخزون الحالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(find.text('حركة يدوية'), findsOneWidget);
      await tap(tester, 'الصوامع');
      expect(find.text('BIN-7'), findsOneWidget);
      expect(find.byKey(const ValueKey('draw-7')), findsNothing);
      expect(find.byKey(const ValueKey('fill-7')), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.add_circle_outline), findsNothing);
    },
  );
}
