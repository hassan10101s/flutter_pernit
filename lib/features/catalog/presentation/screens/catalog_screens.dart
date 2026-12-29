import 'package:flutter/material.dart';
import '../../../../design_system/forms/pernit_search_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../../auth/presentation/bloc/auth_session_state.dart';
import '../../../../core/constants/permissions.dart';
import '../../domain/catalog_domain.dart';
import '../bloc/catalog_cubits.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ProductListCubit>()..load(),
    child: const _ProductListView(),
  );
}

class _ProductListView extends StatefulWidget {
  const _ProductListView();

  @override
  State<_ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<_ProductListView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.catalogProductsTitle),
        actions: [
          IconButton(
            tooltip: l10n.catalogFormulasTitle,
            onPressed: () => Navigator.pushNamed(context, Routes.formulas),
            icon: const Icon(Icons.functions_rounded),
          ),
        ],
      ),
      floatingActionButton: _hasPermission(Permissions.addProduct)
          ? PernitFloatingActionButton(
              heroTag: 'catalog-product-add',
              tooltip: l10n.catalogProductCreate,
              icon: Icons.add_rounded,
              onPressed: () => _openForm(context),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: PernitSearchField(
              controller: _search,
              padding: EdgeInsets.zero,
              debounceDuration: const Duration(milliseconds: 400),
              labelText: l10n.commonSearch,
              hintText: l10n.catalogProductName,
              onSearch: (value) =>
                  context.read<ProductListCubit>().load(search: value),
            ),
          ),
          Expanded(
            child: BlocConsumer<ProductListCubit, CatalogListState<Product>>(
              listener: (context, state) {
                if (state.failure != null) {
                  _showFailure(context, state.failure!);
                }
              },
              builder: (context, state) {
                if (state is CatalogListLoading<Product> &&
                    state.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.items.isEmpty) {
                  return _EmptyState(
                    icon: Icons.inventory_2_outlined,
                    message: l10n.catalogProductEmpty,
                    onRetry: () => context.read<ProductListCubit>().load(),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<ProductListCubit>().load(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == state.items.length) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: PernitButton(
                            label: l10n.catalogLoadMore,
                            variant: PernitButtonVariant.outlined,
                            isLoading: state is CatalogListLoading<Product>,
                            onPressed: () =>
                                context.read<ProductListCubit>().loadMore(),
                          ),
                        );
                      }
                      final product = state.items[index];
                      return _ProductCard(
                        product: product,
                        onTap: () => _openForm(context, product.id),
                        onDelete: _hasPermission(Permissions.deleteProduct)
                            ? () => _delete(context, product)
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, [int? id]) async {
    final changed = await Navigator.pushNamed(
      context,
      Routes.productForm,
      arguments: id,
    );
    if (changed == true && context.mounted) {
      context.read<ProductListCubit>().load();
    }
  }

  Future<void> _delete(BuildContext context, Product product) async {
    if (!await _confirm(context)) return;
    if (!context.mounted) return;
    final ok = await context.read<ProductListCubit>().delete(product.id);
    if (ok && context.mounted) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.commonDelete,
      );
    }
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _ProductCard({
    required this.product,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (onDelete != null)
                    IconButton(
                      tooltip: l10n.commonDelete,
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PernitStatusBadge(
                  label: product.productionReady
                      ? l10n.catalogProductionReady
                      : l10n.catalogProductionNotReady,
                  tone: product.productionReady
                      ? PernitStatusBadgeTone.success
                      : PernitStatusBadgeTone.pending,
                  minWidth: 0,
                ),
              ),
              const SizedBox(height: 6),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(product.shortCode, textAlign: TextAlign.end),
              ),
              const SizedBox(height: 8),
              Text(product.category?.label ?? '#${product.categoryId}'),
              Text(product.baseUnit?.label ?? '#${product.baseUnitId}'),
              const SizedBox(height: 8),
              Text(
                '${l10n.catalogFormulasTitle}: ${product.formulaVersions.length}  •  '
                '${l10n.catalogPackagesTitle}: ${product.packageSpecs.length}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductFormScreen extends StatelessWidget {
  final int? productId;

  const ProductFormScreen({super.key, this.productId});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = sl<ProductFormCubit>();
      if (productId != null) cubit.load(productId!);
      return cubit;
    },
    child: _ProductFormView(productId: productId),
  );
}

class _ProductFormView extends StatefulWidget {
  final int? productId;
  const _ProductFormView({this.productId});

  @override
  State<_ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<_ProductFormView> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  CatalogLookup? _category;
  CatalogLookup? _unit;
  CatalogLookup? _reworkMaterial;
  CatalogLookup? _reworkWarehouse;
  CatalogLookup? _wasteWarehouse;
  bool _initialized = false;

  /// True while the package bottom sheet is open. Package save failures are
  /// shown inline inside the sheet, so the screen-level listener must not
  /// also toast the same failure behind it.
  bool _packageSheetOpen = false;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  void _initialize(Product? product) {
    if (_initialized || product == null) return;
    _initialized = true;
    _code.text = product.shortCode;
    _name.text = product.name;
    _category = _fromRelation(product.category, product.categoryId);
    _unit = _fromRelation(product.baseUnit, product.baseUnitId);
    _reworkMaterial = _fromOptionalRelation(
      product.reworkRawMaterial,
      product.reworkRawMaterialId,
    );
    _reworkWarehouse = _fromOptionalRelation(
      product.reworkWarehouse,
      product.reworkWarehouseId,
    );
    _wasteWarehouse = _fromOptionalRelation(
      product.wasteWarehouse,
      product.wasteWarehouseId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSave = widget.productId == null
        ? _hasPermission(Permissions.addProduct)
        : _hasPermission(Permissions.changeProduct);
    return BlocConsumer<ProductFormCubit, CatalogFormState<Product>>(
      listener: (context, state) {
        if (state.failure != null && !_packageSheetOpen) {
          _showFailure(context, state.failure!);
        }
        if (state.succeeded) {
          PernitFeedback.success(context, l10n.catalogProductSaved);
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        _initialize(state.item);
        if (state.isLoading && state.item == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.productId == null
                  ? l10n.catalogProductCreate
                  : l10n.catalogProductEdit,
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              children: [
                TextFormField(
                  controller: _code,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.catalogProductCode,
                  ),
                  validator: _required(l10n),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: l10n.catalogProductName,
                  ),
                  validator: _required(l10n),
                ),
                const SizedBox(height: 12),
                _LookupField(
                  type: CatalogLookupType.productCategories,
                  label: l10n.catalogProductCategory,
                  selected: _category,
                  onSelected: (value) => setState(() => _category = value),
                ),
                const SizedBox(height: 12),
                _LookupField(
                  type: CatalogLookupType.units,
                  label: l10n.catalogBaseUnit,
                  selected: _unit,
                  onSelected: (value) => setState(() => _unit = value),
                ),
                const SizedBox(height: 20),
                _SectionTitle(l10n.catalogProductionReady),
                const SizedBox(height: 10),
                _LookupField(
                  type: CatalogLookupType.rawMaterials,
                  label:
                      '${l10n.catalogReworkMaterial} (${l10n.catalogOptionalField})',
                  selected: _reworkMaterial,
                  optional: true,
                  onSelected: (value) =>
                      setState(() => _reworkMaterial = value),
                ),
                const SizedBox(height: 12),
                _LookupField(
                  type: CatalogLookupType.warehouses,
                  label:
                      '${l10n.catalogReworkWarehouse} (${l10n.catalogOptionalField})',
                  selected: _reworkWarehouse,
                  optional: true,
                  onSelected: (value) =>
                      setState(() => _reworkWarehouse = value),
                ),
                const SizedBox(height: 12),
                _LookupField(
                  type: CatalogLookupType.warehouses,
                  label:
                      '${l10n.catalogWasteWarehouse} (${l10n.catalogOptionalField})',
                  selected: _wasteWarehouse,
                  optional: true,
                  onSelected: (value) =>
                      setState(() => _wasteWarehouse = value),
                ),
                if (state.item != null) ...[
                  const SizedBox(height: 24),
                  _PackagesSection(
                    product: state.item!,
                    onPackageSheetVisibilityChanged: (open) {
                      if (mounted) setState(() => _packageSheetOpen = open);
                    },
                  ),
                ],
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: PernitButton(
              label: l10n.commonSave,
              icon: Icons.save_outlined,
              isLoading: state.isSubmitting,
              onPressed: canSave ? _save : null,
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false) ||
        _category == null ||
        _unit == null) {
      PernitFeedback.warning(context, l10n.catalogFormInvalid);
      return;
    }
    await context.read<ProductFormCubit>().save(
      ProductDraft(
        shortCode: _code.text,
        name: _name.text,
        categoryId: _category!.id,
        baseUnitId: _unit!.id,
        reworkRawMaterialId: _reworkMaterial?.id,
        reworkWarehouseId: _reworkWarehouse?.id,
        wasteWarehouseId: _wasteWarehouse?.id,
      ),
      id: widget.productId,
    );
  }
}

class _PackagesSection extends StatelessWidget {
  final Product product;
  final ValueChanged<bool>? onPackageSheetVisibilityChanged;

  const _PackagesSection({
    required this.product,
    this.onPackageSheetVisibilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canChange = _hasPermission(Permissions.changeProductPackageSpec);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _SectionTitle(l10n.catalogPackagesTitle)),
            if (_hasPermission(Permissions.addProductPackageSpec))
              IconButton(
                tooltip: l10n.catalogPackageAdd,
                onPressed: () => _openPackageSheet(
                  context,
                  product,
                  onVisibilityChanged: onPackageSheetVisibilityChanged,
                ),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
          ],
        ),
        if (product.packageSpecs.isEmpty)
          Text(
            l10n.catalogPackageEmpty,
            style: Theme.of(context).textTheme.bodySmall,
          )
        else
          ...product.packageSpecs.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.name),
              subtitle: Text('${item.packageWeightKg} ${l10n.bulkRawSaleKg}'),
              leading: Icon(
                item.isDefault
                    ? Icons.star_rounded
                    : Icons.inventory_2_outlined,
              ),
              trailing: item.isActive
                  ? const Icon(
                      Icons.check_circle_outline,
                      color: PernitColors.success,
                    )
                  : const Icon(Icons.block_outlined),
              onTap: canChange
                  ? () => _openPackageSheet(
                      context,
                      product,
                      existing: item,
                      onVisibilityChanged: onPackageSheetVisibilityChanged,
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

Future<void> _openPackageSheet(
  BuildContext context,
  Product product, {
  ProductPackageSpec? existing,
  ValueChanged<bool>? onVisibilityChanged,
}) async {
  // The sheet is pushed on the root Navigator, outside this screen's
  // BlocProvider<ProductFormCubit>. Reading the cubit from the sheet/dialog
  // context throws ProviderNotFoundException, which is why adding a package
  // silently never saved. Capture it here, under the provider, and hand it
  // to the sheet with BlocProvider.value (same pattern as the other sheets
  // in the app, e.g. _StorageSheet in raw_material_inventory_screen.dart).
  final cubit = context.read<ProductFormCubit>();
  final l10n = AppLocalizations.of(context)!;
  onVisibilityChanged?.call(true);
  try {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _ProductPackageSheet(product: product, existing: existing),
      ),
    );
    if (saved == true && context.mounted) {
      PernitFeedback.success(context, l10n.catalogPackageSaved);
    }
  } finally {
    onVisibilityChanged?.call(false);
  }
}

class _ProductPackageSheet extends StatefulWidget {
  final Product product;
  final ProductPackageSpec? existing;

  const _ProductPackageSheet({required this.product, this.existing});

  @override
  State<_ProductPackageSheet> createState() => _ProductPackageSheetState();
}

class _ProductPackageSheetState extends State<_ProductPackageSheet> {
  late final TextEditingController _name;
  late final TextEditingController _weight;
  late bool _isDefault;
  late bool _isActive;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _weight = TextEditingController(
      text: widget.existing?.packageWeightKg ?? '',
    );
    _isDefault = widget.existing?.isDefault ?? false;
    _isActive = widget.existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PernitSheetHeader(
                title: widget.existing == null
                    ? l10n.catalogPackageAdd
                    : l10n.catalogPackageEdit,
                canClose: !_saving,
                subtitle: Text(widget.product.name),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _name,
                enabled: !_saving,
                maxLength: 255,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(labelText: l10n.catalogPackageName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _weight,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: l10n.catalogPackageWeight,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.catalogPackageDefault),
                value: _isDefault,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _isDefault = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.catalogPackageActive),
                value: _isActive,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _isActive = value),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
                ),
                const SizedBox(height: 12),
              ],
              PernitButton(
                label: l10n.commonSave,
                icon: Icons.save_outlined,
                isLoading: _saving,
                onPressed: _saving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProductFormCubit>();
    if (_saving || cubit.isClosed) return;
    final normalized = ErpDecimal.tryParseLocalized(_weight.text)?.value ?? '';
    final draft = ProductPackageDraft(
      productId: widget.product.id,
      name: _name.text.trim(),
      packageWeightKg: normalized,
      isDefault: _isDefault,
      isActive: _isActive,
    );
    // Server pattern: ^-?\d{0,7}(?:\.\d{0,3})?$ — require a positive weight.
    if (!draft.isValid ||
        !RegExp(r'^\d{1,7}(?:\.\d{1,3})?$').hasMatch(normalized)) {
      setState(() => _error = l10n.catalogFormInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await cubit.savePackage(draft, id: widget.existing?.id);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    final failure = cubit.state.failure;
    setState(() {
      _saving = false;
      _error = failure == null
          ? l10n.catalogFormInvalid
          : FailureMessageLocalizer.messageForFailure(l10n, failure);
    });
  }
}

class FormulaListScreen extends StatelessWidget {
  const FormulaListScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<FormulaListCubit>()..load(),
    child: const _FormulaListView(),
  );
}

class _FormulaListView extends StatefulWidget {
  const _FormulaListView();

  @override
  State<_FormulaListView> createState() => _FormulaListViewState();
}

class _FormulaListViewState extends State<_FormulaListView> {
  final _search = TextEditingController();
  String? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.catalogFormulasTitle)),
      floatingActionButton: _hasPermission(Permissions.addFormula)
          ? PernitFloatingActionButton(
              heroTag: 'catalog-formula-add',
              tooltip: l10n.catalogFormulaCreate,
              icon: Icons.add_rounded,
              onPressed: () => _openForm(context),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final search = PernitSearchField(
                  controller: _search,
                  padding: EdgeInsets.zero,
                  debounceDuration: const Duration(milliseconds: 400),
                  labelText: l10n.commonSearch,

                  onSearch: (value) => context.read<FormulaListCubit>().load(
                    search: value,
                    status: _status,
                  ),
                );
                final status = DropdownButton<String?>(
                  value: _status,
                  hint: Text(l10n.commonAllStatuses),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(l10n.commonAllStatuses),
                    ),
                    DropdownMenuItem(
                      value: 'draft',
                      child: Text(l10n.catalogStatusDraft),
                    ),
                    DropdownMenuItem(
                      value: 'approved',
                      child: Text(l10n.catalogStatusApproved),
                    ),
                    DropdownMenuItem(
                      value: 'retired',
                      child: Text(l10n.catalogStatusRetired),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _status = value);
                    context.read<FormulaListCubit>().load(
                      search: _search.text,
                      status: value,
                    );
                  },
                );
                if (constraints.maxWidth < 360) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [search, status],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: search),
                    const SizedBox(width: 10),
                    status,
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: BlocConsumer<FormulaListCubit, CatalogListState<Formula>>(
              listener: (context, state) {
                if (state.failure != null) {
                  _showFailure(context, state.failure!);
                }
              },
              builder: (context, state) {
                if (state is CatalogListLoading<Formula> &&
                    state.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.items.isEmpty) {
                  return _EmptyState(
                    icon: Icons.functions_rounded,
                    message: l10n.catalogFormulaEmpty,
                    onRetry: () => context.read<FormulaListCubit>().load(),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<FormulaListCubit>().load(
                    search: _search.text,
                    status: _status,
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                    itemCount: state.items.length + (state.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == state.items.length) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: PernitButton(
                            label: l10n.catalogLoadMore,
                            variant: PernitButtonVariant.outlined,
                            onPressed: () =>
                                context.read<FormulaListCubit>().loadMore(),
                          ),
                        );
                      }
                      final formula = state.items[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          title: Text(formula.name),
                          subtitle: Text(
                            '${formula.code} • ${l10n.catalogFormulaVersion(formula.version)}\n'
                            '${formula.batchSizeKg} kg • ${formula.productName.isNotEmpty ? formula.productName : '#${formula.productId ?? '-'}'}',
                          ),
                          isThreeLine: true,
                          leading: formula.isDefault
                              ? const Icon(
                                  Icons.star_rounded,
                                  color: PernitColors.warning,
                                )
                              : const Icon(Icons.functions_rounded),
                          trailing: PernitStatusBadge(
                            label: _statusLabel(l10n, formula.status),
                            tone: _statusTone(formula.status),
                            minWidth: 0,
                          ),
                          onTap: () => _openForm(context, formula.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context, [int? id]) async {
    final changed = await Navigator.pushNamed(
      context,
      Routes.formulaForm,
      arguments: id,
    );
    if (changed == true && context.mounted) {
      context.read<FormulaListCubit>().load(
        search: _search.text,
        status: _status,
      );
    }
  }
}

class FormulaFormScreen extends StatelessWidget {
  final int? formulaId;
  const FormulaFormScreen({super.key, this.formulaId});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = sl<FormulaFormCubit>();
      if (formulaId != null) cubit.load(formulaId!);
      return cubit;
    },
    child: _FormulaFormView(formulaId: formulaId),
  );
}

class _FormulaFormView extends StatefulWidget {
  final int? formulaId;
  const _FormulaFormView({this.formulaId});

  @override
  State<_FormulaFormView> createState() => _FormulaFormViewState();
}

class _FormulaFormViewState extends State<_FormulaFormView> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _batch = TextEditingController();
  final _scroll = ScrollController();
  CatalogLookup? _product;
  final List<_IngredientInput> _ingredients = [];
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.formulaId == null) _ingredients.add(_IngredientInput());
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _batch.dispose();
    _scroll.dispose();
    for (final item in _ingredients) {
      item.dispose();
    }
    super.dispose();
  }

  void _initialize(Formula? formula) {
    if (_initialized || formula == null) return;
    _initialized = true;
    _code.text = formula.code;
    _name.text = formula.name;
    _batch.text = formula.batchSizeKg;
    if (formula.productId != null) {
      _product = CatalogLookup(
        id: formula.productId!,
        label: formula.productName.isEmpty
            ? '#${formula.productId}'
            : formula.productName,
      );
    }
    for (final current in _ingredients) {
      current.dispose();
    }
    _ingredients
      ..clear()
      ..addAll(
        formula.ingredients.map(
          (item) => _IngredientInput(
            selected: CatalogLookup(
              id: item.rawMaterialId,
              label: item.rawMaterialName,
            ),
            quantity: item.plannedQuantityKg,
          ),
        ),
      );
  }

  double get _totalKg => _ingredients.fold<double>(
    0,
    (sum, item) => sum + (double.tryParse(item.quantityKg?.value ?? '') ?? 0),
  );
  String _quantityText(double value, {int decimals = 6}) =>
      value.toStringAsFixed(decimals).replaceFirst(RegExp(r'\.?0+$'), '');

  void _addIngredient() {
    setState(() => _ingredients.add(_IngredientInput()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<FormulaFormCubit, CatalogFormState<Formula>>(
      listener: (context, state) {
        if (state.failure != null) _showFailure(context, state.failure!);
      },
      builder: (context, state) {
        _initialize(state.item);
        if (state.isLoading && state.item == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final formula = state.item;
        final editable = formula == null || formula.isDraft;
        final canSave =
            editable &&
            (widget.formulaId == null
                ? _hasPermission(Permissions.addFormula)
                : _hasPermission(Permissions.changeFormula));
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.formulaId == null
                  ? l10n.catalogFormulaCreate
                  : editable
                  ? l10n.catalogFormulaEdit
                  : formula.isApproved
                  ? l10n.viewApprovedFormula
                  : l10n.viewPreviousFormula,
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (formula != null)
                  Row(
                    children: [
                      PernitStatusBadge(
                        label: _statusLabel(l10n, formula.status),
                        tone: _statusTone(formula.status),
                        minWidth: 0,
                      ),
                      const SizedBox(width: 8),
                      Text(l10n.catalogFormulaVersion(formula.version)),
                      if (formula.isDefault) ...[
                        const Spacer(),
                        const Icon(
                          Icons.star_rounded,
                          color: PernitColors.warning,
                        ),
                        Text(l10n.catalogFormulaDefault),
                      ],
                    ],
                  ),
                if (formula != null) const SizedBox(height: 16),
                _LookupField(
                  type: CatalogLookupType.products,
                  label: l10n.catalogFormulaProduct,
                  selected: _product,
                  enabled: editable && widget.formulaId == null,
                  onSelected: (value) => setState(() => _product = value),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _code,
                  enabled: editable && widget.formulaId == null,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.catalogFormulaCode,
                  ),
                  validator: _required(l10n),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  enabled: editable,
                  decoration: InputDecoration(
                    labelText: l10n.catalogFormulaName,
                  ),
                  validator: _required(l10n),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _batch,
                  onChanged: (_) => setState(() {}),
                  enabled: editable,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.catalogFormulaBatchSize,
                  ),
                  validator: (value) =>
                      (ErpDecimal.tryParseLocalized(value)?.isPositive ?? false)
                      ? null
                      : l10n.catalogFormInvalid,
                ),
                const SizedBox(height: 24),
                _SectionTitle(l10n.catalogFormulaIngredients),
                ...List.generate(_ingredients.length, (index) {
                  final input = _ingredients[index];
                  final kg =
                      double.tryParse(input.quantityKg?.value ?? '') ?? 0;
                  final percentage = FormulaDraft.displayPercentage(
                    kg,
                    _totalKg,
                  );
                  return Card(
                    key: ObjectKey(input),
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _LookupField(
                                  type: CatalogLookupType.rawMaterials,
                                  label: l10n.catalogFormulaRawMaterial,
                                  selected: input.selected,
                                  enabled: editable,
                                  onSelected: (value) =>
                                      setState(() => input.selected = value),
                                ),
                              ),
                              if (editable && _ingredients.length > 1)
                                IconButton(
                                  tooltip: l10n.commonDelete,
                                  onPressed: () {
                                    setState(() {
                                      _ingredients.removeAt(index).dispose();
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.remove_circle_outline_rounded,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: input.quantity,
                                  enabled: editable,
                                  onChanged: (_) => setState(() {}),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textDirection: TextDirection.ltr,
                                  decoration: InputDecoration(
                                    labelText:
                                        l10n.catalogFormulaIngredientQuantity,
                                  ),
                                  validator: (_) =>
                                      input.quantityKg?.isPositive == true
                                      ? null
                                      : l10n.catalogFormInvalid,
                                ),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<String>(
                                value: input.unit,
                                underline: const SizedBox.shrink(),
                                items: [
                                  DropdownMenuItem(
                                    value: 'kg',
                                    child: Text(l10n.bulkRawSaleKg),
                                  ),
                                  DropdownMenuItem(
                                    value: 'ton',
                                    child: Text(l10n.ton),
                                  ),
                                ],
                                onChanged: editable
                                    ? (value) {
                                        if (value == null ||
                                            value == input.unit) {
                                          return;
                                        }
                                        final previous = input.quantityKg;
                                        setState(() {
                                          input.unit = value;
                                          if (previous != null) {
                                            input.quantity.text = _quantityText(
                                              double.parse(previous.value) /
                                                  (value == 'ton' ? 1000 : 1),
                                              decimals: value == 'ton' ? 9 : 6,
                                            );
                                          }
                                        });
                                      }
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: PernitColors.primary.withValues(
                                    alpha: .08,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$percentage%',
                                  textDirection: TextDirection.ltr,
                                  style: TextStyle(
                                    color: PernitColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                if (!editable)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      l10n.catalogFormulaTotal(
                        '${_quantityText(_totalKg)} ${l10n.bulkRawSaleKg}',
                      ),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                if (formula != null) ...[
                  const SizedBox(height: 24),
                  _FormulaActions(formula: formula),
                ],
              ],
            ),
          ),
          bottomNavigationBar: editable
              ? Material(
                  color: PernitColors.surface,
                  shape: const Border(top: BorderSide(color: PernitColors.borderMuted)),
                  child: SafeArea(
                    minimum: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.catalogFormulaTotal(
                            '${_quantityText(_totalKg)} ${l10n.bulkRawSaleKg}',
                          ),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          key: const ValueKey('formula-add-ingredient'),
                          onPressed: canSave && !state.isSubmitting
                              ? _addIngredient
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                          label: Text(l10n.catalogFormulaIngredientAdd),
                        ),
                        const SizedBox(height: 8),
                        PernitButton(
                          label: l10n.commonSave,
                          icon: Icons.save_outlined,
                          isLoading: state.isSubmitting,
                          onPressed: canSave ? _save : null,
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final materialIds = _ingredients.map((item) => item.selected?.id).toList();
    if (!(_formKey.currentState?.validate() ?? false) ||
        _product == null ||
        materialIds.any((id) => id == null)) {
      PernitFeedback.warning(context, l10n.catalogFormInvalid);
      return;
    }
    if (materialIds.toSet().length != materialIds.length) {
      PernitFeedback.warning(context, l10n.catalogFormulaDuplicateMaterial);
      return;
    }
    final ok = await context.read<FormulaFormCubit>().save(
      FormulaDraft(
        productId: _product!.id,
        code: _code.text,
        name: _name.text,
        batchSizeKg: ErpDecimal.tryParseLocalized(_batch.text)!.value,
        ingredients: _ingredients
            .map(
              (item) => FormulaIngredientDraft(
                rawMaterialId: item.selected!.id,
                rawMaterialName: item.selected!.label,
                quantityKg: item.quantityKg!.value,
              ),
            )
            .toList(growable: false),
      ),
      id: widget.formulaId,
    );
    if (ok && mounted) {
      PernitFeedback.success(context, l10n.catalogFormulaSaved);
      Navigator.of(context).pop(true);
    }
  }
}

class _FormulaActions extends StatelessWidget {
  final Formula formula;
  const _FormulaActions({required this.formula});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (formula.isDraft && _hasPermission(Permissions.approveFormula))
          PernitButton(
            label: l10n.catalogFormulaApprove,
            icon: Icons.verified_outlined,
            fullWidth: false,
            onPressed: () => _run(
              context,
              () => context.read<FormulaFormCubit>().approve(formula.id),
            ),
          ),
        if (!formula.isDraft && _hasPermission(Permissions.newVersionFormula))
          PernitButton(
            label: l10n.catalogFormulaNewVersion,
            icon: Icons.copy_all_outlined,
            fullWidth: false,
            variant: PernitButtonVariant.outlined,
            onPressed: () => _newVersion(context),
          ),
        if (formula.isApproved &&
            !formula.isDefault &&
            _hasPermission(Permissions.setDefaultFormula))
          PernitButton(
            label: l10n.catalogFormulaSetDefault,
            icon: Icons.star_outline_rounded,
            fullWidth: false,
            variant: PernitButtonVariant.outlined,
            onPressed: () => _run(
              context,
              () => context.read<FormulaFormCubit>().setDefault(formula.id),
            ),
          ),
      ],
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<bool> Function() action,
  ) async {
    final ok = await action();
    if (ok && context.mounted) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.catalogFormulaActionDone,
      );
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _newVersion(BuildContext context) async {
    final ok = await context.read<FormulaFormCubit>().newVersion(formula.id);
    if (!ok || !context.mounted) return;
    final newId = context.read<FormulaFormCubit>().state.item?.id;
    PernitFeedback.success(
      context,
      AppLocalizations.of(context)!.catalogFormulaActionDone,
    );
    if (newId == null) {
      Navigator.of(context).pop(true);
      return;
    }
    await Navigator.pushReplacementNamed(
      context,
      Routes.formulaForm,
      arguments: newId,
    );
  }
}

class _LookupField extends StatelessWidget {
  final CatalogLookupType type;
  final String label;
  final CatalogLookup? selected;
  final ValueChanged<CatalogLookup?> onSelected;
  final bool optional;
  final bool enabled;

  const _LookupField({
    required this.type,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.optional = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!enabled) {
      return InputDecorator(
        decoration: InputDecoration(labelText: label, enabled: false),
        child: Text(selected?.label ?? '-'),
      );
    }
    final hasProductCubit =
        context
            .findAncestorWidgetOfExactType<BlocProvider<ProductFormCubit>>() !=
        null;
    final productCubit = hasProductCubit
        ? context.read<ProductFormCubit>()
        : null;
    final formulaCubit = hasProductCubit
        ? null
        : context.read<FormulaFormCubit>();
    return PernitLookupAutocompleteField<int>(
      key: ValueKey('$type-${selected?.id}'),
      selectedItem: selected == null
          ? null
          : PernitLookupItem(
              value: selected!.id,
              label: selected!.label,
              subtitle: selected!.subtitle,
            ),
      fetchItems: (query) async {
        final results = productCubit != null
            ? await productCubit.search(type, query)
            : await formulaCubit!.search(type, query);
        return results
            .map(
              (item) => PernitLookupItem(
                value: item.id,
                label: item.label,
                subtitle: item.subtitle,
              ),
            )
            .toList(growable: false);
      },
      onSelected: (item) => onSelected(
        CatalogLookup(
          id: item.value,
          label: item.label,
          subtitle: item.subtitle,
        ),
      ),
      onCleared: optional ? () => onSelected(null) : null,
      labelText: label,
      hintText: l10n.catalogLookupHint,
      emptyText: l10n.catalogLookupEmpty,
      errorText: l10n.catalogLookupError,
      loadingText: l10n.commonLoading,
      retryText: l10n.commonRetry,
    );
  }
}

class _IngredientInput {
  CatalogLookup? selected;
  final TextEditingController quantity;
  String unit = 'kg';

  _IngredientInput({this.selected, String quantity = ''})
    : quantity = TextEditingController(
        text: quantity.contains('.')
            ? quantity
                  .replaceFirst(RegExp(r'0+$'), '')
                  .replaceFirst(RegExp(r'\.$'), '')
            : quantity,
      );

  ErpDecimal? get quantityKg => unit == 'ton'
      ? ErpDecimal.tryParseLocalizedTonsAsKg(quantity.text)
      : ErpDecimal.tryParseLocalized(quantity.text);

  void dispose() => quantity.dispose();
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium);
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback onRetry;
  const _EmptyState({
    required this.icon,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 54, color: PernitColors.textSubtle),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          PernitButton(
            label: AppLocalizations.of(context)!.commonRetry,
            fullWidth: false,
            variant: PernitButtonVariant.outlined,
            onPressed: onRetry,
          ),
        ],
      ),
    ),
  );
}

String? Function(String?) _required(AppLocalizations l10n) =>
    (value) => value?.trim().isEmpty ?? true ? l10n.commonFieldRequired : null;

CatalogLookup _fromRelation(RelationDisplay? relation, int id) => CatalogLookup(
  id: id,
  label: relation?.label ?? '#$id',
  subtitle: relation?.code,
);

CatalogLookup? _fromOptionalRelation(RelationDisplay? relation, int? id) =>
    id == null ? null : _fromRelation(relation, id);

String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'draft' => l10n.catalogStatusDraft,
  'approved' => l10n.catalogStatusApproved,
  'retired' => l10n.catalogStatusRetired,
  _ => l10n.catalogStatusLegacy,
};

PernitStatusBadgeTone _statusTone(String status) => switch (status) {
  'approved' => PernitStatusBadgeTone.success,
  'draft' => PernitStatusBadgeTone.pending,
  'retired' => PernitStatusBadgeTone.danger,
  _ => PernitStatusBadgeTone.neutral,
};

bool _hasPermission(String permission) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}

void _showFailure(BuildContext context, Failure failure) {
  PernitFeedback.error(
    context,
    FailureMessageLocalizer.messageForFailure(
      AppLocalizations.of(context)!,
      failure,
    ),
  );
}

Future<bool> _confirm(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(l10n.catalogConfirmDelete),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.commonDelete),
            ),
          ],
        ),
      ) ??
      false;
}
