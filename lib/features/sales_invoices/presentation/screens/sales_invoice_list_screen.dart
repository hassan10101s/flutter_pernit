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
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../domain/entities/sales_invoice.dart';
import '../bloc/sales_invoice_cubit.dart';
import '../bloc/sales_invoice_state.dart';
import '../bloc/sales_invoice_detail_cubit.dart';
import 'sales_invoice_detail_screen.dart';

class SalesInvoiceListScreen extends StatelessWidget {
  final bool embedded;

  const SalesInvoiceListScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesInvoiceCubit>()..load(),
      child: _SalesInvoiceListView(embedded: embedded),
    );
  }
}

class _SalesInvoiceListView extends StatefulWidget {
  final bool embedded;

  const _SalesInvoiceListView({required this.embedded});

  @override
  State<_SalesInvoiceListView> createState() => _SalesInvoiceListViewState();
}

class _SalesInvoiceListViewState extends State<_SalesInvoiceListView> {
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
      context.read<SalesInvoiceCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = BlocConsumer<SalesInvoiceCubit, SalesInvoiceState>(
      listener: (context, state) {
        if (state.failure != null) showFailure(context, state.failure!);
      },
      builder: (context, state) {
        return switch (state) {
          SalesInvoiceInitial() || SalesInvoiceLoading(items: []) =>
            const Center(child: CircularProgressIndicator()),
          SalesInvoiceFailure(:final items) when items.isEmpty =>
            PernitErrorView(
              message: FailureMessageLocalizer.messageForFailure(
                l10n,
                state.failure!,
              ),
              actionLabel: l10n.failureRetry,
              onRetry: () => context.read<SalesInvoiceCubit>().load(),
            ),
          _ => _buildBody(context, l10n, state),
        };
      },
    );

    final body = Column(
      children: [
        if (hasPermission(Permissions.addSalesInvoice))
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: PernitButton(
              label: l10n.externalSalesInvoice,
              icon: Icons.add_rounded,
              onPressed: () async {
                final created = await Navigator.pushNamed<bool>(
                  context,
                  Routes.externalSalesInvoice,
                );
                if (created == true && context.mounted) {
                  await context.read<SalesInvoiceCubit>().load();
                }
              },
            ),
          ),
        Expanded(child: list),
      ],
    );
    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: Text(l10n.salesInvoicesTitle)),
            body: body,
          );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    SalesInvoiceState state,
  ) {
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => context.read<SalesInvoiceCubit>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(12.r),
          children: [
            PernitEmptyState(
              icon: Icons.receipt_long_outlined,
              message: l10n.emptySalesInvoices,
            ),
          ],
        ),
      );
    }
    final isLoadingMore = state is SalesInvoiceLoadingMore;
    return RefreshIndicator(
      onRefresh: () async => context.read<SalesInvoiceCubit>().load(),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(12.r),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < state.items.length) {
            final invoice = state.items[index];
            return _SalesInvoiceTile(
              invoice: invoice,
              onTap: () => _openInvoice(context, invoice),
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
                    : () => context.read<SalesInvoiceCubit>().loadMore(),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openInvoice(BuildContext context, SalesInvoice invoice) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<SalesInvoiceDetailCubit>()..load(invoice.id),
          child: SalesInvoiceDetailScreen(invoiceId: invoice.id),
        ),
      ),
    );
    if (context.mounted) {
      await context.read<SalesInvoiceCubit>().load();
    }
  }
}

class _SalesInvoiceTile extends StatelessWidget {
  final SalesInvoice invoice;
  final VoidCallback onTap;

  const _SalesInvoiceTile({required this.invoice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        onTap: onTap,
        leading: MediaQuery.sizeOf(context).width >= 375
            ? const PernitIconDisc(Icons.request_quote_outlined)
            : null,
        title: Text(invoice.invoiceNo),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (invoice.productNames.isNotEmpty)
              Text(
                l10n.invoiceProducts(invoice.productNames.join('، ')),
                style: const TextStyle(
                  color: PernitColors.primaryDark,
                  fontSize: 12,
                ),
              ),
            Text(
              '${l10n.salesInvoiceCustomer}: ${invoice.customerName} | '
              '${l10n.salesInvoiceAmount}: ${invoice.totalAmount} '
              '${invoice.currencyCode}',
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PernitStatusBadge(
              label: _statusLabel(l10n, invoice.status),
              tone: invoice.status == 'posted'
                  ? PernitStatusBadgeTone.success
                  : PernitStatusBadgeTone.pending,
            ),
            if (invoice.invoiceDate != null)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(
                  '${invoice.invoiceDate!.day}/${invoice.invoiceDate!.month}/'
                  '${invoice.invoiceDate!.year}',
                  style: const TextStyle(
                    color: PernitColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    return switch (status) {
      'posted' => l10n.invoiceStatusPosted,
      'cancelled' => l10n.invoiceStatusCancelled,
      _ => l10n.invoiceStatusDraft,
    };
  }
}
