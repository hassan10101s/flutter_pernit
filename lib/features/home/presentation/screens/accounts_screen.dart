import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import '../../../purchase_invoices/domain/entities/purchase_invoice.dart';
import '../../../purchase_invoices/presentation/bloc/purchase_invoice_cubit.dart';
import '../../../purchase_invoices/presentation/bloc/purchase_invoice_state.dart';
import '../../../purchase_invoices/presentation/screens/purchase_invoice_detail_screen.dart';
import '../../../sales_invoices/domain/entities/sales_invoice.dart';
import '../../../sales_invoices/presentation/bloc/sales_invoice_cubit.dart';
import '../../../sales_invoices/presentation/bloc/sales_invoice_detail_cubit.dart';
import '../../../sales_invoices/presentation/bloc/sales_invoice_state.dart';
import '../../../sales_invoices/presentation/screens/sales_invoice_detail_screen.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PurchaseInvoiceCubit>()..load()),
        BlocProvider(create: (_) => sl<SalesInvoiceCubit>()..load()),
      ],
      child: const DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _AccountsTabBar(),
            Expanded(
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

/// شريط التبويبات بأسماء واضحة لاتجاه كل حساب.
class _AccountsTabBar extends StatelessWidget {
  const _AccountsTabBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: PernitColors.surface,
      child: const TabBar(
        labelColor: PernitColors.primaryDark,
        unselectedLabelColor: PernitColors.textMuted,
        indicatorColor: PernitColors.primaryDark,
        tabs: [
          Tab(
            icon: Icon(Icons.local_shipping_outlined, size: 20),
            text: 'حسابات المورّدين',
          ),
          Tab(
            icon: Icon(Icons.people_outline_rounded, size: 20),
            text: 'حسابات العملاء',
          ),
        ],
      ),
    );
  }
}

double _parseAmount(String? value) {
  if (value == null || value.trim().isEmpty) return 0;
  return double.tryParse(value.trim()) ?? 0;
}

String _formatMoney(double value) => NumberFormat('#,##0.##').format(value);

String _formatDate(DateTime? date) =>
    date == null ? 'بدون تاريخ' : DateFormat('dd/MM/yyyy').format(date);

/// حالة السداد/التحصيل المستنتجة من مبالغ الفاتورة نفسها.
enum _PaymentState { settled, partial, unpaid, draft, cancelled }

extension _PaymentStatePresentation on _PaymentState {
  /// [isSales] يغيّر الصياغة: تحصيل للعميل، سداد للمورّد.
  String label({required bool isSales}) => switch (this) {
    _PaymentState.settled => isSales ? 'مُحصّلة بالكامل' : 'مسدّدة بالكامل',
    _PaymentState.partial => isSales ? 'تحصيل جزئي' : 'سداد جزئي',
    _PaymentState.unpaid => isSales ? 'في انتظار التحصيل' : 'في انتظار السداد',
    _PaymentState.draft => 'مسودة',
    _PaymentState.cancelled => 'ملغية',
  };

  PernitStatusBadgeTone get tone => switch (this) {
    _PaymentState.settled => PernitStatusBadgeTone.success,
    _PaymentState.partial => PernitStatusBadgeTone.pending,
    _PaymentState.unpaid => PernitStatusBadgeTone.danger,
    _PaymentState.draft ||
    _PaymentState.cancelled => PernitStatusBadgeTone.neutral,
  };

  Color get barColor => switch (this) {
    _PaymentState.settled => PernitColors.successInk,
    _PaymentState.partial => PernitColors.amberDark,
    _PaymentState.unpaid => PernitColors.danger,
    _PaymentState.draft || _PaymentState.cancelled => PernitColors.textSubtle,
  };

