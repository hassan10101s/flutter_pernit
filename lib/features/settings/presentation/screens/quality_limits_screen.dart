import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../design_system/forms/pernit_search_field.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_segmented_control.dart';
import '../../../../design_system/utils/permission_helpers.dart';

typedef _Row = Map<String, dynamic>;
String _model(bool raw) =>
    raw ? 'analysisparameterrawmaterial' : 'analysisparameterproduct';
bool canSeeLimits(bool raw) => hasPermission('erpsystem.view_${_model(raw)}');
String _text(BuildContext c, String ar, String en) =>
    Localizations.localeOf(c).languageCode == 'ar' ? ar : en;
String _num(dynamic v) => v == null
    ? '—'
    : v
          .toString()
          .replaceFirstMapped(RegExp(r'(\.\d*?)0+$'), (m) => m[1]!)
          .replaceFirst(RegExp(r'\.$'), '');
Future<List<_Row>> _all(String url, [Map<String, dynamic>? filter]) async {
  final rows = <_Row>[];
  for (int i = 1; ; i++) {
    final data = (await sl<Dio>().get<dynamic>(
      url,
      queryParameters: {...?filter, 'page': i, 'page_size': 100},
    )).data;
    final page = listFromPayload(data);
    rows.addAll(page);
    if (data is! Map || data['next'] == null || page.isEmpty) return rows;
  }
}

String _error(Object e) {
  if (e is DioException) {
    final body = e.response?.data;
    if (body is Map) {
      final err = body['error'];
      if (err is Map) {
        final fields = err['field_errors'];
        if (fields is List && fields.isNotEmpty) {
          return fields
              .map((f) => "${f['field'] ?? f['path'] ?? ''}  ${f['message']}")
              .join('\n');
        }
        return err['message'].toString();
      }
      return body.toString();
    }
  }
  return 'تعذّر الاتصال بالخادم • Connection failed';
}

