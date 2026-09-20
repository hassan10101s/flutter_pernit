import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../domain/entities/production_silo.dart';
import '../bloc/production_silo_cubit.dart';
import '../bloc/production_silo_state.dart';
import 'production_silo_detail_screen.dart';
import 'production_silo_form_screen.dart';

class ProductionSiloListScreen extends StatelessWidget {
  const ProductionSiloListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProductionSiloCubit>()..load(),
      child: const _ProductionSiloListView(),
    );
  }
}

class _ProductionSiloListView extends StatefulWidget {
  const _ProductionSiloListView();

  @override
  State<_ProductionSiloListView> createState() => _ProductionSiloListViewState();
}

class _ProductionSiloListViewState extends State<_ProductionSiloListView> {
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
      context.read<ProductionSiloCubit>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<ProductionSiloCubit>().load(search: value.trim());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.silosTitle)),
      body: BlocConsumer<ProductionSiloCubit, ProductionSiloState>(
        listener: (context, state) {
          if (state.failure != null) showFailure(context, state.failure!);
        },
        builder: (context, state) {
          return switch (state) {
            ProductionSiloInitial() || ProductionSiloLoading(items: []) =>
              RefreshIndicator(
                onRefresh: () => context.read<ProductionSiloCubit>().load(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                  ],
                ),
              ),
            ProductionSiloFailure(:final items) when items.isEmpty =>
              PernitErrorView(
                message: FailureMessageLocalizer.messageForFailure(l10n, state.failure!),
                actionLabel: l10n.failureRetry,
                onRetry: () => context.read<ProductionSiloCubit>().load(),
              ),
            _ => _buildBody(context, l10n, state),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'addSilo',
        onPressed: () => _showSiloForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n, ProductionSiloState state) {
    final isLoadingMore = state is ProductionSiloLoadingMore;
    return RefreshIndicator(
      onRefresh: () async => context.read<ProductionSiloCubit>().load(),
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
                icon: Icons.storage_rounded,
                message: l10n.emptySilos,
              ),
            )
          else ...[
            SliverPadding(
              padding: EdgeInsets.all(12.r),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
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
                                : () => context.read<ProductionSiloCubit>().loadMore(),
                          ),
                        ),
                      );
                    }
                    final silo = state.items[index];
                    return _ProductionSiloTile(
                      silo: silo,
                      onTap: () => _openDetail(context, silo),
                      onEdit: () => _showSiloForm(context, silo: silo),
                      onDelete: () => _confirmDelete(context, silo),
                    );
                  },
                  childCount: state.items.length + (state.hasMore ? 1 : 0),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, ProductionSilo silo) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductionSiloDetailScreen(siloId: silo.id),
      ),
    );
  }

  void _showSiloForm(BuildContext context, {ProductionSilo? silo}) {
    Navigator.of(context).push<ProductionSilo>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProductionSiloCubit>(),
          child: ProductionSiloFormScreen(silo: silo),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductionSilo silo) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.deleteConfirmation),
          content: Text('${l10n.deleteSiloMessage} ${silo.name}?'),
          actions: [
            TextButton(
              onPressed: _deletingId != null ? null : () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: _deletingId != null
                  ? null
                  : () async {
                      setDialogState(() => _deletingId = silo.id);
                      final failure = await context.read<ProductionSiloCubit>().delete(silo.id);
                      if (!ctx.mounted) return;
                      setDialogState(() => _deletingId = null);
                      if (failure == null) {
                        Navigator.of(ctx).pop();
                      }
                    },
              child: _deletingId == silo.id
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

class _ProductionSiloTile extends StatelessWidget {
  final ProductionSilo silo;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductionSiloTile({required this.silo, required this.onTap, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        onTap: onTap,
        title: Text(silo.name),
        subtitle: Text(
          '${l10n.siloCode}: ${silo.code} | ${l10n.siloQuantity}: ${silo.totalQuantityTon?.toStringAsFixed(2) ?? '0'} ${l10n.ton}',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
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
}
