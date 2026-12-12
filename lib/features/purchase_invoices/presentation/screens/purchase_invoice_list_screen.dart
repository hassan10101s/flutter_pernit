import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../domain/entities/purchase_invoice.dart';
import '../bloc/purchase_invoice_cubit.dart';
import '../bloc/purchase_invoice_state.dart';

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
    final body = BlocConsumer<PurchaseInvoiceCubit, PurchaseInvoiceState>(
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

    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: Text(l10n.purchaseInvoicesTitle)),
            body: body,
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
            return _PurchaseInvoiceTile(invoice: state.items[index]);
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
  const _PurchaseInvoiceTile({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        title: Text(invoice.invoiceNo),
        subtitle: Text(
          '${l10n.purchaseInvoiceSupplier}: ${invoice.supplierName} | ${l10n.purchaseInvoiceAmount}: ${invoice.totalAmount}',
        ),
        trailing: Text(
          '${invoice.invoiceDate.day}/${invoice.invoiceDate.month}/${invoice.invoiceDate.year}',
          style: const TextStyle(color: PernitColors.textMuted, fontSize: 12),
        ),
      ),
    );
  }
}
