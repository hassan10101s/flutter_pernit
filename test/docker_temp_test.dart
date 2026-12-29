import 'package:flutter_pernit/features/production/presentation/plan_edit_sheet.dart';
import 'package:flutter_pernit/features/orders/presentation/screens/sales_list_screen.dart';
import 'package:flutter_pernit/features/orders/presentation/screens/loading_screen.dart';
import 'package:flutter_pernit/features/settings/presentation/screens/quality_limits_screen.dart';
import 'package:flutter_pernit/features/orders/data/models/sales_order_model.dart';
import 'package:flutter_pernit/features/orders/presentation/bloc/sales_list_cubit.dart';
import 'package:flutter_pernit/features/orders/presentation/bloc/orders_list_state.dart';
import 'package:flutter_pernit/features/quality/presentation/inspection_report.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pernit/features/auth/presentation/bloc/auth_session_cubit.dart';
import 'package:flutter_pernit/features/auth/domain/usecases/restore_session_use_case.dart';
import 'package:flutter_pernit/features/orders/data/datasources/sales_remote_data_source.dart';
import 'package:flutter_pernit/features/orders/data/datasources/finished_goods_loading_remote_data_source.dart';
import 'package:flutter_pernit/features/orders/data/models/sales_order_detail_model.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/screens/sales_detail_screen.dart';
import 'package:flutter_pernit/features/orders/presentation/bloc/sales_detail_cubit.dart';
import 'package:flutter_pernit/features/orders/presentation/bloc/order_details_state.dart';
import 'package:flutter_pernit/features/sales_invoices/data/datasources/sales_invoice_remote_data_source.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/entities/sales_invoice.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/repos/sales_invoice_repository.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/load_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/price_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/post_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/bloc/sales_invoice_detail_cubit.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/bloc/sales_invoice_detail_state.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/screens/sales_invoice_detail_screen.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/widgets/sales_invoice_pdf.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_silo.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/data/models/workflow_info_model.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/design_system/tokens/pernit_colors.dart';
import 'package:flutter_pernit/design_system/tokens/pernit_text_theme.dart';
import 'package:flutter_pernit/design_system/tokens/pernit_font_weights.dart';
import 'package:flutter_pernit/features/production/production_feature.dart';
import 'package:flutter_pernit/features/production/domain/repos/production_silo_repository.dart';
import 'package:flutter_pernit/features/quality/data/datasources/product_quality_workflow_remote_data_source.dart';
import 'package:flutter_pernit/features/quality/data/datasources/production_quality_remote_data_source.dart';
import 'package:flutter_pernit/features/quality/data/models/product_quality_workflow_mappers.dart';
import 'package:flutter_pernit/features/quality/domain/product_quality_workflow_domain.dart';
import 'package:flutter_pernit/features/quality/presentation/product_quality_workflow_presentation.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/features/production/data/datasources/production_silo_remote_data_source.dart';
import 'package:flutter_pernit/features/production/presentation/screens/widgets/silo_visual.dart';

late List<EligibleMaterialSource> sources;
late ProductionSilo testSilo;

class InvRepo extends Fake implements SalesInvoiceRepository {}

class AuthTest extends Fake implements RestoreSessionUseCase {}

class SaleRepo extends Fake implements SalesRepository {}

class LookRepo extends Fake implements OrderLookupRepository {}

class ListScreenCubit extends SalesListCubit {
  ListScreenCubit(SalesOrder so)
    : super(
        LoadSalesOrdersUseCase(SaleRepo()),
        DeleteSalesOrderUseCase(SaleRepo()),
      ) {
    safeEmit(OrdersListLoaded(items: [so], page: 1, hasMore: false));
  }
}

class SaleView extends SalesDetailCubit {
  final SalesOrderDetail line;
  SaleView(this.line)
    : super(
        LoadSalesOrderDetailsUseCase(SaleRepo()),
        CreateSalesOrderDetailUseCase(SaleRepo()),
        UpdateSalesOrderDetailUseCase(SaleRepo()),
        DeleteSalesOrderDetailUseCase(SaleRepo()),
        SearchProductsUseCase(LookRepo()),
      );
  @override
  Future<void> load(int orderId, {int page = 1}) async {
    safeEmit(OrderDetailsLoaded(items: [line], page: 1, hasMore: false));
  }
}