  IconData get icon => switch (this) {
    _PaymentState.settled => Icons.check_circle_outline_rounded,
    _PaymentState.partial => Icons.pie_chart_outline_rounded,
    _PaymentState.unpaid => Icons.hourglass_empty_rounded,
    _PaymentState.draft => Icons.edit_note_rounded,
    _PaymentState.cancelled => Icons.cancel_outlined,
  };
}

/// صورة موحّدة لفاتورة (بيع أو شراء) لعرضها في الحسابات بلا تكرار.
class _AccountInvoice {
  final int id;
  final String invoiceNo;
  final DateTime? date;
  final double total;
  final double paid;
  final double remaining;
  final String documentStatusLabel;
  final _PaymentState paymentState;
  final String? currencyCode;

  const _AccountInvoice({
    required this.id,
    required this.invoiceNo,
    required this.date,
    required this.total,
    required this.paid,
    required this.remaining,
    required this.documentStatusLabel,
    required this.paymentState,
    this.currencyCode,
  });

  double get paidPercent =>
      total <= 0 ? 0 : (paid / total).clamp(0.0, 1.0) * 100;

  String get currencySuffix =>
      currencyCode == null || currencyCode!.trim().isEmpty
      ? ''
      : ' ${currencyCode!.trim()}';
}

_PaymentState _paymentState({
  required double total,
  required double paid,
  required double remaining,
  required bool isDraft,
  required bool isCancelled,
}) {
  if (isCancelled) return _PaymentState.cancelled;
  if (isDraft) return _PaymentState.draft;
  if (remaining <= 0.005) return _PaymentState.settled;
  if (paid > 0.005) return _PaymentState.partial;
  return _PaymentState.unpaid;
}

_AccountInvoice _fromSales(SalesInvoice invoice) {
  final total = _parseAmount(invoice.netAmount);
  // عند غياب المتبقّي من الخادم نفترض أن كامل الفاتورة ما زال مستحقًا،
  // ولا ندّعي سدادًا لم يُبلَّغ عنه.
  final remaining = invoice.outstandingAmount == null
      ? total
      : _parseAmount(invoice.outstandingAmount);
  final paid = invoice.paidAmount != null
      ? _parseAmount(invoice.paidAmount)
      : (total - remaining).clamp(0.0, double.infinity);
  final documentStatus = switch (invoice.status) {
    'posted' => 'مرحّلة',
    'cancelled' => 'ملغية',
    _ => 'مسودة',
  };
  return _AccountInvoice(
    id: invoice.id,
    invoiceNo: invoice.invoiceNo,
    date: invoice.invoiceDate,
    total: total,
    paid: paid,
    remaining: remaining,
    documentStatusLabel: documentStatus,
    paymentState: _paymentState(
      total: total,
      paid: paid,
      remaining: remaining,
      isDraft: invoice.status != 'posted' && invoice.status != 'cancelled',
      isCancelled: invoice.status == 'cancelled',
    ),
    currencyCode: invoice.currencyCode,
  );
}

_AccountInvoice _fromPurchase(PurchaseInvoice invoice) {
  final total = _parseAmount(invoice.netAmount);
  final remaining = invoice.outstandingAmount == null
      ? total
      : _parseAmount(invoice.outstandingAmount);
  final paid = (total - remaining).clamp(0.0, double.infinity);
  final documentStatus = switch (invoice.status) {
    InvoiceStatus.posted => 'مرحّلة',
    InvoiceStatus.cancelled => 'ملغية',
    InvoiceStatus.draft => 'مسودة',
    null => 'بدون حالة',
  };
  return _AccountInvoice(
    id: invoice.id,
    invoiceNo: invoice.invoiceNo,
    date: invoice.invoiceDate,
    total: total,
    paid: paid,
    remaining: remaining,
    documentStatusLabel: documentStatus,
    paymentState: _paymentState(
      total: total,
      paid: paid,
      remaining: remaining,
      isDraft: invoice.status == InvoiceStatus.draft,
      isCancelled: invoice.status == InvoiceStatus.cancelled,
    ),
  );
}

