import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../domain/entities/production_line.dart';
import '../bloc/production_line_cubit.dart';
import '../bloc/production_line_state.dart';
import 'production_line_form_screen.dart';

class ProductionLineListScreen extends StatelessWidget {
  const ProductionLineListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionLineCubit>()..load(),
      child: const _ProductionLineListView(),
    );
  }
}

class _ProductionLineListView extends StatefulWidget {
  const _ProductionLineListView();

  @override
  State<_ProductionLineListView> createState() =>
      _ProductionLineListViewState();
}

class _ProductionLineListViewState extends State<_ProductionLineListView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  int? _deletingId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ProductionLineCubit>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<ProductionLineCubit>().load(search: value.trim());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.prodLinesTitle)),
      body: BlocConsumer<ProductionLineCubit, ProductionLineState>(
        listener: (context, state) {
          if (state.failure != null) showFailure(context, state.failure!);
        },
        builder: (context, state) {
          return switch (state) {
            ProductionLineInitial() ||
            ProductionLineLoading(items: []) => RefreshIndicator(
              onRefresh: () => context.read<ProductionLineCubit>().load(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            ),
            ProductionLineFailure(:final items) when items.isEmpty =>
              PernitErrorView(
                message: FailureMessageLocalizer.messageForFailure(
                  l10n,
                  state.failure!,
                ),
                actionLabel: l10n.failureRetry,
                onRetry: () => context.read<ProductionLineCubit>().load(),
              ),
            _ => _buildBody(context, l10n, state),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'addProductionLine',
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ProductionLineState state,
  ) {
    final isLoadingMore = state is ProductionLineLoadingMore;
    return RefreshIndicator(
      onRefresh: () async => context.read<ProductionLineCubit>().load(),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 4.h),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  labelText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            _onSearchChanged('');
                          },
                          icon: const Icon(Icons.clear_rounded),
                        ),
                ),
              ),
            ),
          ),
          if (state.items.isEmpty)
            SliverFillRemaining(
              child: PernitEmptyState(
                icon: Icons.factory_rounded,
                message: l10n.emptyProdLines,
              ),
            )
          else ...[
            SliverPadding(
              padding: EdgeInsets.all(12.r),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  if (index >= state.items.length) {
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
                              : () => context
                                    .read<ProductionLineCubit>()
                                    .loadMore(),
                        ),
                      ),
                    );
                  }
                  return _ProductionLineTile(
                    line: state.items[index],
                    onDelete: () => _confirmDelete(context, state.items[index]),
                  );
                }, childCount: state.items.length + (state.hasMore ? 1 : 0)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showForm(BuildContext context) {
    Navigator.of(context).push<ProductionLine>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProductionLineCubit>(),
          child: const ProductionLineFormScreen(),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductionLine line) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.screenDeleteConfirmTitle),
          content: Text('${l10n.deleteLinePrefix} ${line.lineName}?'),
          actions: [
            TextButton(
              onPressed: _deletingId != null
                  ? null
                  : () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: _deletingId != null
                  ? null
                  : () async {
                      setDialogState(() => _deletingId = line.id);
                      final failure = await context
                          .read<ProductionLineCubit>()
                          .delete(line.id);
                      if (!ctx.mounted) return;
                      setDialogState(() => _deletingId = null);
                      if (failure == null) {
                        Navigator.of(ctx).pop();
                      }
                    },
              child: _deletingId == line.id
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonDelete),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductionLineTile extends StatelessWidget {
  final ProductionLine line;
  final VoidCallback onDelete;

  const _ProductionLineTile({required this.line, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        leading: MediaQuery.sizeOf(context).width >= 375
            ? const PernitIconDisc(Icons.precision_manufacturing_outlined)
            : null,
        title: Text(line.lineName),
        subtitle: line.description != null ? Text(line.description!) : null,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _showEditForm(context);
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 'edit', child: Text(l10n.commonEdit)),
            PopupMenuItem(value: 'delete', child: Text(l10n.commonDelete)),
          ],
        ),
      ),
    );
  }

  void _showEditForm(BuildContext context) {
    Navigator.of(context).push<ProductionLine>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProductionLineCubit>(),
          child: ProductionLineFormScreen(line: line),
        ),
      ),
    );
  }
}
