import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/network/api_constants.dart';
import '../../../design_system/tokens/pernit_colors.dart';
import '../../../core/value_objects/erp_decimal.dart';

typedef _Map = Map<String, dynamic>;
typedef LineField =
    Widget Function(int id, String name, void Function(int, String) select);

Future<bool> editPlanOrStorage(
  BuildContext context,
  int id, {
  LineField? lineField,
  String? lineName,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: PernitColors.surface,
    showDragHandle: true,
    builder: (_) => _Editor(id, lineField, lineName),
  );
  return saved == true;
}

class _Editor extends StatefulWidget {
  final int id;
  final LineField? lineField;
  final String? lineName;
  const _Editor(this.id, this.lineField, this.lineName);
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  bool get plan => widget.lineField != null;
  String get url =>
      '${plan ? ApiConstants.productionOrders : ApiConstants.rawMaterialStorageSilos}${widget.id}/';
  String t(String ar, String en) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
  String get qtyKey => plan ? 'planned_quantity_kg' : 'max_capacity_kg';
  final dio = sl<Dio>();
  bool busy = true;
  _Map? data;
  String quantity = '', name = '', code = '', notes = '', lineName = '';
  String? error;
  int line = 0;
  DateTime? start;
  String tons(dynamic kg) => kg == null
      ? ''
      : (double.parse('$kg') / 1000)
            .toStringAsFixed(9)
            .replaceFirst(RegExp(r'\.?0+$'), '');
  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    try {
      final row = (await dio.get<_Map>(url)).data!;
      if (!mounted) return;
      data = row;
      name = row['name'] ?? '';
      code = row['code'] ?? '';
      notes = row['notes'] ?? '';
      line = row['production_line'] ?? 0;
      lineName =
          row['production_line_detail']?['display_name'] ??
          row['production_line_detail']?['name'] ??
          widget.lineName ??
          '';
      start = DateTime.tryParse("${row['scheduled_start']}")?.toLocal();
      quantity = tons(row[qtyKey]);
    } catch (e) {
      if (mounted) {
        error = t(
          'تعذّر تحميل البيانات الحالية',
          'Cannot load the current record',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> save() async {
    final kg = ErpDecimal.tryParseLocalizedTonsAsKg(quantity);
    if (kg == null && (plan || quantity.trim().isNotEmpty)) {
      setState(() => error = t('أدخل كمية موجبة بالطن', 'Enter positive tons'));
      return;
    }
    if (!plan && (name.trim().isEmpty || code.trim().isEmpty)) {
      setState(
        () => error = t('الاسم والكود مطلوبان', 'Name and code are required'),
      );
      return;
    }
    if (!plan &&
        kg != null &&
        double.parse(kg.value) <
            double.parse('${data!["current_quantity_kg"]}')) {
      setState(
        () =>
            error = t('السعة أقل من الرصيد الحالي', 'Capacity is below stock'),
      );
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await dio.request<dynamic>(
        plan ? '${url}edit-plan/' : url,
        options: Options(method: plan ? 'POST' : 'PATCH'),
        data: {
          (plan ? 'expected_updated_at' : 'updated_at'): data!['updated_at'],
          qtyKey: kg?.value,
          if (plan) ...{
            'notes': notes.trim(),
            'production_line': line,
            'scheduled_start': start?.toUtc().toIso8601String(),
          } else ...{
            'name': name.trim(),
            'code': code.trim(),
          },
        },
      );
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (e) {
      if (!mounted) return;
      final body = e.response?.data;
      final err = body is Map ? body['error'] : null;
      final fields = err is Map ? err['field_errors'] : null;
      error = fields is List && fields.isNotEmpty
          ? fields.map((f) => "${f['field'] ?? ''}  ${f['message']}").join('\n')
          : err is Map
          ? err['message']?.toString()
          : t(
              'تعذر الحفظ، حدّث البيانات وحاول مجددًا',
              'Refresh the record and retry',
            );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> schedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: start ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start ?? now),
    );
    if (mounted && time != null) {
      setState(
        () => start = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocked = plan && data != null && data!['status'] != 'planned';
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          0,
          18,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              plan
                  ? t('تعديل أمر الإنتاج', 'Edit production plan')
                  : t('تعديل صومعة الخامات', 'Edit raw storage silo'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (busy) const LinearProgressIndicator(),
            if (blocked)
              Text(
                t(
                  'بدأ تنفيذ الأمر أو أُغلق. حدّث حالته من إجراءات التشغيل.',
                  'The plan is locked. Use workflow actions.',
                ),
              ),
            if (data != null && !blocked) ...[
              Text(
                plan
                    ? "${data!['product_name_display']} • ${data!['formula_name']}"
                    : "${data!['warehouse_name']} • ${t('الرصيد', 'Stock')} ${tons(data!['current_quantity_kg'])} ${t('طن', 't')}",
              ),
              if (!plan) ...[
                TextFormField(
                  initialValue: name,
                  maxLength: 255,
                  onChanged: (v) => name = v,
                  decoration: InputDecoration(
                    labelText: t('اسم الصومعة', 'Silo name'),
                  ),
                ),
                TextFormField(
                  initialValue: code,
                  maxLength: 64,
                  onChanged: (v) => code = v,
                  decoration: InputDecoration(
                    labelText: t('كود الصومعة', 'Silo code'),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                initialValue: quantity,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (v) => quantity = v,
                decoration: InputDecoration(
                  labelText: plan
                      ? t('الكمية المخططة', 'Planned quantity')
                      : t('السعة القصوى', 'Capacity'),
                  suffixText: t('طن', 't'),
                  helperText: plan
                      ? t(
                          'سيعاد حساب احتياجات الخامات',
                          'Requirements will be recalculated',
                        )
                      : t(
                          'اتركها فارغة لسعة غير محددة',
                          'Leave empty for no limit',
                        ),
                ),
              ),
              if (plan) ...[
                const SizedBox(height: 12),
                widget.lineField!(
                  line,
                  lineName,
                  (id, label) => setState(() {
                    line = id;
                    lineName = label;
                  }),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(
                    start == null
                        ? t('موعد البدء', 'Scheduled start')
                        : start.toString().substring(0, 16),
                  ),
                  onTap: schedule,
                  trailing: start == null
                      ? null
                      : IconButton(
                          onPressed: () => setState(() => start = null),
                          icon: const Icon(Icons.clear),
                        ),
                ),
                TextFormField(
                  initialValue: notes,
                  maxLines: 2,
                  onChanged: (v) => notes = v,
                  decoration: InputDecoration(labelText: t('ملاحظات', 'Notes')),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: busy ? null : save,
                child: Text(t('حفظ التعديلات', 'Save changes')),
              ),
            ],
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
