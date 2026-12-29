import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../widgets/dispatch_steps.dart';
import 'dart:convert';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/helpers/display_decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../domain/entities/sales_order_detail.dart';
import '../../data/datasources/finished_goods_loading_remote_data_source.dart';

typedef _Data = Map<String, dynamic>;

class LoadingScreen extends StatefulWidget {
  final SalesOrderDetail detail;
  final bool gate;
  const LoadingScreen({required this.detail, this.gate = false, super.key});
  @override
  State<LoadingScreen> createState() => _LoadingState();
}

class _LoadingState extends State<LoadingScreen> {
  late final api = FinishedGoodsLoadingRemoteDataSource(sl<Dio>());
  SalesOrderDetail get line => widget.detail;
  _Data order = {};
  List<_Data> receipts = [], specs = [];
  bool busy = false;
  String? error;
  final inputs = <String, String>{};
  int? spec;
  ScalePhoto? photo;
  ErpDecimal? remaining, ordered;
  String? retryKey, retryPayload;
  AppLocalizations get l => AppLocalizations.of(context)!;
  ErpDecimal? amount(String key) {
    final value = ErpDecimal.tryParseLocalized(inputs[key]);
    if (value == null || value.compareTo(ErpDecimal.parse('0.001')) < 0) {
      return null;
    }
    final parts = value.value.split('.');
    final scale = key == 'kg' ? 3 : 6;
    if (parts.first.length > 14 - scale ||
        parts.length > 1 && parts.last.length > scale) {
      return null;
    }
    if (key == 'kg') return value;
    if (remaining == null || value.compareTo(remaining!) > 0) return null;
    final pack = specs.where((s) => readInt(s['id']) == spec).firstOrNull;
    final weight = ErpDecimal.tryParse(pack?['package_weight_kg']?.toString());
    final kg = ErpDecimal.tryParseLocalizedTonsAsKg(value.value);
    return weight != null && kg != null && kg.isMultipleOf(weight)
        ? value
        : null;
  }

