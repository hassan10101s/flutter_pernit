import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:dio/dio.dart';

import '../../core/di/dependency_injection.dart';
import '../../core/helpers/spacing.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/network/api_constants.dart';
import '../../core/screen_records/pernit_screen_record.dart';
import '../forms/pernit_lookup_autocomplete_field.dart';
import '../tokens/pernit_colors.dart';
import '../tokens/pernit_font_weights.dart';
import '../widgets/pernit_sheet_header.dart';

export '../../core/screen_records/pernit_screen_record.dart';

class PernitScreenDetailItem {
  final IconData icon;
  final String label;
  final String endpoint;
  final List<PernitScreenRecord> records;

  const PernitScreenDetailItem({
    required this.icon,
    required this.label,
    required this.endpoint,
    required this.records,
  });
}

class PernitScreenDetailDialog extends StatefulWidget {
  final PernitScreenDetailItem item;
  final List<PernitScreenRecord> records;
  final ValueChanged<PernitScreenRecord> onAdd;
  final void Function(int index, PernitScreenRecord record) onEdit;
  final ValueChanged<int> onDelete;
  final bool isLoading;
  final String? failureMessage;
  final VoidCallback? onRetry;

  const PernitScreenDetailDialog({
    super.key,
    required this.item,
    required this.records,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    this.isLoading = false,
    this.failureMessage,
    this.onRetry,
  });

  @override
  State<PernitScreenDetailDialog> createState() =>
      _PernitScreenDetailDialogState();
}

