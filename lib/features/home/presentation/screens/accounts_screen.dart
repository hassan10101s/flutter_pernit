import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import '../../../purchase_invoices/domain/entities/purchase_invoice.dart';
import '../../../purchase_invoices/presentation/bloc/purchase_invoice_cubit.dart';
import '../../../purchase_invoices/presentation/bloc/purchase_invoice_state.dart';
import '../../../sales_invoices/domain/entities/sales_invoice.dart';
import '../../../sales_invoices/presentation/bloc/sales_invoice_cubit.dart';
import '../../../sales_invoices/presentation/bloc/sales_invoice_state.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PurchaseInvoiceCubit>()..load()),
        BlocProvider(create: (_) => sl<SalesInvoiceCubit>()..load()),
      ],
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              color: PernitColors.surface,
              child: const TabBar(
                labelColor: PernitColors.primaryDark,
                unselectedLabelColor: PernitColors.textMuted,
                indicatorColor: PernitColors.primaryDark,
                tabs: [
                  Tab(text: 'مشتريات'),
                  Tab(text: 'مبيعات'),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [_PurchaseAccountsTab(), _SalesAccountsTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double _parseAmount(String? value) {
  if (value == null || value.trim().isEmpty) return 0;
  return double.tryParse(value.trim()) ?? 0;
}

String _formatMoney(double value) => NumberFormat('#,##0.00').format(value);

class _PurchaseAccountsTab extends StatelessWidget {
  const _PurchaseAccountsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PurchaseInvoiceCubit, PurchaseInvoiceState>(
      builder: (context, state) {
        if (state is PurchaseInvoiceLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final invoices = state.items;
        final bySupplier = <int, List<PurchaseInvoice>>{};
        for (final inv in invoices) {
          bySupplier.putIfAbsent(inv.supplier, () => []).add(inv);
        }

        double grandTotal = 0;
        double grandRemaining = 0;
        for (final inv in invoices) {
          final total = _parseAmount(inv.netAmount);
          final remaining = _parseAmount(inv.outstandingAmount);
          grandTotal += total;
          grandRemaining += remaining;
        }
        final grandPaid = (grandTotal - grandRemaining).clamp(
          0.0,
          double.infinity,
        );

        return RefreshIndicator(
          onRefresh: () => context.read<PurchaseInvoiceCubit>().load(),
          child: ListView(
            padding: EdgeInsets.all(14.r),
            children: [
              _AccountsSummaryCard(
                totalLabel: 'إجمالي المشتريات',
                totalAmount: grandTotal,
                paidLabel: 'إجمالي المدفوع',
                paidAmount: grandPaid,
                remainingAmount: grandRemaining,
              ),
              SizedBox(height: 12.h),
              if (bySupplier.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('لا توجد فواتير مشتريات'),
                  ),
                )
              else
                for (final entry in bySupplier.entries) ...[
                  _ClientAccountCard(
                    name: entry.value.first.supplierName,
                    invoicesCount: entry.value.length,
                    total: entry.value.fold(
                      0,
                      (sum, i) => sum + _parseAmount(i.netAmount),
                    ),
                    remaining: entry.value.fold(
                      0,
                      (sum, i) => sum + _parseAmount(i.outstandingAmount),
                    ),
                    balanceLabel: 'عليه / مستحق',
                    onHistoryPressed: () => _showPurchaseHistory(
                      context,
                      entry.value.first.supplierName,
                      entry.value,
                    ),
                  ),
                  SizedBox(height: 10.h),
                ],
            ],
          ),
        );
      },
    );
  }

  void _showPurchaseHistory(
    BuildContext context,
    String supplierName,
    List<PurchaseInvoice> invoices,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (ctx) => _InvoiceHistorySheet(
        title: 'سجل مشتريات: $supplierName',
        items: [
          for (final inv in invoices)
            _InvoiceHistoryItem(
              invoiceNo: inv.invoiceNo,
              date: inv.invoiceDate,
              total: _parseAmount(inv.netAmount),
              paid:
                  (_parseAmount(inv.netAmount) -
                          _parseAmount(inv.outstandingAmount))
                      .clamp(0.0, double.infinity),
              remaining: _parseAmount(inv.outstandingAmount),
            ),
        ],
      ),
    );
  }
}

class _SalesAccountsTab extends StatelessWidget {
  const _SalesAccountsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesInvoiceCubit, SalesInvoiceState>(
      builder: (context, state) {
        if (state is SalesInvoiceLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final invoices = state.items;
        final byCustomer = <int, List<SalesInvoice>>{};
        for (final inv in invoices) {
          byCustomer.putIfAbsent(inv.customer, () => []).add(inv);
        }

        double grandTotal = 0;
        double grandPaid = 0;
        double grandRemaining = 0;
        for (final inv in invoices) {
          final total = _parseAmount(inv.netAmount);
          final remaining = _parseAmount(inv.outstandingAmount);
          final paid = inv.paidAmount != null
              ? _parseAmount(inv.paidAmount)
              : (total - remaining).clamp(0.0, double.infinity);
          grandTotal += total;
          grandPaid += paid;
          grandRemaining += remaining;
        }

        return RefreshIndicator(
          onRefresh: () => context.read<SalesInvoiceCubit>().load(),
          child: ListView(
            padding: EdgeInsets.all(14.r),
            children: [
              _AccountsSummaryCard(
                totalLabel: 'إجمالي المبيعات',
                totalAmount: grandTotal,
                paidLabel: 'إجمالي المحصّل',
                paidAmount: grandPaid,
                remainingAmount: grandRemaining,
              ),
              SizedBox(height: 12.h),
              if (byCustomer.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('لا توجد فواتير مبيعات'),
                  ),
                )
              else
                for (final entry in byCustomer.entries) ...[
                  _ClientAccountCard(
                    name: entry.value.first.customerName,
                    invoicesCount: entry.value.length,
                    total: entry.value.fold(
                      0,
                      (sum, i) => sum + _parseAmount(i.netAmount),
                    ),
                    remaining: entry.value.fold(
                      0,
                      (sum, i) => sum + _parseAmount(i.outstandingAmount),
                    ),
                    balanceLabel: 'له / متبقي',
                    onHistoryPressed: () => _showSalesHistory(
                      context,
                      entry.value.first.customerName,
                      entry.value,
                    ),
                  ),
                  SizedBox(height: 10.h),
                ],
            ],
          ),
        );
      },
    );
  }

  void _showSalesHistory(
    BuildContext context,
    String customerName,
    List<SalesInvoice> invoices,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      builder: (ctx) => _InvoiceHistorySheet(
        title: 'سجل مبيعات: $customerName',
        items: [
          for (final inv in invoices)
            _InvoiceHistoryItem(
              invoiceNo: inv.invoiceNo,
              date: inv.invoiceDate,
              total: _parseAmount(inv.netAmount),
              paid: inv.paidAmount != null
                  ? _parseAmount(inv.paidAmount)
                  : (_parseAmount(inv.netAmount) -
                            _parseAmount(inv.outstandingAmount))
                        .clamp(0.0, double.infinity),
              remaining: _parseAmount(inv.outstandingAmount),
            ),
        ],
      ),
    );
  }
}