class InvView extends SalesInvoiceDetailCubit {
  InvView(SalesInvoice doc)
    : super(
        LoadSalesInvoiceUseCase(InvRepo()),
        PriceSalesInvoiceUseCase(InvRepo()),
        PostSalesInvoiceUseCase(InvRepo()),
      ) {
    safeEmit(SalesInvoiceDetailLoaded(doc));
  }
}

class R extends Fake implements ProductionWorkflowRepository {
  @override
  Future<ApiResult<List<EligibleMaterialSource>>> loadStandaloneSources(
    int a,
    int b,
  ) async => ApiSuccess(sources);
}

class S extends Fake implements ProductionSiloRepository {}

class Q extends Fake implements ProductQualityWorkflowRepository {}

class OView extends ProductionWorkflowCubit {
  final ProductionWorkflowReady snapshot;
  OView(this.snapshot) : super(R(), LoadProductionWorkflowUseCase(R()), S());
  @override
  Future<void> load(int id) async {
    safeEmit(snapshot);
  }
}

class PView extends PackingCubit {
  final PackingReady snapshot;
  PView(this.snapshot) : super(LoadProductionWorkflowUseCase(R()));
  @override
  Future<void> load() async {
    safeEmit(snapshot);
  }
}

class QView extends ProductQualityWorkflowCubit {
  final ProductQualityWorkflowReady snapshot;
  QView(this.snapshot) : super(Q(), LoadProductQualityWorkspaceUseCase(Q()));
  @override
  Future<void> load(int id) async {
    safeEmit(snapshot);
  }
}

