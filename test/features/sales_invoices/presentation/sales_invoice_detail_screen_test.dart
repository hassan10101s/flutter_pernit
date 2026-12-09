import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_pernit/features/auth/domain/entities/auth_user.dart';
import 'package:flutter_pernit/features/auth/presentation/bloc/auth_session_cubit.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/entities/sales_invoice.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/repos/sales_invoice_repository.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/load_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/price_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/post_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/bloc/sales_invoice_detail_cubit.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/screens/sales_invoice_detail_screen.dart';

void main() {
  late SalesInvoiceDetailCubit cubit;

  setUp(() {
    configureDependencies();
  });

  tearDown(() async {
    await cubit.close();
    await sl.reset();
  });

  testWidgets('accounting permissions enable draft pricing and posting', (
    tester,
  ) async {
    final invoice = _invoice(status: 'draft', unitPrice: '12000');
    await _pumpInvoice(
      tester,
      invoice: invoice,
      permissions: const [
        'erpsystem.view_salesinvoice',
        'erpsystem.change_salesinvoice',
        'erpsystem.post_salesinvoice',
      ],
      onCubitCreated: (value) => cubit = value,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1600));
    await tester.pumpAndSettle();

    expect(find.text('Save prices'), findsOneWidget);
    expect(find.text('Post invoice'), findsOneWidget);
    expect(
      find.text('Unit price per ton — line 1: Finished goods'),
      findsOneWidget,
    );
  });

  testWidgets('read-only invoice permission does not expose write actions', (
    tester,
  ) async {
    await _pumpInvoice(
      tester,
      invoice: _invoice(status: 'draft', unitPrice: null),
      permissions: const ['erpsystem.view_salesinvoice'],
      onCubitCreated: (value) => cubit = value,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1600));
    await tester.pumpAndSettle();

    expect(find.text('Invoice details'), findsOneWidget);
    expect(find.text('Save prices'), findsNothing);
    expect(find.text('Post invoice'), findsNothing);
  });

  testWidgets('posted invoice is never shown with repricing or post actions', (
    tester,
  ) async {
    await _pumpInvoice(
      tester,
      invoice: _invoice(status: 'posted', unitPrice: '12000'),
      permissions: const [
        'erpsystem.view_salesinvoice',
        'erpsystem.change_salesinvoice',
        'erpsystem.post_salesinvoice',
      ],
      onCubitCreated: (value) => cubit = value,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -1600));
    await tester.pumpAndSettle();

    expect(find.text('Save prices'), findsNothing);
    expect(find.text('Post invoice'), findsNothing);
    expect(find.text('Posted'), findsOneWidget);
  });
}

Future<void> _pumpInvoice(
  WidgetTester tester, {
  required SalesInvoice invoice,
  required List<String> permissions,
  required ValueChanged<SalesInvoiceDetailCubit> onCubitCreated,
}) async {
  sl<AuthSessionCubit>().authenticate(
    AuthSession(
      accessToken: 'test-token',
      refreshToken: 'test-refresh',
      user: AuthUser(
        id: 7,
        username: 'operator',
        email: '',
        firstName: 'Test',
        lastName: 'Operator',
        groups: const [],
        permissions: permissions,
      ),
    ),
  );
  final repository = _FakeSalesInvoiceRepository(invoice);
  final cubit = SalesInvoiceDetailCubit(
    LoadSalesInvoiceUseCase(repository),
    PriceSalesInvoiceUseCase(repository),
    PostSalesInvoiceUseCase(repository),
  );
  onCubitCreated(cubit);
  await cubit.load(invoice.id);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: false,
      builder: (context, child) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: BlocProvider.value(
          value: cubit,
          child: SalesInvoiceDetailScreen(invoiceId: invoice.id),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SalesInvoice _invoice({required String status, required String? unitPrice}) {
  return SalesInvoice(
    id: 93,
    invoiceNo: 'INV-93',
    customer: 12,
    customerName: 'Delta Customer',
    invoiceDate: DateTime(2026, 12, 9),
    currencyCode: 'EGP',
    exchangeRate: '1',
    totalAmount: '30000',
    discountPercentage: '0',
    discountAmount: '0',
    taxPercentage: '0',
    taxAmount: '0',
    netAmount: '30000',
    baseTotalAmount: '30000',
    baseDiscountAmount: '0',
    baseTaxAmount: '0',
    baseNetAmount: '30000',
    status: status,
    lines: [
      SalesInvoiceLine(
        id: 101,
        lineNumber: 1,
        itemType: 'product',
        productId: 8,
        description: 'Finished goods',
        quantityTons: '2.5',
        unitPrice: unitPrice,
        totalAmount: '30000',
        discountAmount: '0',
        taxAmount: '0',
        netAmount: '30000',
      ),
    ],
  );
}

class _FakeSalesInvoiceRepository implements SalesInvoiceRepository {
  final SalesInvoice invoice;

  const _FakeSalesInvoiceRepository(this.invoice);

  @override
  Future<ApiResult<SalesInvoicePage>> fetchSalesInvoices({
    int page = 1,
    String? search,
  }) async {
    return ApiSuccess(
      SalesInvoicePage(items: [invoice], totalCount: 1, hasMore: false),
    );
  }

  @override
  Future<ApiResult<SalesInvoice>> fetchSalesInvoice(int id) async {
    return ApiSuccess(invoice);
  }

  @override
  Future<ApiResult<SalesInvoice>> priceSalesInvoice(
    int id,
    SalesInvoicePricing pricing,
  ) async {
    return ApiSuccess(invoice);
  }

  @override
  Future<ApiResult<SalesInvoice>> postSalesInvoice(int id) async {
    return ApiSuccess(invoice);
  }
}