  String t(String ar, String en) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
  bool can(String key) => hasPermission('erpsystem.$key');
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh([
    Future<dynamic> Function(String)? action,
    String? operation,
  ]) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (action != null) {
        final payload = jsonEncode([
          operation,
          line.id,
          order['warehouse_source'],
          receipts.map((r) => [r['id'], r['status']]).toList(),
          spec,
          inputs,
        ]);
        if (retryPayload != payload) {
          retryPayload = payload;
          retryKey = 'load-${line.id}-${DateTime.now().microsecondsSinceEpoch}';
        }
        await action(retryKey!);
        retryPayload = retryKey = null;
        if (!mounted) return;
        inputs.clear();
        photo = null;
        spec = null;
      }
      order = await api.fetchRecord(
        '${ApiConstants.salesOrders}${line.salesOrderId}/',
      );
      if (!mounted) return;
      final detail = await api.fetchRecord(
        '${ApiConstants.salesOrderDetails}${line.id}/',
      );
      if (!mounted) return;
      if (readInt(detail['product']) != line.productId ||
          readInt(detail['sales_order']) != line.salesOrderId) {
        throw const FormatException();
      }
      remaining = ErpDecimal.tryParse(detail['remaining_quantity']?.toString());
      ordered = ErpDecimal.tryParse(detail['quantity']?.toString());
      if (remaining == null || ordered == null) throw const FormatException();
      if (can('view_loadingreceipt')) {
        receipts = await api.pages(
          '${ApiConstants.erpBasePath}loading-receipts/',
          {},
          'sales_order_detail',
          line.id,
        );
        if (!mounted) return;
        if (receipts.any((r) => r['status'] == 'draft') &&
            can('reserve_inventoryproduct')) {
          final packages = await api.pages(
            ApiConstants.productPackageSpecs,
            {'is_active': true},
            'product',
            line.productId,
          );
          specs = {
            for (final p in packages)
              if (readInt(p['id']) != null) readInt(p['id']): p,
          }.values.toList();
          if (!specs.any((p) => readInt(p['id']) == spec)) spec = null;
        }
      }
    } catch (e) {
      if (!mounted) return;
      final body = e is DioException ? e.response?.data : null;
      final info = body is Map ? body['error'] : null;
      error = info is Map
          ? '${info['message']} ${info['field_errors'] ?? ""}'
          : t(
              'تعذر تحديث بيانات التحميل. راجع الاتصال ثم حدّث الشاشة.',
              'Could not refresh dispatch. Check connection and refresh.',
            );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(String key, String label, {bool numeric = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextFormField(
      key: ValueKey(key),
      initialValue: inputs[key],
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 3,
        errorText:
            numeric &&
                (inputs[key] ?? '').isNotEmpty &&
                (key == 'kg' || spec != null) &&
                amount(key) == null
            ? (key == 'kg' ? l.loadInvalidKg : l.loadInvalidTons)
            : null,
      ),
      onChanged: (v) => setState(() => inputs[key] = v.trim()),
    ),
  );
  Widget action(
    String perm,
    String label,
    List<String> keys,
    Future<dynamic> Function(String) send, {
    bool ready = true,
  }) {
    if (!can(perm)) {
      return Text(
        t('بانتظار مسؤول الخطوة التالية', 'Awaiting the authorized operator'),
      );
    }
    final enabled =
        ready &&
        keys.every(
          (k) => k == 'tons' || k == 'kg'
              ? amount(k) != null
              : (inputs[k] ?? '').isNotEmpty,
        );
    return PernitButton(
      onPressed: busy || !enabled ? null : () => refresh(send, perm),
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = receipts
        .where((r) => !['completed', 'cancelled'].contains(r['status']))
        .toList();
    final id = active.isEmpty ? null : readInt(active.first['id']);
    final state = active.firstOrNull?['status'];
    final wh = readInt(order['warehouse_source']);
    final expected = ErpDecimal.tryParse(
      (active.firstOrNull?['expected_weight_kg'] ??
              active.firstOrNull?['planned_weight_kg'])
          ?.toString(),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(t('تحميل المنتج وتسليمه', 'Dispatch finished goods')),
        actions: [
          IconButton(
            onPressed: busy ? null : () => refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              line.productName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              "${order['customer_name'] ?? ''}   ${order['order_no'] ?? ''}",
            ),
            Text(
              "${t('الكمية المطلوبة', 'Ordered')}   ${displayCompactDecimal(ordered?.value ?? line.quantity)} ${t('طن', 't')}",
            ),
            if (remaining != null) Text('${l.loadRemainingTons}   $remaining'),
            if (order['warehouse_name'] != null)
              Text("${l.whSource}  ${order['warehouse_name']}"),
            if (!busy && error == null)
              DispatchSteps(switch (state) {
                'draft' => 1,
                'allocated' => 2,
                'weighed' || 'approved' || 'disputed' => 3,
                _ => remaining?.isPositive == false ? 4 : 0,
              }),
            if (busy)
              const LinearProgressIndicator()
            else if (error != null)
              Text(error!, style: const TextStyle(color: PernitColors.danger))
            else if (active.length > 1 || active.isNotEmpty && id == null)
              Text(
                t(
                  'توجد عدة أذون مفتوحة لهذا البند. راجع المخزن قبل المتابعة.',
                  'Multiple open receipts. Review with inventory.',
                ),
              )
            else if (id != null) ...[
              Text(
                "${active.first['receipt_no']}   •   ${active.first['driver_name']}   •   ${active.first['vehicle_no']}",
              ),
              if (widget.gate && ['draft', 'allocated'].contains(state))
                Text(l.gateWaitStock)
              else if (state == 'draft') ...[
                DropdownButtonFormField<int>(
                  initialValue: spec,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: t('العبوة', 'Package'),
                  ),
                  items: [
                    for (final s in specs)
                      DropdownMenuItem<int>(
                        value: readInt(s['id']),
                        child: Text(
                          "${s['name']} • ${s['package_weight_kg']} kg",
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => spec = v),
                ),
                field(
                  'tons',
                  t('كمية التحميل بالطن', 'Load in tons'),
                  numeric: true,
                ),
                action(
                  'reserve_inventoryproduct',
                  l.whLoadAction,
                  ['tons'],
                  (k) => api.reserve(id, spec!, amount('tons')!.value, k),
                  ready: spec != null,
                ),
              ] else if (state == 'allocated') ...[
                if (expected != null)
                  Text(
                    "${t('الوزن المتوقع', 'Planned weight')}   ${displayCompactDecimal(expected.value)} ${t('كجم', 'kg')}",
                  ),
                field(
                  'kg',
                  t('صافي الميزان بالكيلو', 'Net scale weight (kg)'),
                  numeric: true,
                ),
                ScalePhotoField(
                  value: photo,
                  onChanged: (v) => setState(() {
                    photo = v;
                    retryPayload = retryKey = null;
                  }),
                ),
                action(
                  'record_weight_loadingreceipt',
                  l.whSaveWeight,
                  ['kg'],
                  (k) => api.weigh(id, amount('kg')!.value, photo!, k),
                  ready: photo != null,
                ),
              ] else if (['weighed', 'approved'].contains(state) &&
                  active.first['variance_status'] != 'review') ...[
                Text(
                  "${t('صافي الميزان', 'Net weight')}   ${active.first['actual_scale_weight_kg']} kg",
                ),
                if (!widget.gate)
                  Text(l.gateWaitVehicle)
                else ...[
                  field('ref', t('مرجع التسليم', 'Delivery reference')),
                  action(
                    'complete_loadingreceipt',
                    l.whExitAction,
                    ['ref'],
                    (k) => api.dispatch(id, inputs['ref']!, k),
                  ),
                ],
              ] else
                Text(t('في انتظار تسوية فرق الميزان', 'Pending weight review')),
            ] else if (can('view_loadingreceipt') &&
                [
                  'draft',
                  'confirmed',
                  'partial',
                  'loading',
                ].contains(order['status']) &&
                remaining?.isPositive == true) ...[
              if (!widget.gate)
                Text(l.gateWaitVehicle)
              else if (wh == null)
                Text(
                  t(
                    'حدد مخزن الصرف في أمر البيع أولًا',
                    'Select a source warehouse first',
                  ),
                )
              else ...[
                field('driver', l.bulkRawSaleDriver),
                field('plate', l.bulkRawSaleVehicle),
                action(
                  'reserve_inventoryproduct',
                  l.whArriveAction,
                  ['driver', 'plate'],
                  (k) => api.arrive(
                    line.id,
                    inputs['driver']!,
                    inputs['plate']!,
                    k,
                  ),
                ),
              ],
            ] else if (state == null && remaining?.isPositive == false)
              Text(l.whComplete)
            else
              Text(
                t(
                  'لا يوجد تحميل متاح لهذا البند',
                  'No available loading action',
                ),
              ),
            for (final r in receipts.where((r) => r['status'] == 'completed'))
              Card(
                child: ListTile(
                  title: Text(r['receipt_no']?.toString() ?? ''),
                  subtitle: Text("${r['actual_scale_weight_kg']} kg"),
                  trailing: r['invoice_id'] != null && can('view_salesinvoice')
                      ? TextButton(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            Routes.salesInvoiceDetail,
                            arguments: r['invoice_id'],
                          ),
                          child: Text(t('الفاتورة', 'Invoice')),
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