void main() {
  testWidgets(
    'Docker production through Flutter',
    (t) async {
      final captures = <String, dynamic>{};
      final frames = <String, dynamic>{};
      int id = 0;
      await t.runAsync(() async {
        final py = base64Encode(
          File('tool/docker_sale_check.py').readAsBytesSync(),
        );
        final p = await Process.start('docker', [
          'exec',
          '-i',
          '-w',
          '/code',
          'pernitapi-djangoserver-1',
          'python',
          '-u',
          '-c',
          "import base64;exec(base64.b64decode('$py'))",
        ]);
        p.stderr.drain();
        final it = StreamIterator(
          p.stdout
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .where((s) => s.startsWith('@@')),
        );
        Future<dynamic> read() async {
          if (!await it.moveNext()) throw StateError('docker stopped');
          final v = jsonDecode(it.current.substring(2));
          if (v is Map && v['exception'] != null) {
            throw StateError(v['exception']);
          }
          return v;
        }

        Future<dynamic> rpc(dynamic r) async {
          p.stdin.writeln(jsonEncode(r));
          return await read();
        }

        try {
          final init = await read();
          debugPrint('$init');
          final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
          dio.interceptors.add(
            InterceptorsWrapper(
              onRequest: (o, h) async {
                try {
                  final form = o.data is FormData;
                  final reply = await rpc([
                    o.uri.path + (o.uri.hasQuery ? '?${o.uri.query}' : ''),
                    o.method,
                    form
                        ? Map.fromEntries((o.data as FormData).fields)
                        : o.data ?? {},
                    form,
                  ]);
                  debugPrint('${o.method} ${o.path} ${reply[0]}');
                  if (reply[0] >= 300) throw StateError(reply.toString());
                  h.resolve(
                    Response(
                      requestOptions: o,
                      statusCode: reply[0],
                      data: reply[1],
                    ),
                  );
                } catch (e) {
                  h.reject(
                    DioException(
                      requestOptions: o,
                      error: e,
                      message: e.toString(),
                    ),
                  );
                }
              },
            ),
          );
          final remote = DioProductionWorkflowRemoteDataSource(dio);
          final lab = DioProductionQualityRemoteDataSource(dio);
          final qc = DioProductQualityWorkflowRemoteDataSource(dio);
          final created = await remote.createOrder({
            'product': 1,
            'formula': init['formula'],
            'planned_quantity': '1',
            'planned_unit': 'ton',
            'output_mode': 'silo',
            'production_line': init['line'],
            'warehouse': 2,
          });
          id = created['id'];
          Future<ProductionWorkflowOrder> shot(String key) async {
            final o = parseOrder(await remote.getOrder(id));
            final w = WorkflowInfoModel.fromJson(
              await remote.getWorkflow(id),
            ).toEntity();
            frames[key] = ProductionWorkflowReady(order: o, workflow: w);
            debugPrint('$key ${o.status} ${o.currentRequirements}');
            return o;
          }

          final order = await shot('01');
          captures['production-orders'] = await remote.getOrder(id);
          captures['raw-material-storage-silos'] = (await dio.get(
            '/v1/erp/raw-material-storage-silos/3/',
          )).data;
          frames['14'] = frames['01'];
          frames['15'] = frames['01'];
          frames['16'] = 'raw';
          final sid = init['silos']['7'];
          testSilo = await DioProductionSiloRemoteDataSource(
            dio,
          ).fetchSilo(sid);
          sources = parseItems(
            await remote.getStandaloneSources(sid, 7, 1),
          ).map(parseEligibleSource).toList();
          debugPrint('SOURCES $sources');
          expect(sources.firstWhere((s) => s.id == 90).isExpired, true);
          expect(order.currentRequirements.length, 2);
          for (final r in order.currentRequirements) {
            final m = r.rawMaterialId;
            await remote.loadSiloMaterial(
              init['silos']['$m'],
              FormData.fromMap({
                'raw_material': m,
                if (m == 7) ...{
                  'source_warehouse': 1,
                  'source_storage_silo': 3,
                } else
                  'received_raw_material': 131,
                'quantity': r.requiredQuantityKg,
                'unit': 'kg',
              }),
              'load-$m',
            );
          }
          await remote.executeAction(id, 'start-production', {});
          for (final r in order.currentRequirements) {
            await remote.consume(id, {
              'material_requirement': r.id,
              'silo': init['silos']['${r.rawMaterialId}'],
              'quantity': r.requiredQuantityKg,
              'unit': 'kg',
            });
          }
          await shot('02');
          final silo = (await remote.getPacking())['silos'].firstWhere(
            (s) => s['id'] == init['bin'],
          );
          final base = {'product_id': 1, 'confirmed': true};
          await remote.postPacking(init['bin'], 'resize', {
            'revision': silo['revision'],
            'capacity_kg': '11000',
          }, 'resize');
          silo['revision'] = silo['revision'] + 1;
          await remote.postPacking(init['bin'], 'fill', {
            ...base,
            'revision': silo['revision'],
            'order_id': id,
            'quantity_kg': '1000',
          }, 'fill');
          frames['03'] = PackingReady(parsePacking(await remote.getPacking()));
          await remote.executeAction(id, 'finish-run', {});
          await remote.postPacking(init['bin'], 'discharge', {
            ...base,
            'revision': silo['revision'] + 1,
            'mode': 'packed',
            'package_id': init['spec'],
            'package_kg': '25',
            'count': 40,
          }, 'draw');
          final received = await shot('04');
          final batch = received.batches.single.id;
          debugPrint('RECEIPT ${await rpc("stock")}');
          final pending = await lab.fetchPendingBatches();
          debugPrint('pending ${pending.length}');
          final sample = await lab.createSample(
            productionOrderId: id,
            finishedGoodsBatchId: batch,
          );
          for (final n in [1, 2]) {
            await lab.createResult(
              sampleId: sample.id,
              parameterId: n,
              value: n == 1 ? '10' : '50',
            );
          }
          await lab.completeSample(sample.id);
          frames['05'] = ProductQualityWorkflowReady(
            workspace: workspaceFromJson(await qc.getWorkspace(id)),
          );
          await qc.createDecision({
            'production_order': id,
            'overall_decision': 'accepted',
            'batch_lines': [
              {
                'batch_id': batch,
                'line_decision': 'accepted',
                'affected_remaining_bags': 40,
              },
            ],
          });
          final qcDoc = (await dio.get(
            '/v1/erp/finished-goods-batches/$batch/inspection-report/',
          )).data;
          debugPrint('REPORT $qcDoc');
          final rm = (await dio.get(
            '/v1/erp/received-raw-materials/128/inspection-report/',
          )).data;
          final rawHtml = inspectionHtml(
            rm,
            File('assets/templates/inspection.html').readAsStringSync(),
            File('assets/fonts/Cairo-Bold.ttf').readAsBytesSync(),
          );
          File('build/raw.pdf').writeAsBytesSync(await inspectionPdf(rawHtml));
          final html = inspectionHtml(
            qcDoc,
            File('assets/templates/inspection.html').readAsStringSync(),
            File('assets/fonts/Cairo-Bold.ttf').readAsBytesSync(),
          );
          File('build/inspection.html').writeAsStringSync(html);
          File(
            'build/inspection.pdf',
          ).writeAsBytesSync(await inspectionPdf(html));
          frames['06'] = ProductQualityWorkflowReady(
            workspace: workspaceFromJson(await qc.getWorkspace(id)),
          );
          await remote.executeAction(id, 'complete', {});
          final end = await shot('07');
          expect(end.status, 'completed');
          debugPrint('AFTER ${await rpc("stock")}');
          final sales = DioSalesRemoteDataSource(dio);
          final loading = FinishedGoodsLoadingRemoteDataSource(dio);
          final invoices = DioSalesInvoiceRemoteDataSource(dio);
          final so = await sales.createOrder({
            'customer': init['customer'],
            'warehouse_source': 2,
          });
          final oid = so['id'] as int;
          final line = await sales.createDetail({
            'sales_order': oid,
            'product': 1,
            'quantity': '1',
            'price_unit': '20000',
          });
          debugPrint('LINE $line');
          final receipt=await loading.arrive(line['id'],'سائق اختبار','DEV-01','load-$oid');
          final confirmed=await sales.fetchOrder(oid);
          expect(confirmed['status'], 'confirmed');
          frames['10A'] = salesOrderFromJson(await sales.fetchOrder(oid));
          captures['sales-orders'] = await sales.fetchOrder(oid);
          captures['products'] = [
            {'name': qcDoc['item'], 'id': 1},
          ];
          captures['analysis-parameters-production'] = (await dio.get(
            '/v1/erp/analysis-parameters-production/?product=1',
          )).data;
          frames['10'] = salesDetailFromJson(line);
          final rid = receipt['id'] as int;
          final allocations = await loading.reserve(
            rid,
            init['spec'],
            '1',
            'reserve-$oid',
          );
          captures['loading-receipts'] = (await dio.get(
            '/v1/erp/loading-receipts/?sales_order_detail=${line['id']}',
          )).data;
          frames['10B'] = 'loading';
          frames['13'] = 'limits';
          debugPrint('ALLOC $allocations');
          expect(allocations.single['finished_goods_batch'], batch);
          expect(allocations.single['bag_count'], 40);
          final weighed = await loading.weigh(rid,'1000',('scale.png',base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=')),'weigh-$oid');
          debugPrint('WEIGH $weighed');
          final sent = await loading.dispatch(rid, 'DEV-$oid', 'ship-$oid');
          debugPrint('SHIP $sent');
          final invoiceId = sent['invoice_id'] as int;
          final closedSale = await sales.fetchOrder(oid);
          debugPrint('SALE $closedSale');
          final draft = await invoices.fetchSalesInvoice(invoiceId);
          expect(draft.sourceLoadingId, rid);
          expect(draft.status, 'draft');
          frames['11'] = draft;
          final posted = await invoices.postSalesInvoice(invoiceId);
          final finalDoc = await invoices.fetchSalesInvoice(invoiceId);
          expect(finalDoc.status, 'posted');
          expect(double.parse(finalDoc.netAmount), 20000);
          expect(posted.id, finalDoc.id);
          frames['12'] = finalDoc;
          final check = await rpc('audit');
          debugPrint('AUDIT ${jsonEncode(check)}');
          expect(check['costStatus'], 'recorded');
          expect(check['released'], 40);
          expect(check['available'], 0);
          expect(
            check['qty'].take(3).toList(),
            init['before'].take(3).toList(),
          );
          expect(double.parse(check['reserved']), 0);
          File('build/audit.json').writeAsStringSync(
            jsonEncode({
              'audit': check,
              'sale': closedSale,
              'loading': sent,
              'allocations': allocations,
              'batch': batch,
              'invoiceNo': posted.invoiceNo,
              'outstanding': posted.outstandingAmount,
              'order': id,
            }),
          );
          final bytes = await buildSalesInvoicePdf(
            finalDoc,
            await AppLocalizations.delegate.load(const Locale('ar')),
            ByteData.sublistView(
              File('assets/fonts/Cairo-Bold.ttf').readAsBytesSync(),
            ),
          );
          File('build/sale-test.pdf').writeAsBytesSync(bytes);
          final original = await rpc('end');
          debugPrint('RESTORED $original');
          expect(original, init['before']);
        } finally {
          await p.stdin.close();
        }
      });
      expect(frames.length, 16);
      frames['09'] = frames['07'];
      t.view.physicalSize = const Size(412, 915);
      t.view.devicePixelRatio = 1;
      await t.runAsync(() async {
        for (final font in ['Cairo', 'MaterialIcons']) {
          final bytes = File(
            font == 'Cairo'
                ? 'assets/fonts/Cairo-Bold.ttf'
                : 'C:/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ).readAsBytesSync();
          await (FontLoader(
            font,
          )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
        }
      });
      late dynamic current;
      sl.registerFactory<ProductionWorkflowCubit>(
        () =>
            OView(current is ProductionWorkflowReady ? current : frames["01"]),
      );
      sl.registerFactory<PackingCubit>(() => PView(current));
      sl.registerFactory<ProductQualityWorkflowCubit>(() => QView(current));
      final fixture = Dio(BaseOptions(baseUrl: 'http://localhost'))
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (opt, h) {
              final k = opt.path.split('/')[3];
              h.resolve(
                Response(
                  requestOptions: opt,
                  statusCode: 200,
                  data: captures[k],
                ),
              );
            },
          ),
        );
      sl.registerSingleton<Dio>(fixture);
      sl.registerFactory<SalesDetailCubit>(() => SaleView(current));
      for (final e in frames.entries) {
        current = e.value;
        final key = GlobalKey();
        t.view.physicalSize = Size(412, current is SalesInvoice ? 1230 : 915);
        if (e.key == '11') {
          sl.registerSingleton<AuthSessionCubit>(AuthSessionCubit(AuthTest()));
        }
        final page = e.key == '16'
            ? Scaffold(
                body: Builder(
                  builder: (ctx) => TextButton(
                    onPressed: () => editPlanOrStorage(ctx, 3),
                    child: const Text('Edit raw'),
                  ),
                ),
              )
            : e.key == '13'
            ? const QualityLimitsScreen()
            : e.key == '10B'
            ? LoadingScreen(detail: frames['10'])
            : e.key == '10A'
            ? BlocProvider<SalesListCubit>(
                create: (_) => ListScreenCubit(current),
                child: const Scaffold(body: SalesListPanel()),
              )
            : current is SalesInvoice
            ? BlocProvider<SalesInvoiceDetailCubit>(
                create: (_) => InvView(current),
                child: SalesInvoiceDetailScreen(invoiceId: current.id),
              )
            : current is SalesOrderDetail
            ? SalesDetailScreen(orderId: current.salesOrderId)
            : current is ProductionSilo
            ? Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SiloVisual(silo: current),
                  ),
                ),
              )
            : current is PackingReady
            ? const PackingScreen()
            : current is ProductQualityWorkflowReady
            ? ProductQualityWorkspaceScreen(productionOrderId: id)
            : ProductionWorkflowScreen(orderId: id);
        await t.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ScreenUtilInit(
              designSize: const Size(375, 812),
              builder: (_, _) {
                final textTheme = PernitTextTheme.build();
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: ThemeData(
                    useMaterial3: true,
                    fontFamily: PernitTextTheme.cairoFontFamily,
                    textTheme: textTheme,
                    colorScheme: ColorScheme.fromSeed(
                      seedColor: PernitColors.primary,
                      brightness: Brightness.light,
                      primary: PernitColors.primary,
                      onPrimary: PernitColors.textInverse,
                      surface: PernitColors.surface,
                      onSurface: PernitColors.textStrong,
                      outlineVariant: PernitColors.borderMuted,
                      error: PernitColors.danger,
                    ),
                    dividerTheme: const DividerThemeData(
                      color: PernitColors.borderMuted,
                      thickness: 1,
                      space: 1,
                    ),
                    cardTheme: const CardThemeData(
                      color: PernitColors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: PernitColors.borderMuted),
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ),
                    listTileTheme: ListTileThemeData(
                      titleTextStyle: textTheme.titleSmall?.copyWith(
                        color: PernitColors.primaryDark,
                      ),
                      subtitleTextStyle: textTheme.bodySmall?.copyWith(
                        color: PernitColors.textMuted,
                        height: 1.55,
                      ),
                      iconColor: PernitColors.textMuted,
                      horizontalTitleGap: 12,
                    ),
                    bottomSheetTheme: const BottomSheetThemeData(
                      backgroundColor: PernitColors.surface,
                      surfaceTintColor: PernitColors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                    ),
                    dialogTheme: const DialogThemeData(
                      backgroundColor: PernitColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                    filledButtonTheme: FilledButtonThemeData(
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    outlinedButtonTheme: OutlinedButtonThemeData(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: PernitColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    expansionTileTheme: const ExpansionTileThemeData(
                      shape: Border(),
                      collapsedShape: Border(),
                      iconColor: PernitColors.primary,
                      collapsedIconColor: PernitColors.textMuted,
                    ),
                    scaffoldBackgroundColor: PernitColors.background,
                    appBarTheme: AppBarTheme(
                      centerTitle: false,
                      shape: const Border(
                        bottom: BorderSide(color: PernitColors.borderMuted),
                      ),
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      backgroundColor: PernitColors.surface,
                      foregroundColor: PernitColors.textStrong,
                      surfaceTintColor: PernitColors.surface,
                      titleTextStyle: textTheme.titleLarge?.copyWith(
                        color: PernitColors.textStrong,
                        fontWeight: PernitFontWeights.bold,
                      ),
                    ),
                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      prefixIconColor: WidgetStateColor.resolveWith(
                        (states) => states.contains(WidgetState.error)
                            ? PernitColors.danger
                            : states.contains(WidgetState.focused)
                            ? PernitColors.primary
                            : PernitColors.textMuted,
                      ),
                      floatingLabelStyle: textTheme.bodyMedium?.copyWith(
                        color: PernitColors.primary,
                      ),
                      errorMaxLines: 3,
                      errorStyle: textTheme.bodySmall?.copyWith(
                        color: PernitColors.danger,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      fillColor: PernitColors.surface,
                      labelStyle: textTheme.bodyMedium?.copyWith(
                        color: PernitColors.textMuted,
                      ),
                      hintStyle: textTheme.bodyMedium?.copyWith(
                        color: PernitColors.textMuted,
                      ),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: PernitColors.border),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                          color: PernitColors.primary,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    navigationBarTheme: NavigationBarThemeData(
                      height: 70.h,
                      backgroundColor: PernitColors.surface,
                      surfaceTintColor: PernitColors.surface,
                      indicatorColor: PernitColors.primary.withValues(
                        alpha: 0.12,
                      ),
                      labelTextStyle: WidgetStateProperty.resolveWith((states) {
                        final selected = states.contains(WidgetState.selected);
                        return textTheme.labelSmall?.copyWith(
                          color: selected
                              ? PernitColors.primary
                              : PernitColors.textMuted,
                          fontWeight: PernitFontWeights.bold,
                        );
                      }),
                      iconTheme: WidgetStateProperty.resolveWith((states) {
                        final selected = states.contains(WidgetState.selected);
                        return IconThemeData(
                          color: selected
                              ? PernitColors.primary
                              : PernitColors.textMuted,
                          size: 22.r,
                        );
                      }),
                    ),
                  ),
                  locale: const Locale('ar'),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,

                  home: page,
                );
              },
            ),
          ),
        );
        await t.pumpAndSettle();
        if (['14', '15', '16'].contains(e.key)) {
          final label = {
            '14': 'تعديل الأمر',
            '15': 'حالة الأمر',
            '16': 'Edit raw',
          }[e.key]!;
          await t.ensureVisible(find.text(label).first);
          await t.tap(find.text(label).first);
          await t.pumpAndSettle();
        }
        if (e.key == '13') {
          await t.tap(find.byIcon(Icons.expand_more).first);
          await t.pumpAndSettle();
          await t.tap(find.text('floating sink 30%').last);
          await t.pumpAndSettle();
        }
        if (e.key == '09') {
          await t.tap(
            find.byKey(const ValueKey('production-section-requirements')),
          );
          await t.pumpAndSettle();
          expect(find.textContaining('Soybean'), findsWidgets);
        }
        if (e.key == '08') {
          unawaited(
            openStandaloneSiloLoad(
              t.element(find.byType(SiloVisual)),
              testSilo,
              selectedMaterialId: 7,
              selectedMaterialName: 'Soybean meal, 45% CP',
            ),
          );
          await t.pumpAndSettle();
          expect(find.textContaining('انتهت الصلاحية'), findsWidgets);
        }
        final boundary =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        await t.runAsync(() async {
          final img = await boundary.toImage(pixelRatio: 1);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          File(
            'build/sale-${e.key}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          img.dispose();
        });
      }
    },
    skip: !const bool.fromEnvironment('RUN_DEV_SALE'),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