class _AccountsSummaryCard extends StatelessWidget {
  final String totalLabel;
  final double totalAmount;
  final String paidLabel;
  final double paidAmount;
  final double remainingAmount;

  const _AccountsSummaryCard({
    required this.totalLabel,
    required this.totalAmount,
    required this.paidLabel,
    required this.paidAmount,
    required this.remainingAmount,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: PernitColors.primaryDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              label: totalLabel,
              value: _formatMoney(totalAmount),
              text: text,
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              label: paidLabel,
              value: _formatMoney(paidAmount),
              text: text,
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              label: 'المتبقي',
              value: _formatMoney(remainingAmount),
              text: text,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final TextTheme text;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.labelSmall?.copyWith(color: PernitColors.primarySurface),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: text.titleSmall?.copyWith(color: PernitColors.textInverse),
        ),
      ],
    );
  }
}

class _ClientAccountCard extends StatelessWidget {
  final String name;
  final int invoicesCount;
  final double total;
  final double remaining;
  final String balanceLabel;
  final VoidCallback onHistoryPressed;

  const _ClientAccountCard({
    required this.name,
    required this.invoicesCount,
    required this.total,
    required this.remaining,
    required this.balanceLabel,
    required this.onHistoryPressed,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final paid = (total - remaining).clamp(0.0, double.infinity);
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const PernitIconDisc(Icons.person_outline_rounded, size: 36),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: text.titleSmall),
                    Text(
                      '$invoicesCount فاتورة',
                      style: text.labelSmall?.copyWith(
                        color: PernitColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onHistoryPressed,
                icon: const Icon(Icons.history_rounded, size: 18),
                label: const Text('سجل'),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              Expanded(
                child: _ClientStat(
                  label: 'الإجمالي',
                  value: _formatMoney(total),
                ),
              ),
              Expanded(
                child: _ClientStat(
                  label: 'المحصّل / المدفوع',
                  value: _formatMoney(paid),
                  color: PernitColors.successInk,
                ),
              ),
              Expanded(
                child: _ClientStat(
                  label: balanceLabel,
                  value: _formatMoney(remaining),
                  color: remaining > 0
                      ? PernitColors.amberDark
                      : PernitColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClientStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _ClientStat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.labelSmall?.copyWith(color: PernitColors.textMuted),
        ),
        const SizedBox(height: 2),
        Text(value, style: text.titleSmall?.copyWith(color: color)),
      ],
    );
  }
}

class _InvoiceHistoryItem {
  final String invoiceNo;
  final DateTime? date;
  final double total;
  final double paid;
  final double remaining;

  const _InvoiceHistoryItem({
    required this.invoiceNo,
    required this.date,
    required this.total,
    required this.paid,
    required this.remaining,
  });
}

class _InvoiceHistorySheet extends StatelessWidget {
  final String title;
  final List<_InvoiceHistoryItem> items;

  const _InvoiceHistorySheet({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (ctx, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text(title, style: text.titleMedium)),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              controller: controller,
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (ctx, index) {
                final item = items[index];
                final dateText = item.date != null
                    ? DateFormat('yyyy-MM-dd').format(item.date!)
                    : '-';
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PernitColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: PernitColors.borderMuted),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(item.invoiceNo, style: text.titleSmall),
                          ),
                          Text(
                            dateText,
                            style: text.labelSmall?.copyWith(
                              color: PernitColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _ClientStat(
                              label: 'الإجمالي',
                              value: _formatMoney(item.total),
                            ),
                          ),
                          Expanded(
                            child: _ClientStat(
                              label: 'المدفوع / المحصّل',
                              value: _formatMoney(item.paid),
                              color: PernitColors.successInk,
                            ),
                          ),
                          Expanded(
                            child: _ClientStat(
                              label: 'المتبقي',
                              value: _formatMoney(item.remaining),
                              color: item.remaining > 0
                                  ? PernitColors.amberDark
                                  : PernitColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