/// تجميع فواتير عميل/مورّد واحد مع كل ما يحتاجه العرض.
class _PartyAccount {
  final String name;
  final List<_AccountInvoice> invoices;

  const _PartyAccount({required this.name, required this.invoices});

  double get total => invoices.fold(0, (sum, i) => sum + i.total);
  double get paid => invoices.fold(0, (sum, i) => sum + i.paid);
  double get remaining => invoices.fold(0, (sum, i) => sum + i.remaining);

  int countOf(_PaymentState state) =>
      invoices.where((i) => i.paymentState == state).length;

  bool get isSettled => remaining <= 0.005 && invoices.isNotEmpty;

  DateTime? get lastInvoiceDate {
    DateTime? latest;
    for (final invoice in invoices) {
      final date = invoice.date;
      if (date != null && (latest == null || date.isAfter(latest))) {
        latest = date;
      }
    }
    return latest;
  }

  double get paidPercent =>
      total <= 0 ? 0 : (paid / total).clamp(0.0, 1.0) * 100;
}

List<_PartyAccount> _groupByParty(
  Iterable<({String name, _AccountInvoice invoice})> entries,
) {
  final byName = <String, List<_AccountInvoice>>{};
  for (final entry in entries) {
    byName.putIfAbsent(entry.name, () => []).add(entry.invoice);
  }
  final accounts = [
    for (final entry in byName.entries)
      _PartyAccount(name: entry.key, invoices: entry.value),
  ];
  // الأكبر رصيدًا مستحقًا أولًا حتى لا تضيع الفواتير المعلّقة في آخر القائمة.
  accounts.sort((a, b) {
    final byRemaining = b.remaining.compareTo(a.remaining);
    return byRemaining != 0 ? byRemaining : a.name.compareTo(b.name);
  });
  return accounts;
}

class _PurchaseAccountsTab extends StatefulWidget {
  const _PurchaseAccountsTab();

  @override
  State<_PurchaseAccountsTab> createState() => _PurchaseAccountsTabState();
}

