import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/di/dependency_injection.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/core/localization/generated/app_localizations.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/entities/purchase_invoice.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/invoice_intake.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/repos/purchase_invoice_repository.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/usecases/create_purchase_invoice_use_case.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/usecases/delete_purchase_invoice_use_case.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/usecases/load_purchase_invoices_use_case.dart';
import 'package:flutter_pernit/features/purchase_invoices/domain/usecases/update_purchase_invoice_use_case.dart';
import 'package:flutter_pernit/features/purchase_invoices/presentation/bloc/purchase_invoice_cubit.dart';
import 'package:flutter_pernit/features/purchase_invoices/presentation/screens/purchase_invoice_list_screen.dart';

void main() {
  setUp(() {
    sl.allowReassignment = true;
    if (sl.isRegistered<PurchaseInvoiceCubit>()) {
      sl.unregister<PurchaseInvoiceCubit>();
    }
    if (sl.isRegistered<InvoiceIntake>()) sl.unregister<InvoiceIntake>();
    sl.registerFactory<PurchaseInvoiceCubit>(
      () => PurchaseInvoiceCubit(
        _FakeLoadInvoices(),
        _FakeCreateInvoice(),
        _FakeUpdateInvoice(),
        _FakeDeleteInvoice(),
      ),
    );
    sl.registerSingleton<InvoiceIntake>(_FakeInvoiceIntake());
  });

  tearDown(() async {
    if (sl.isRegistered<PurchaseInvoiceCubit>()) {
      await sl.unregister<PurchaseInvoiceCubit>();
    }
    if (sl.isRegistered<InvoiceIntake>()) {
      await sl.unregister<InvoiceIntake>();
    }
  });

  testWidgets('pending receipts action sits at the bottom with a count badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(800, 600),
        builder: (_, _) => const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: PurchaseInvoiceListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final pendingAction = find.text('Receipts awaiting supplier invoices');
    expect(pendingAction, findsOneWidget);
    // Badge shows the pending-receipts count returned by the intake API.
    expect(find.text('3'), findsOneWidget);

    // The action is at the bottom of the screen, below the list,
    // while the external-invoice action stays at the top.
    final pendingY = tester.getCenter(pendingAction).dy;
    final externalY = tester
        .getCenter(find.text('Record external purchase invoice'))
        .dy;
    expect(pendingY, greaterThan(externalY));
    expect(pendingY, greaterThan(400));
  });
}

const _failure = Failure(
  code: FailureCode.unknown,
  messageKey: 'failureUnknown',
);

class _FakePurchaseRepo implements PurchaseInvoiceRepository {
  @override
  Future<ApiResult<List<PurchaseInvoice>>> fetchPurchaseInvoices({
    int page = 1,
    String? search,
    InvoiceStatus? status,
    InvoiceSyncStatus? syncStatus,
  }) async => ApiSuccess([]);
  @override
  Future<ApiResult<PurchaseInvoice>> fetchPurchaseInvoice(int id) async =>
      ApiFailure(_failure);
  @override
  Future<ApiResult<PurchaseInvoice>> createPurchaseInvoice(
    PurchaseInvoiceDraft draft,
  ) async => ApiFailure(_failure);
  @override
  Future<ApiResult<PurchaseInvoice>> updatePurchaseInvoice(
    int id,
    PurchaseInvoiceDraft draft,
  ) async => ApiFailure(_failure);
  @override
  Future<ApiResult<void>> deletePurchaseInvoice(int id) async =>
      ApiFailure(_failure);
}

class _FakeLoadInvoices extends LoadPurchaseInvoicesUseCase {
  _FakeLoadInvoices() : super(_FakePurchaseRepo());
  @override
  Future<ApiResult<List<PurchaseInvoice>>> call({
    int page = 1,
    String? search,
    InvoiceStatus? status,
    InvoiceSyncStatus? syncStatus,
  }) async => ApiSuccess([]);
}

class _FakeCreateInvoice extends CreatePurchaseInvoiceUseCase {
  _FakeCreateInvoice() : super(_FakePurchaseRepo());
  @override
  Future<ApiResult<PurchaseInvoice>> call(PurchaseInvoiceDraft draft) async =>
      ApiFailure(_failure);
}

class _FakeUpdateInvoice extends UpdatePurchaseInvoiceUseCase {
  _FakeUpdateInvoice() : super(_FakePurchaseRepo());
  @override
  Future<ApiResult<PurchaseInvoice>> call(
    int id,
    PurchaseInvoiceDraft draft,
  ) async => ApiFailure(_failure);
}

class _FakeDeleteInvoice extends DeletePurchaseInvoiceUseCase {
  _FakeDeleteInvoice() : super(_FakePurchaseRepo());
  @override
  Future<ApiResult<void>> call(int id) async => ApiFailure(_failure);
}

class _FakeInvoiceIntake extends InvoiceIntake {
  _FakeInvoiceIntake() : super(_FakeIntakeRepo());

  @override
  Future<ApiResult<PendingReceiptPage>> pending(int page) async =>
      ApiSuccess((rows: const [], hasMore: false, totalCount: 3));
}

class _FakeIntakeRepo implements InvoiceIntakeRepository {
  @override
  Future<ApiResult<PendingReceiptPage>> pending(int page) async =>
      ApiSuccess((rows: const [], hasMore: false, totalCount: 3));
  @override
  Future<ApiResult<int>> addExternal(
    ExternalInvoiceDraft draft,
    String key,
  ) async => ApiFailure(_failure);
  @override
  Future<ApiResult<int>> confirmReceipt(
    ReceiptInvoiceConfirmation draft,
    String key,
  ) async => ApiFailure(_failure);
  @override
  Future<ApiResult<int>> postExternalPurchase(
    int invoiceId,
    ExternalPurchaseAccount account,
  ) async => ApiFailure(_failure);
}