Future<_Row?> _pick(
  BuildContext context,
  String path,
  String title, {
  Set<dynamic> exclude = const {},
}) async {
  final data = _all(path);
  var search = '';
  return showModalBottomSheet<_Row>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.viewInsetsOf(ctx).bottom,
      ),
      child: FractionallySizedBox(
        heightFactor: .72,
        child: StatefulBuilder(
          builder: (ctx, update) => Column(
            children: [
              PernitSearchField(
                labelText: title, padding: EdgeInsets.zero,
                debounceDuration: Duration.zero,
                onSearch: (v) => update(() => search = v.trim().toLowerCase()),
              ),
              Expanded(
                child: FutureBuilder<List<_Row>>(
                  future: data,
                  builder: (_, snap) {
                    if (snap.hasError) {
                      return Center(child: Text(_error(snap.error!)));
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final list = snap.data!
                        .where(
                          (r) =>
                              !exclude.contains(r['id']) &&
                              '${r['name']} ${r['short_code'] ?? ''}'
                                  .toLowerCase()
                                  .contains(search),
                        )
                        .toList();
                    if (list.isEmpty) {
                      return Center(
                        child: Text(_text(ctx, 'لا توجد نتائج', 'No results')),
                      );
                    }
                    return ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => ListTile(
                        title: Text(list[i]['name'].toString()),
                        onTap: () => Navigator.pop(ctx, list[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class QualityLimitsScreen extends StatefulWidget {
  final bool initialRaw;
  const QualityLimitsScreen({super.key, this.initialRaw = false});
  @override
  State<QualityLimitsScreen> createState() => _LimitsState();
}

class _LimitsState extends State<QualityLimitsScreen> {
  late bool raw =
      !canSeeLimits(false) || (widget.initialRaw && canSeeLimits(true));
  _Row? item;
  List<_Row> rows = [];
  bool loading = false;
  String? error;
  int version = 0;
  String get keyName => raw ? 'raw_material' : 'product';
  String get url => raw
      ? ApiConstants.analysisParametersRawMaterials
      : ApiConstants.productionAnalysisParameters;
  String t(String a, String b) => _text(context, a, b);
  Future<void> load() async {
    final seq = ++version;
    setState(() {
      loading = true;
      error = null;
      rows = [];
    });
    try {
      final values = await _all(url, {keyName: item!['id']});
      if (mounted && seq == version) setState(() => rows = values);
    } catch (e) {
      if (mounted && seq == version) setState(() => error = _error(e));
    } finally {
      if (mounted && seq == version) setState(() => loading = false);
    }
  }

  Future<void> edit([_Row? row]) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => _LimitEditor(
        row: row,
        url: url,
        owner: {keyName: item!['id']},
        used: rows.map((x) => x['parameter_lab']).toSet(),
      ),
    );
    if (mounted && result == true) await load();
  }

  @override
  Widget build(BuildContext context) {
    final label = raw
        ? t('اختر الخامة', 'Select raw material')
        : t('اختر المنتج', 'Select product');
    return Scaffold(
      appBar: AppBar(
        title: Text(t('اختبارات وحدود الجودة', 'Quality specifications')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (canSeeLimits(true) && canSeeLimits(false))
                PernitSegmentedControl<bool>(
                  items: [
                    PernitSegmentedControlItem(
                      value: false,
                      icon: Icons.inventory_2_outlined,
                      label: t('منتجات', 'Products'),
                    ),
                    PernitSegmentedControlItem(
                      value: true,
                      icon: Icons.grain_outlined,
                      label: t('خامات', 'Materials'),
                    ),
                  ],
                  value: raw,
                  onChanged: (s) => setState(() {
                    version++;
                    raw = s;
                    item = null;
                    rows = [];
                    loading = false;
                    error = null;
                  }),
                ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.search),
                  title: Text(item?['name'] ?? label),
                  trailing: const Icon(Icons.expand_more),
                  onTap: () async {
                    final v = await _pick(
                      context,
                      raw ? ApiConstants.rawMaterials : ApiConstants.products,
                      label,
                    );
                    if (v != null && mounted) {
                      item = v;
                      await load();
                    }
                  },
                ),
              ),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error != null
                    ? Center(
                        child: TextButton(onPressed: load, child: Text(error!)),
                      )
                    : item == null || rows.isEmpty
                    ? Center(
                        child: Text(
                          item == null
                              ? label
                              : t('لم تُضف اختبارات بعد', 'No tests yet'),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: load,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: rows.length,
                          itemBuilder: (_, i) {
                            final r = rows[i];
                            final canEdit = hasPermission(
                              'erpsystem.change_${_model(raw)}',
                            );
                            Widget range(
                              String k,
                              String name,
                              Color color,
                            ) => Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: .08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Text(name, style: TextStyle(color: color)),
                                    Text(
                                      "${_num(r['${k}_min'])}   –   ${_num(r['${k}_max'])}",
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ],
                                ),
                              ),
                            );
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            "${r['parameter_name']}   ${r['unit_name'] ?? ''}",
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                        ),
                                        if (canEdit)
                                          IconButton(
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                            ),
                                            onPressed: () => edit(r),
                                          ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        range(
                                          'normal',
                                          t('الطبيعي', 'Normal'),
                                          PernitColors.teal,
                                        ),
                                        const SizedBox(width: 8),
                                        range(
                                          'rejected',
                                          t('حدود الرفض', 'Reject limits'),
                                          PernitColors.danger,
                                        ),
                                      ],
                                    ),
                                    if ((r['notes'] ?? '') != '')
                                      Text(r['notes']),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
              if (item != null &&
                  !loading &&
                  error == null &&
                  hasPermission('erpsystem.add_${_model(raw)}'))
                FilledButton.icon(
                  onPressed: () => edit(),
                  icon: const Icon(Icons.add),
                  label: Text(t('إضافة اختبار', 'Add test')),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LimitEditor extends StatefulWidget {
  final _Row? row;
  final String url;
  final _Row owner;
  final Set<dynamic> used;
  const _LimitEditor({
    required this.row,
    required this.url,
    required this.owner,
    required this.used,
  });
  @override
  State<_LimitEditor> createState() => _EditState();
}

class _EditState extends State<_LimitEditor> {
  static const keys = [
    'normal_min',
    'normal_max',
    'rejected_min',
    'rejected_max',
  ];
  late final values = <String, String>{
    for (final k in keys) k: widget.row?[k] == null ? '' : _num(widget.row![k]),
  };
  _Row? parameter, unit;
  bool create = false, busy = false;
  String name = '', error = '';
  late String notes = widget.row?['notes'] ?? '';
  String t(String a, String b) => _text(context, a, b);
  Future<void> save() async {
    if (busy) return;
    void fail(String v) => setState(() => error = v);
    if (widget.row == null &&
        (create ? name.trim().isEmpty || unit == null : parameter == null)) {
      fail(
        t(
          'اختر الاختبار أو اكتب اسمه وحدد وحدته',
          'Choose a test or enter name and unit',
        ),
      );
      return;
    }
    final data = <String, dynamic>{'notes': notes.trim()};
    for (final k in keys) {
      final v = values[k]!.trim().replaceAll('٫', '.').replaceAll(',', '.');
      if (v.isNotEmpty && !RegExp(r'^-?\d{1,6}(\.\d{1,6})?$').hasMatch(v)) {
        fail(
          t(
            'أدخل رقمًا بحد أقصى ٦ منازل عشرية',
            'Use up to six decimal places',
          ),
        );
        return;
      }
      data[k] = v.isEmpty ? null : v;
    }
    if ((data[keys[0]] == null) != (data[keys[1]] == null) ||
        (data[keys[2]] == null) != (data[keys[3]] == null)) {
      fail(
        t(
          'أدخل الحدين الأدنى والأقصى لكل نطاق مستخدم',
          'Enter both bounds for each range in use',
        ),
      );
      return;
    }
    double? previous;
    for (final k in [keys[2], keys[0], keys[1], keys[3]]) {
      if (data[k] == null) continue;
      final v = double.parse(data[k]);
      if (previous != null && previous > v) {
        fail(
          t(
            'رتّب الحدود من الأصغر للأكبر واجعل الطبيعي داخل حدود الرفض',
            'Normal range must fit within rejection limits',
          ),
        );
        return;
      }
      previous = v;
    }
    setState(() {
      busy = true;
      error = '';
    });
    try {
      final dio = sl<Dio>();
      if (widget.row != null) {
        await dio.patch<dynamic>(
          '${widget.url}${widget.row!['id']}/',
          data: data,
        );
      } else {
        if (create) {
          parameter = (await dio.post<_Row>(
            ApiConstants.parameterLabs,
            data: {'name': name.trim(), 'unit': unit!['id']},
          )).data!;
          create = false;
        }
        await dio.post<dynamic>(
          widget.url,
          data: {...widget.owner, ...data, 'parameter_lab': parameter!['id']},
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) fail(_error(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget input(int i) => Expanded(
      child: TextFormField(
        initialValue: values[keys[i]],
        onChanged: (v) => values[keys[i]] = v,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        decoration: InputDecoration(
          labelText: i.isEven ? t('الأدنى', 'Min') : t('الأقصى', 'Max'),
        ),
      ),
    );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: AbsorbPointer(
        absorbing: busy,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.row != null)
              Text(
                "${widget.row!['parameter_name']}   ${widget.row!['unit_name'] ?? ''}",
                style: Theme.of(context).textTheme.titleLarge,
              )
            else ...[
              if (hasPermission('erpsystem.add_parameterlab'))
                SwitchListTile(
                  title: Text(t('تعريف اختبار جديد', 'Define new test')),
                  value: create,
                  onChanged: (v) => setState(() => create = v),
                ),
              if (create) ...[
                TextFormField(
                  initialValue: name,
                  decoration: InputDecoration(
                    labelText: t('اسم الاختبار', 'Test name'),
                  ),
                  onChanged: (v) => name = v,
                ),
                ListTile(
                  title: Text(unit?['name'] ?? t('وحدة القياس', 'Unit')),
                  trailing: const Icon(Icons.expand_more),
                  onTap: () async {
                    final v = await _pick(
                      context,
                      ApiConstants.units,
                      t('الوحدة', 'Unit'),
                    );
                    if (v != null && mounted) setState(() => unit = v);
                  },
                ),
              ] else
                ListTile(
                  title: Text(
                    parameter?['name'] ?? t('اختر الاختبار', 'Select test'),
                  ),
                  trailing: const Icon(Icons.expand_more),
                  onTap: () async {
                    final v = await _pick(
                      context,
                      ApiConstants.parameterLabs,
                      t('الاختبار', 'Test'),
                      exclude: widget.used,
                    );
                    if (v != null && mounted) setState(() => parameter = v);
                  },
                ),
            ],
            for (final i in [0, 2]) ...[
              const SizedBox(height: 14),
              Text(
                i == 0
                    ? t('النطاق الطبيعي', 'Normal range')
                    : t('حدود الرفض', 'Rejection bounds'),
              ),
              Row(
                children: [input(i), const SizedBox(width: 12), input(i + 1)],
              ),
            ],
            TextFormField(
              initialValue: notes,
              decoration: InputDecoration(labelText: t('ملاحظات', 'Notes')),
              onChanged: (v) => notes = v,
            ),
            if (error.isNotEmpty)
              Text(error, style: const TextStyle(color: PernitColors.danger)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? '…' : t('حفظ', 'Save')),
            ),
          ],
        ),
      ),
    );
  }
}