class _PurchaseAccountsTabState extends State<_PurchaseAccountsTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PurchaseInvoiceCubit, PurchaseInvoiceState>(
      builder: (context, state) {
        if (state is PurchaseInvoiceLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = _groupByParty(_purchaseEntries(state.items));
        final parties = _filterParties(all, _query);
        final sortedInvoices = state.items.map(_fromPurchase).toList()
          ..sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );

        return RefreshIndicator(
          onRefresh: () => context.read<PurchaseInvoiceCubit>().load(),
          child: ListView(
            padding: EdgeInsets.all(14.r),
            children: [
              _AccountsSummaryCard(
                isSales: false,
                totalLabel: 'إجمالي المشتريات',
                totalAmount: _sum(sortedInvoices, (i) => i.total),
                paidLabel: 'تم سداده',
                paidAmount: _sum(sortedInvoices, (i) => i.paid),
                remainingLabel: 'المتبقّي سداده',
                remainingAmount: _sum(sortedInvoices, (i) => i.remaining),
                invoices: sortedInvoices,
                partiesCount: all.length,
              ),
              SizedBox(height: 12.h),
              _AccountsSearchField(
                controller: _searchController,
                hintText: 'ابحث باسم المورّد…',
                onChanged: (value) => setState(() => _query = value),
              ),
              SizedBox(height: 12.h),
              if (state.items.isEmpty)
                _AccountsEmptyState(text: 'لا توجد فواتير مشتريات بعد')
              else if (parties.isEmpty)
                _AccountsEmptyState(text: 'لا يوجد مورّد مطابق لبحثك «$_query»')
              else
                for (final party in parties) ...[
                  _ClientAccountCard(
                    party: party,
                    isSales: false,
                    remainingLabel: 'المتبقّي للمورّد',
                    paidLabel: 'المدفوع له',
                    onHistoryPressed: () => _showHistory(
                      context,
                      title: 'سجل مشتريات: ${party.name}',
                      isSales: false,
                      party: party,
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

  Iterable<({String name, _AccountInvoice invoice})> _purchaseEntries(
    List<PurchaseInvoice> items,
  ) =>
      items.map((inv) => (name: inv.supplierName, invoice: _fromPurchase(inv)));

  void _showHistory(
    BuildContext context, {
    required String title,
    required bool isSales,
    required _PartyAccount party,
  }) => _showInvoiceHistory(
    context,
    title: title,
    isSales: isSales,
    party: party,
  );
}

class _SalesAccountsTab extends StatefulWidget {
  const _SalesAccountsTab();

  @override
  State<_SalesAccountsTab> createState() => _SalesAccountsTabState();
}

class _SalesAccountsTabState extends State<_SalesAccountsTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SalesInvoiceCubit, SalesInvoiceState>(
      builder: (context, state) {
        if (state is SalesInvoiceLoading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = _groupByParty(
          state.items.map(
            (inv) => (name: inv.customerName, invoice: _fromSales(inv)),
          ),
        );
        final parties = _filterParties(all, _query);
        final sortedInvoices = state.items.map(_fromSales).toList()
          ..sort(
            (a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)),
          );

        return RefreshIndicator(
          onRefresh: () => context.read<SalesInvoiceCubit>().load(),
          child: ListView(
            padding: EdgeInsets.all(14.r),
            children: [
              _AccountsSummaryCard(
                isSales: true,
                totalLabel: 'إجمالي المبيعات',
                totalAmount: _sum(sortedInvoices, (i) => i.total),
                paidLabel: 'تم تحصيله',
                paidAmount: _sum(sortedInvoices, (i) => i.paid),
                remainingLabel: 'المتبقّي تحصيله',
                remainingAmount: _sum(sortedInvoices, (i) => i.remaining),
                invoices: sortedInvoices,
                partiesCount: all.length,
              ),
              SizedBox(height: 12.h),
              _AccountsSearchField(
                controller: _searchController,
                hintText: 'ابحث باسم العميل…',
                onChanged: (value) => setState(() => _query = value),
              ),
              SizedBox(height: 12.h),
              if (state.items.isEmpty)
                _AccountsEmptyState(text: 'لا توجد فواتير مبيعات بعد')
              else if (parties.isEmpty)
                _AccountsEmptyState(text: 'لا يوجد عميل مطابق لبحثك «$_query»')
              else
                for (final party in parties) ...[
                  _ClientAccountCard(
                    party: party,
                    isSales: true,
                    remainingLabel: 'المتبقّي على العميل',
                    paidLabel: 'المحصّل منه',
                    onHistoryPressed: () => _showInvoiceHistory(
                      context,
                      title: 'سجل مبيعات: ${party.name}',
                      isSales: true,
                      party: party,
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
}

double _sum(
  List<_AccountInvoice> invoices,
  double Function(_AccountInvoice) pick,
) => invoices.fold(0, (sum, i) => sum + pick(i));

List<_PartyAccount> _filterParties(List<_PartyAccount> parties, String query) {
  final normalized = query.trim();
  if (normalized.isEmpty) return parties;
  return parties
      .where((party) => party.name.contains(normalized))
      .toList(growable: false);
}

void _showInvoiceHistory(
  BuildContext context, {
  required String title,
  required bool isSales,
  required _PartyAccount party,
}) {
  final sorted = [...party.invoices]
    ..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (ctx) => _InvoiceHistorySheet(
      title: title,
      isSales: isSales,
      party: party,
      items: sorted,
      onOpenInvoice: (item) {
        Navigator.pop(ctx);
        _openAccountInvoice(context, item, isSales: isSales);
      },
    ),
  );
}

/// فتح الفاتورة نفسها كما تُفتح من قوائم الفواتير.
Future<void> _openAccountInvoice(
  BuildContext context,
  _AccountInvoice item, {
  required bool isSales,
}) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => isSales
          ? BlocProvider(
              create: (_) => sl<SalesInvoiceDetailCubit>()..load(item.id),
              child: SalesInvoiceDetailScreen(invoiceId: item.id),
            )
          : PurchaseInvoiceDetailScreen(invoiceId: item.id),
    ),
  );
  if (!context.mounted) return;
  if (isSales) {
    await context.read<SalesInvoiceCubit>().load();
  } else {
    await context.read<PurchaseInvoiceCubit>().load();
  }
}

/// حقل بحث فوري باسم العميل/المورّد.
class _AccountsSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  const _AccountsSearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: PernitColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: PernitColors.borderMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: PernitColors.borderMuted),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      ),
    );
  }
}

class _AccountsEmptyState extends StatelessWidget {
  final String text;

  const _AccountsEmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 16.w),
      child: Column(
        children: [
          const PernitIconDisc(Icons.receipt_long_outlined, size: 52),
          SizedBox(height: 12.h),
          Text(
            text,
            textAlign: TextAlign.center,
            style: textTheme.titleSmall?.copyWith(
              color: PernitColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountsSummaryCard extends StatelessWidget {
  final bool isSales;
  final String totalLabel;
  final double totalAmount;
  final String paidLabel;
  final double paidAmount;
  final String remainingLabel;
  final double remainingAmount;
  final List<_AccountInvoice> invoices;
  final int partiesCount;

  const _AccountsSummaryCard({
    required this.isSales,
    required this.totalLabel,
    required this.totalAmount,
    required this.paidLabel,
    required this.paidAmount,
    required this.remainingLabel,
    required this.remainingAmount,
    required this.invoices,
    required this.partiesCount,
  });

  int _countOf(_PaymentState state) =>
      invoices.where((i) => i.paymentState == state).length;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final settled = _countOf(_PaymentState.settled);
    final partial = _countOf(_PaymentState.partial);
    final unpaid = _countOf(_PaymentState.unpaid);
    final paidPercent = totalAmount <= 0
        ? 0.0
        : (paidAmount / totalAmount).clamp(0.0, 1.0) * 100;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: PernitColors.primaryDark,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isSales ? 'ملخص حسابات العملاء' : 'ملخص حسابات المورّدين',
                  style: text.titleSmall?.copyWith(
                    color: PernitColors.textInverse,
                  ),
                ),
              ),
              Text(
                '${invoices.length} فاتورة • $partiesCount ${isSales ? 'عميل' : 'مورّد'}',
                style: text.labelSmall?.copyWith(
                  color: PernitColors.primarySurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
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
                  label: remainingLabel,
                  value: _formatMoney(remainingAmount),
                  text: text,
                  valueColor: remainingAmount > 0
                      ? PernitColors.warning
                      : PernitColors.liveDot,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          _PaymentProgressBar(
            percent: paidPercent,
            color: PernitColors.liveDot,
            backgroundColor: PernitColors.primarySurface.withValues(
              alpha: 0.25,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Text(
                'نسبة ${isSales ? 'التحصيل' : 'السداد'}: ${_formatMoney(paidPercent)}٪',
                style: text.labelSmall?.copyWith(
                  color: PernitColors.primarySurface,
                ),
              ),
              const Spacer(),
              Text(
                [
                  if (settled > 0)
                    '${isSales ? 'مُحصّلة' : 'مسدّدة'}: $settled',
                  if (partial > 0) 'جزئية: $partial',
                  if (unpaid > 0) 'لم تُسوَّ بعد: $unpaid',
                ].join(' • '),
                style: text.labelSmall?.copyWith(
                  color: PernitColors.primarySurface,
                ),
              ),
            ],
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
  final Color? valueColor;

  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.text,
    this.valueColor,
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
          style: text.titleSmall?.copyWith(
            color: valueColor ?? PernitColors.textInverse,
          ),
        ),
      ],
    );
  }
}

class _PaymentProgressBar extends StatelessWidget {
  final double percent;
  final Color color;
  final Color? backgroundColor;

  const _PaymentProgressBar({
    required this.percent,
    required this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: (percent / 100).clamp(0.0, 1.0),
        minHeight: 8,
        color: color,
        backgroundColor: backgroundColor ?? PernitColors.borderSoft,
      ),
    );
  }
}

class _ClientAccountCard extends StatelessWidget {
  final _PartyAccount party;
  final bool isSales;
  final String remainingLabel;
  final String paidLabel;
  final VoidCallback onHistoryPressed;

  const _ClientAccountCard({
    required this.party,
    required this.isSales,
    required this.remainingLabel,
    required this.paidLabel,
    required this.onHistoryPressed,
  });

  String get _breakdown {
    final parts = <String>[
      if (party.countOf(_PaymentState.settled) > 0)
        '${isSales ? 'مُحصّلة' : 'مسدّدة'} ${party.countOf(_PaymentState.settled)}',
      if (party.countOf(_PaymentState.partial) > 0)
        'جزئية ${party.countOf(_PaymentState.partial)}',
      if (party.countOf(_PaymentState.unpaid) > 0)
        'قيد الانتظار ${party.countOf(_PaymentState.unpaid)}',
      if (party.countOf(_PaymentState.draft) > 0)
        'مسودة ${party.countOf(_PaymentState.draft)}',
      if (party.countOf(_PaymentState.cancelled) > 0)
        'ملغية ${party.countOf(_PaymentState.cancelled)}',
    ];
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(14.r),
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
              PernitIconDisc(
                isSales
                    ? Icons.person_outline_rounded
                    : Icons.local_shipping_outlined,
                size: 40,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      party.name,
                      style: text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${party.invoices.length} فاتورة'
                      '${party.lastInvoiceDate != null ? ' • آخر فاتورة ${_formatDate(party.lastInvoiceDate)}' : ''}',
                      style: text.labelSmall?.copyWith(
                        color: PernitColors.textMuted,
                      ),
                    ),
                    if (_breakdown.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        _breakdown,
                        style: text.labelSmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PernitStatusBadge(
                label: party.isSettled
                    ? (isSales ? 'حساب خالص' : 'لا مستحقات')
                    : (isSales ? 'يوجد متبقٍّ' : 'يوجد مستحق'),
                tone: party.isSettled
                    ? PernitStatusBadgeTone.success
                    : PernitStatusBadgeTone.pending,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _PaymentProgressBar(
            percent: party.paidPercent,
            color: party.isSettled
                ? PernitColors.successInk
                : PernitColors.amberDark,
          ),
          SizedBox(height: 4.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'تم ${isSales ? 'تحصيل' : 'سداد'} ${_formatMoney(party.paidPercent)}٪ من الإجمالي',
              style: text.labelSmall?.copyWith(color: PernitColors.textMuted),
            ),
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: _AccountStat(
                  label: 'إجمالي الفواتير',
                  value: _formatMoney(party.total),
                ),
              ),
              Expanded(
                child: _AccountStat(
                  label: paidLabel,
                  value: _formatMoney(party.paid),
                  valueColor: PernitColors.successInk,
                ),
              ),
              Expanded(
                child: _AccountStat(
                  label: remainingLabel,
                  value: _formatMoney(party.remaining),
                  valueColor: party.remaining > 0
                      ? PernitColors.amberDark
                      : PernitColors.textMuted,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: onHistoryPressed,
              icon: const Icon(Icons.history_rounded, size: 18),
              label: Text(
                isSales ? 'عرض سجل فواتير العميل' : 'عرض سجل فواتير المورّد',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _AccountStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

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
        Text(value, style: text.titleSmall?.copyWith(color: valueColor)),
      ],
    );
  }
}

class _InvoiceHistorySheet extends StatelessWidget {
  final String title;
  final bool isSales;
  final _PartyAccount party;
  final List<_AccountInvoice> items;
  final ValueChanged<_AccountInvoice> onOpenInvoice;

  const _InvoiceHistorySheet({
    required this.title,
    required this.isSales,
    required this.party,
    required this.items,
    required this.onOpenInvoice,
  });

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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium),
                      SizedBox(height: 4.h),
                      Text(
                        '${party.invoices.length} فاتورة • إجمالي ${_formatMoney(party.total)}'
                        ' • ${isSales ? 'المحصّل' : 'المدفوع'} ${_formatMoney(party.paid)}'
                        ' • ${isSales ? 'المتبقّي على العميل' : 'المتبقّي للمورّد'} ${_formatMoney(party.remaining)}',
                        style: text.labelSmall?.copyWith(
                          color: PernitColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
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
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (ctx, index) => _InvoiceHistoryTile(
                item: items[index],
                isSales: isSales,
                onTap: () => onOpenInvoice(items[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InvoiceHistoryTile extends StatelessWidget {
  final _AccountInvoice item;
  final bool isSales;
  final VoidCallback onTap;

  const _InvoiceHistoryTile({
    required this.item,
    required this.isSales,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final state = item.paymentState;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: PernitColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PernitColors.borderMuted),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(state.icon, size: 20, color: state.barColor),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'فاتورة ${item.invoiceNo}',
                    style: text.titleSmall,
                    textAlign: TextAlign.start,
                  ),
                ),
                PernitStatusBadge(
                  label: state.label(isSales: isSales),
                  tone: state.tone,
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Row(
              children: [
                Text(
                  'التاريخ: ${_formatDate(item.date)}',
                  style: text.labelSmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'حالة الفاتورة: ${item.documentStatusLabel}',
                  style: text.labelSmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            _PaymentProgressBar(
              percent: item.paidPercent,
              color: state.barColor,
            ),
            SizedBox(height: 4.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(switch (state) {
                _PaymentState.settled =>
                  isSales
                      ? 'تم تحصيل كامل قيمة الفاتورة'
                      : 'تم سداد كامل قيمة الفاتورة',
                _PaymentState.partial =>
                  'تم ${isSales ? 'تحصيل' : 'سداد'} ${_formatMoney(item.paidPercent)}٪ — المتبقّي ${_formatMoney(item.remaining)}${item.currencySuffix}',
                _PaymentState.unpaid =>
                  'لم يُحصَّل منها شيء بعد — المستحق كاملًا ${_formatMoney(item.remaining)}${item.currencySuffix}',
                _PaymentState.draft => 'فاتورة مسودة لم تُرحَّل بعد',
                _PaymentState.cancelled => 'فاتورة ملغية',
              }, style: text.labelSmall?.copyWith(color: state.barColor)),
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: _AccountStat(
                    label: 'إجمالي الفاتورة',
                    value: '${_formatMoney(item.total)}${item.currencySuffix}',
                  ),
                ),
                Expanded(
                  child: _AccountStat(
                    label: isSales ? 'المحصّل منها' : 'المدفوع منها',
                    value: '${_formatMoney(item.paid)}${item.currencySuffix}',
                    valueColor: PernitColors.successInk,
                  ),
                ),
                Expanded(
                  child: _AccountStat(
                    label: 'المتبقّي',
                    value:
                        '${_formatMoney(item.remaining)}${item.currencySuffix}',
                    valueColor: item.remaining > 0
                        ? PernitColors.amberDark
                        : PernitColors.textMuted,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: PernitColors.primaryDark,
                ),
                SizedBox(width: 6.w),
                Text(
                  l10n.accountsOpenInvoice,
                  style: text.labelSmall?.copyWith(
                    color: PernitColors.primaryDark,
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
