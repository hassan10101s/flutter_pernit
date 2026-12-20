import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/presentation/screens/payment_form_screen.dart';
import '../../domain/entities/purchase_invoice.dart';
import '../../domain/invoice_intake.dart';
import '../bloc/purchase_invoice_cubit.dart';
import '../bloc/purchase_invoice_state.dart';
import 'invoice_intake_screens.dart';
import 'purchase_invoice_detail_screen.dart';

class PurchaseInvoiceListScreen extends StatelessWidget {
  final bool embedded;

  const PurchaseInvoiceListScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PurchaseInvoiceCubit>()..load(),
      child: _PurchaseInvoiceListView(embedded: embedded),
    );
  }
}

class _PurchaseInvoiceListView extends StatefulWidget {
  final bool embedded;

  const _PurchaseInvoiceListView({required this.embedded});

  @override
  State<_PurchaseInvoiceListView> createState() =>
      _PurchaseInvoiceListViewState();
}

class _PurchaseInvoiceListViewState extends State<_PurchaseInvoiceListView> {
  final _scrollController = ScrollController();
  int? _pendingReceiptsCount;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if (hasPermission(Permissions.postPurchaseInvoice)) {
      _loadPendingReceiptsCount();
    }
  }

  /// عدد الاستلامات التي تنتظر فاتورة المورّد لعرضه كبادج على الزر.
  Future<void> _loadPendingReceiptsCount() async {
    try {
      final result = await sl<InvoiceIntake>().pending(1);
      if (!mounted) return;
      switch (result) {
        case ApiSuccess(:final data):
          setState(() => _pendingReceiptsCount = data.totalCount);
        case ApiFailure():
          break;
      }
    } on Object catch (_) {
      // البادج اختياري: غيابه لا يعطّل القائمة.
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// المتبقّي الفعلي: من الخادم إن وُجد، وإلا صافي الفاتورة كاملًا.
  String? _effectiveOutstanding(PurchaseInvoice invoice) {
    final outstanding = invoice.outstandingAmount;
    if (outstanding != null) return outstanding;
    return (ErpDecimal.tryParse(invoice.netAmount)?.isPositive ?? false)
        ? invoice.netAmount
        : null;
  }

  bool _canPaySupplier(PurchaseInvoice invoice) =>
      invoice.status == InvoiceStatus.posted &&
      hasPermission(Permissions.addPayment) &&
      (ErpDecimal.tryParse(_effectiveOutstanding(invoice) ?? '')?.isPositive ??
          false);

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PurchaseInvoiceCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = BlocConsumer<PurchaseInvoiceCubit, PurchaseInvoiceState>(
      listener: (context, state) {
        if (state.failure != null) showFailure(context, state.failure!);
      },
      builder: (context, state) {
        return switch (state) {
          PurchaseInvoiceInitial() || PurchaseInvoiceLoading(items: []) =>
            const Center(child: CircularProgressIndicator()),
          PurchaseInvoiceFailure(:final items) when items.isEmpty =>
            PernitErrorView(
              message: FailureMessageLocalizer.messageForFailure(
                l10n,
                state.failure!,
              ),
              actionLabel: l10n.failureRetry,
              onRetry: () => context.read<PurchaseInvoiceCubit>().load(),
            ),
          _ => _buildBody(context, l10n, state),
        };
      },
    );

    final body = Column(
      children: [
        if (hasPermission(Permissions.addPurchaseInvoice))
          _invoiceAction(
            l10n.externalPurchaseInvoice,
            Routes.externalPurchaseInvoice,
            Icons.add_rounded,
          ),
        Expanded(child: list),
        if (hasPermission(Permissions.postPurchaseInvoice))
          _pendingReceiptsAction(l10n),
      ],
    );
    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: Text(l10n.purchaseInvoicesTitle)),
            body: body,
          );
  }

  Widget _invoiceAction(String label, String route, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
    child: PernitButton(
      label: label,
      icon: icon,
      onPressed: () async {
        await Navigator.pushNamed(context, route);
        if (mounted) await context.read<PurchaseInvoiceCubit>().load();
      },
    ),
  );

  /// زر «استلامات تنتظر فاتورة المورّد» في أسفل القائمة، مع بادج بعددها.
  Widget _pendingReceiptsAction(AppLocalizations l10n) {
    final count = _pendingReceiptsCount ?? 0;
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
      child: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: PernitColors.danger,
        textColor: PernitColors.textInverse,
        alignment: AlignmentDirectional.topEnd,
        offset: Offset(10.w, -8.h),
        child: PernitButton(
          label: l10n.pendingPurchaseReceipts,
          icon: Icons.local_shipping_outlined,
          onPressed: () async {
            await Navigator.pushNamed(context, Routes.pendingPurchaseReceipts);
            if (!mounted) return;
            await context.read<PurchaseInvoiceCubit>().load();
            if (mounted) await _loadPendingReceiptsCount();
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    PurchaseInvoiceState state,
  ) {
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => context.read<PurchaseInvoiceCubit>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(12.r),
          children: [
            PernitEmptyState(
              icon: Icons.receipt_long_outlined,
              message: l10n.emptyPurchaseInvoices,
            ),
          ],
        ),
      );
    }
    final isLoadingMore = state is PurchaseInvoiceLoadingMore;
    return RefreshIndicator(
      onRefresh: () async => context.read<PurchaseInvoiceCubit>().load(),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(12.r),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < state.items.length) {
            final invoice = state.items[index];
            return _PurchaseInvoiceTile(
              invoice: invoice,
              onPay: _canPaySupplier(invoice)
                  ? () async {
                      final payment = await openInvoicePayment(
                        context,
                        invoiceId: invoice.id,
                        invoiceNo: invoice.invoiceNo,
                        invoiceType: 'purchase',
                        partyName: invoice.supplierName,
                        currencyCode: 'EGP',
                        outstandingAmount: _effectiveOutstanding(invoice),
                        canPost: hasPermission(Permissions.postPayment),
                      );
                      if (!context.mounted) return;
                      await context.read<PurchaseInvoiceCubit>().load();
                      if (payment?.status == PaymentStatus.posted &&
                          context.mounted) {
                        PernitFeedback.success(context, l10n.paymentPosted);
                      }
                    }
                  : null,
              onOpen: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) =>
                      PurchaseInvoiceDetailScreen(invoiceId: invoice.id),
                ),
              ),
              onPost:
                  invoice.isExternal &&
                      invoice.status == InvoiceStatus.draft &&
                      hasPermission(Permissions.postPurchaseInvoice)
                  ? () async {
                      final posted = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              PostExternalPurchaseScreen(invoice: invoice),
                        ),
                      );
                      if (posted == true && context.mounted) {
                        PernitFeedback.success(
                          context,
                          l10n.salesInvoicePosted,
                        );
                        await context.read<PurchaseInvoiceCubit>().load();
                      }
                    }
                  : null,
            );
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: PernitButton(
                label: l10n.rawWorkflowLoadMore,
                icon: Icons.expand_more_rounded,
                fullWidth: false,
                isLoading: isLoadingMore,
                onPressed: isLoadingMore
                    ? null
                    : () => context.read<PurchaseInvoiceCubit>().loadMore(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PurchaseInvoiceTile extends StatelessWidget {
  final PurchaseInvoice invoice;
  final VoidCallback onOpen;
  final VoidCallback? onPost;
  final VoidCallback? onPay;
  const _PurchaseInvoiceTile({
    required this.invoice,
    required this.onOpen,
    this.onPost,
    this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (statusLabel, tone) = switch (invoice.status) {
      InvoiceStatus.posted => (
        l10n.invoiceStatusPosted,
        PernitStatusBadgeTone.success,
      ),
      InvoiceStatus.draft => (
        l10n.invoiceStatusDraft,
        PernitStatusBadgeTone.pending,
      ),
      InvoiceStatus.cancelled => (
        l10n.invoiceStatusCancelled,
        PernitStatusBadgeTone.neutral,
      ),
      null => (null, PernitStatusBadgeTone.neutral),
    };
    final total =
        ErpDecimal.tryParse(invoice.netAmount)?.value ?? invoice.netAmount;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        leading: MediaQuery.sizeOf(context).width >= 375
            ? const PernitIconDisc(Icons.receipt_long_outlined)
            : null,
        title: Text(invoice.invoiceNo),
        onTap: onOpen,
        trailing: onPost == null
            ? const Icon(Icons.chevron_right_rounded)
            : IconButton(
                onPressed: onPost,
                tooltip: l10n.salesInvoicePost,
                icon: const Icon(Icons.check_circle_outline),
              ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (invoice.materialNames.isNotEmpty)
              Text(
                l10n.invoiceMaterials(invoice.materialNames.join('، ')),
                style: const TextStyle(
                  color: PernitColors.primaryDark,
                  fontSize: 12,
                ),
              ),
            if (invoice.externalReference case final reference?)
              Text(reference),
            Text(invoice.supplierName),
            Text('${l10n.purchaseInvoiceAmount}: $total EGP'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (statusLabel != null)
                  PernitStatusBadge(
                    label: statusLabel,
                    tone: tone,
                    minWidth: 0,
                  ),
                Text(
                  '${invoice.invoiceDate.day}/${invoice.invoiceDate.month}/${invoice.invoiceDate.year}',
                  style: const TextStyle(
                    color: PernitColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (onPay != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: onPay,
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(l10n.paymentPaySupplier),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
