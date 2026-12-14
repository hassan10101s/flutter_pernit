import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/constants/permissions.dart';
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
import '../../domain/entities/purchase_invoice.dart';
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

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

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
        if (hasPermission(Permissions.postPurchaseInvoice))
          _invoiceAction(
            l10n.pendingPurchaseReceipts,
            Routes.pendingPurchaseReceipts,
            Icons.local_shipping_outlined,
          ),
        if (hasPermission(Permissions.addPurchaseInvoice))
          _invoiceAction(
            l10n.externalPurchaseInvoice,
            Routes.externalPurchaseInvoice,
            Icons.add_rounded,
          ),
        Expanded(child: list),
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
  const _PurchaseInvoiceTile({
    required this.invoice,
    required this.onOpen,
    this.onPost,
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
          ],
        ),
      ),
    );
  }
}