class _PernitScreenDetailDialogState extends State<PernitScreenDetailDialog> {
  int? _editingIndex;
  bool _adding = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PernitScreenRecord> get _filteredRecords {
    if (_searchQuery.isEmpty) return widget.records;
    return widget.records
        .where((record) {
          if (record.title.toLowerCase().contains(_searchQuery)) return true;
          return record.fields.values.any(
            (value) => value.toLowerCase().contains(_searchQuery),
          );
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = MediaQuery.sizeOf(context).height;

    return SizedBox(
      height: height * 0.86,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16.w,
          10.h,
          16.w,
          16.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: PernitColors.border,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            verticalSpace(8),
            PernitSheetHeader(
              title: widget.item.label,
              subtitle: Text(
                l10n.screenDialogSubtitle(widget.item.label),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
              ),
            ),
            verticalSpace(14),
            if (!widget.isLoading && widget.failureMessage == null)
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _searchQuery = value.trim().toLowerCase()),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.screenSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.screenCloseAction,
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
            if (!widget.isLoading && widget.failureMessage == null)
              verticalSpace(12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.screenRecordsTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: PernitColors.textStrong,
                      fontWeight: PernitFontWeights.bold,
                    ),
                  ),
                ),
                if (!widget.isLoading && widget.failureMessage == null)
                  FilledButton.icon(
                    onPressed: _startAdding,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.screenAddAction),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
              ],
            ),
            verticalSpace(8),
            Expanded(
              child: widget.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : widget.failureMessage != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.failureMessage!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: PernitColors.danger),
                          ),
                          verticalSpace(12),
                          OutlinedButton.icon(
                            onPressed: widget.onRetry,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(l10n.commonRetry),
                          ),
                        ],
                      ),
                    )
                  : (_filteredRecords.isEmpty && !_adding)
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52.r,
                            height: 52.r,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: PernitColors.primary.withValues(
                                alpha: 0.08,
                              ),
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Icon(
                              _searchQuery.isEmpty
                                  ? Icons.inbox_outlined
                                  : Icons.search_off_rounded,
                              color: PernitColors.primary,
                              size: 26.r,
                            ),
                          ),
                          verticalSpace(10),
                          Text(
                            _searchQuery.isEmpty
                                ? l10n.screenNoRecords
                                : l10n.screenSearchNoResults,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: PernitColors.textMuted),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: EdgeInsets.only(bottom: 8.h),
                      itemCount: _filteredRecords.length + (_adding ? 1 : 0),
                      separatorBuilder: (context, index) => verticalSpace(8),
                      itemBuilder: (context, index) {
                        if (_adding && index == 0) {
                          return _InlineRecordEditor(
                            title: l10n.screenAddDialogTitle(widget.item.label),
                            fallbackTitle: widget.item.label,
                            fieldKeys: _formFieldKeys(null),
                            initialFields: const {},
                            onCancel: () => setState(() => _adding = false),
                            onSave: (saved) {
                              setState(() => _adding = false);
                              widget.onAdd(saved);
                            },
                          );
                        }
                        final recordIndex = _adding ? index - 1 : index;
                        final record = _filteredRecords[recordIndex];
                        final originalIndex = widget.records.indexOf(record);
                        return _RecordListTile(
                          record: record,
                          isEditing: _editingIndex == originalIndex,
                          onEdit: () =>
                              setState(() => _editingIndex = originalIndex),
                          onCancelEdit: () =>
                              setState(() => _editingIndex = null),
                          onSave: (saved) {
                            setState(() => _editingIndex = null);
                            widget.onEdit(originalIndex, saved);
                          },
                          onDelete: () =>
                              _confirmDelete(context, originalIndex),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _startAdding() {
    setState(() {
      _editingIndex = null;
      _adding = true;
    });
  }

  List<String> _formFieldKeys(PernitScreenRecord? record) {
    final keys = record?.fields.keys.toList();
    final candidates = keys != null && keys.isNotEmpty
        ? keys
        : widget.records.isNotEmpty
        ? widget.records.first.fields.keys.toList()
        : widget.item.records.isNotEmpty
        ? widget.item.records.first.fields.keys.toList()
        : const <String>[];
    return candidates.where(_isEditableField).toList();
  }

  bool _isEditableField(String key) {
    return _isInternalField(key) == false;
  }

  bool _isInternalField(String key) {
    final normalized = key.trim().toLowerCase();
    return normalized == 'id' ||
        normalized == 'pk' ||
        normalized == 'created_at' ||
        normalized == 'updated_at' ||
        normalized == 'deleted_at' ||
        normalized == 'uuid';
  }

  Future<void> _confirmDelete(BuildContext context, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final record = widget.records[index];
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: PernitColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: const Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          16.w,
          10.h,
          16.w,
          16.h + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: PernitColors.border,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            verticalSpace(8),
            PernitSheetHeader(title: l10n.screenDeleteConfirmTitle),
            verticalSpace(12),
            Text(
              l10n.screenDeleteConfirmMessage(record.title),
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            verticalSpace(20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                    child: Text(l10n.screenCancelAction),
                  ),
                ),
                horizontalSpace(10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(l10n.screenDeleteAction),
                    style: FilledButton.styleFrom(
                      backgroundColor: PernitColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    widget.onDelete(index);
  }
}

String _humanizeFieldName(String key) {
  final withSpaces = key
      .replaceAllMapped(
        RegExp(r'([a-z0-9])([A-Z])'),
        (match) => '${match.group(1)} ${match.group(2)}',
      )
      .replaceAll('_', ' ')
      .trim();
  if (withSpaces.isEmpty) {
    return key;
  }
  return '${withSpaces[0].toUpperCase()}${withSpaces.substring(1)}';
}

String? _lookupEndpoint(String key) {
  final normalized = key.trim().toLowerCase();
  if (normalized == 'unit' ||
      normalized == 'base_unit' ||
      normalized == 'base_unit_id') {
    return ApiConstants.units;
  }
  if (normalized.contains('warehouse')) return ApiConstants.warehouses;
  if (normalized.contains('raw_material')) return ApiConstants.rawMaterials;
  if (normalized.contains('supplier')) return ApiConstants.suppliers;
  if (normalized.contains('customer')) return ApiConstants.customers;
  if (normalized.contains('product_category')) {
    return ApiConstants.productCategories;
  }
  if (normalized.contains('raw_material_category')) {
    return ApiConstants.rawMaterialCategories;
  }
  if (normalized == 'category' ||
      normalized == 'category_id' ||
      normalized == 'category_name') {
    return ApiConstants.rawMaterialCategories;
  }
  if (normalized.contains('parameter_lab') ||
      normalized == 'parameter' ||
      normalized == 'parameter_id') {
    return ApiConstants.parameterLabs;
  }
  if (normalized.contains('physical_parameter') ||
      normalized == 'physical_lab') {
    return ApiConstants.physicalLabs;
  }
  if (normalized.contains('reference_method')) {
    return ApiConstants.referenceMethods;
  }
  if (normalized.contains('sop')) return ApiConstants.sopsLab;
  if (normalized.contains('formula')) return ApiConstants.formulas;
  if (normalized.contains('production_line')) {
    return ApiConstants.productionLines;
  }
  if (normalized.contains('product')) return ApiConstants.products;
  return null;
}

bool _isDisplayField(String key) {
  final normalized = key.trim().toLowerCase();
  return normalized != 'id' &&
      normalized != 'pk' &&
      normalized != 'created_at' &&
      normalized != 'updated_at' &&
      normalized != 'deleted_at' &&
      normalized != 'uuid';
}

class _RecordListTile extends StatelessWidget {
  final PernitScreenRecord record;
  final bool isEditing;
  final VoidCallback onEdit;
  final VoidCallback onCancelEdit;
  final ValueChanged<PernitScreenRecord> onSave;
  final VoidCallback onDelete;

  const _RecordListTile({
    required this.record,
    required this.isEditing,
    required this.onEdit,
    required this.onCancelEdit,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isEditing) {
      return _InlineRecordEditor(
        title: l10n.screenEditDialogTitle(record.title),
        fallbackTitle: record.title,
        fieldKeys: record.fields.keys.where(_isDisplayField).toList(),
        initialFields: record.fields,
        onCancel: onCancelEdit,
        onSave: onSave,
      );
    }

    return Dismissible(
      key: ValueKey('${record.title}-${record.fields['id'] ?? ''}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: EdgeInsetsDirectional.only(end: 16.w),
        decoration: BoxDecoration(
          color: PernitColors.danger,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: PernitColors.textInverse,
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: PernitColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: PernitColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: PernitColors.textStrong,
                      fontWeight: PernitFontWeights.bold,
                    ),
                  ),
                  verticalSpace(6),
                  for (final entry in record.fields.entries)
                    if (_isDisplayField(entry.key))
                      Padding(
                        padding: EdgeInsets.only(bottom: 3.h),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${_humanizeFieldName(entry.key)}: ${entry.value}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: PernitColors.textMuted),
                          ),
                        ),
                      ),
                ],
              ),
            ),
            horizontalSpace(8),
            Column(
              children: [
                Tooltip(
                  message: l10n.screenEditAction,
                  child: IconButton.filledTonal(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ),
                verticalSpace(4),
                Tooltip(
                  message: l10n.screenDeleteAction,
                  child: IconButton.filledTonal(
                    onPressed: onDelete,
                    color: PernitColors.danger,
                    icon: const Icon(Icons.delete_outline),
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

class _InlineRecordEditor extends StatefulWidget {
  final String title;
  final String fallbackTitle;
  final List<String> fieldKeys;
  final Map<String, String> initialFields;
  final VoidCallback onCancel;
  final ValueChanged<PernitScreenRecord> onSave;

  const _InlineRecordEditor({
    required this.title,
    required this.fallbackTitle,
    required this.fieldKeys,
    required this.initialFields,
    required this.onCancel,
    required this.onSave,
  });

  @override
  State<_InlineRecordEditor> createState() => _InlineRecordEditorState();
}

class _InlineRecordEditorState extends State<_InlineRecordEditor> {
  late final TextEditingController _titleController;
  late final Map<String, TextEditingController> _fieldControllers;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _fieldControllers = {
      for (final key in widget.fieldKeys)
        key: TextEditingController(text: widget.initialFields[key] ?? ''),
    };
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final controller in _fieldControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PernitColors.primary, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: PernitColors.textStrong,
                    fontWeight: PernitFontWeights.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.screenCancelAction,
                onPressed: widget.onCancel,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          verticalSpace(8),
          if (!_hasTitleField)
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.screenNameField,
                prefixIcon: const Icon(Icons.label_outline),
              ),
            ),
          for (final entry in _fieldControllers.entries) ...[
            verticalSpace(12),
            _buildField(entry.key, entry.value),
          ],
          verticalSpace(14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onCancel,
                  child: Text(l10n.screenCancelAction),
                ),
              ),
              horizontalSpace(10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.screenSaveAction),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField(String key, TextEditingController controller) {
    final endpoint = _lookupEndpoint(key);
    if (endpoint != null) {
      return PernitLookupAutocompleteField<String>(
        key: ValueKey('$key-${controller.text}'),
        selectedItem: controller.text.isEmpty
            ? null
            : PernitLookupItem<String>(
                value: controller.text,
                label: controller.text,
              ),
        fetchItems: (query) => _fetchLookup(endpoint, query),
        onSelected: (item) => setState(() => controller.text = item.value),
        onCleared: () => setState(() => controller.clear()),
        labelText: _humanizeFieldName(key),
        hintText: _humanizeFieldName(key),
        emptyText: AppLocalizations.of(context)!.commonNoResults,
        errorText: AppLocalizations.of(context)!.failureUnknown,
        loadingText: AppLocalizations.of(context)!.commonLoading,
        retryText: AppLocalizations.of(context)!.commonRetry,
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: _humanizeFieldName(key),
          prefixIcon: const Icon(Icons.edit_outlined),
        ),
      ),
    );
  }

  Future<List<PernitLookupItem<String>>> _fetchLookup(
    String endpoint,
    String query,
  ) async {
    final response = await sl<Dio>().get<dynamic>(
      endpoint,
      queryParameters: {'page': 1, 'search': query},
    );
    final payload = response.data;
    final List<dynamic> rows = payload is List<dynamic>
        ? payload
        : payload is Map<String, dynamic>
        ? (payload['results'] as List<dynamic>? ??
              payload['data'] as List<dynamic>? ??
              const [])
        : const [];

    return [
      for (final row in rows)
        if (row is Map)
          PernitLookupItem<String>(
            value: (row['id'] ?? row['name'] ?? row['short_code'] ?? '')
                .toString(),
            label:
                (row['name'] ??
                        row['title'] ??
                        row['short_code'] ??
                        row['document_number'] ??
                        row['id'] ??
                        '')
                    .toString(),
          ),
    ].where((item) => item.label.isNotEmpty).toList(growable: false);
  }

  void _save() {
    final fields = {
      for (final entry in _fieldControllers.entries)
        entry.key: entry.value.text.trim(),
    };
    final title =
        [
              'title',
              'name',
              'short_code',
              'document_number',
              'sample_no',
              'order_no',
              'code',
            ]
            .map((key) => fields[key])
            .firstWhere(
              (value) => value != null && value.trim().isNotEmpty,
              orElse: () => null,
            );

    widget.onSave(
      PernitScreenRecord.api(
        title: title?.trim().isNotEmpty == true
            ? title!.trim()
            : _titleController.text.trim().isEmpty
            ? widget.fallbackTitle
            : _titleController.text.trim(),
        fields: fields,
      ),
    );
  }

  bool get _hasTitleField => _fieldControllers.keys.any(_isTitleField);

  bool _isTitleField(String key) => const {
    'title',
    'name',
    'short_code',
    'document_number',
    'sample_no',
    'order_no',
    'code',
  }.contains(key.toLowerCase());
}
