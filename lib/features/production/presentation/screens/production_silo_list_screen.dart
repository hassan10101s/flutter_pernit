import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/permissions.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../domain/entities/production_silo.dart';
import '../bloc/production_silo_cubit.dart';
import '../bloc/production_silo_state.dart';
import '../production_workflow_presentation.dart';
import 'production_silo_detail_screen.dart';
import 'widgets/silo_action_buttons.dart';
import 'widgets/silo_visual.dart';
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
  State<_ProductionSiloListView> createState() =>
      _ProductionSiloListViewState();
}

class _ProductionSiloListViewState extends State<_ProductionSiloListView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  bool _openingLoad = false;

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
    setState(() {});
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
        builder: (context, state) => _buildBody(context, l10n, state),
      ),
      floatingActionButton: hasSiloPermission(Permissions.addProductionSilo)
          ? FloatingActionButton(
              heroTag: 'addSilo',
              onPressed: () => _showSiloForm(context),
              child: const Icon(Icons.add_rounded),
            )
          : null,
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ProductionSiloState state,
  ) {
    final isLoadingMore = state is ProductionSiloLoadingMore;
    final canViewOrder = hasSiloPermission(Permissions.viewProductionOrder);
    final canFill = hasSiloPermission(Permissions.fillProductionSilo);
    final canWithdraw =
        canViewOrder && hasSiloPermission(Permissions.consumeProductionSilo);
    final canTransfer = hasSiloPermission(Permissions.transferProductionSilo);
    final canReturn = hasSiloPermission(Permissions.returnProductionSilo);
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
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
              hasScrollBody: false,
              child: switch (state) {
                ProductionSiloInitial() || ProductionSiloLoading() =>
                  const Center(child: CircularProgressIndicator()),
                ProductionSiloFailure(failure: final failure?) =>
                  PernitErrorView(
                    message: FailureMessageLocalizer.messageForFailure(
                      l10n,
                      failure,
                    ),
                    actionLabel: l10n.failureRetry,
                    onRetry: () => _refresh(context),
                  ),
                _ => PernitEmptyState(
                  icon: Icons.storage_rounded,
                  message: l10n.emptySilos,
                ),
              },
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
                                    .read<ProductionSiloCubit>()
                                    .loadMore(),
                        ),
                      ),
                    );
                  }
                  final silo = state.items[index];
                  return _ProductionSiloTile(
                    silo: silo,
                    onTap: () => _openDetail(context, silo),
                    onFill: canFill && !_openingLoad
                        ? () => _openLoad(context, silo)
                        : null,
                    onWithdraw:
                        (silo.totalQuantityKg ?? 0) > 0 &&
                            ((canWithdraw &&
                                    silo.availableForProductionKg > 0) ||
                                canTransfer ||
                                canReturn)
                        ? () => _openDetail(context, silo, showWithdraw: true)
                        : null,
                    onHistory: () =>
                        _openDetail(context, silo, showHistory: true),
                  );
                }, childCount: state.items.length + (state.hasMore ? 1 : 0)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openLoad(BuildContext context, ProductionSilo silo) async {
    if (_openingLoad) return;
    setState(() => _openingLoad = true);
    try {
      final loaded = await openStandaloneSiloLoad(context, silo);
      if (loaded && context.mounted) await _refresh(context);
    } finally {
      if (mounted) setState(() => _openingLoad = false);
    }
  }

  Future<void> _refresh(BuildContext context) => context
      .read<ProductionSiloCubit>()
      .load(search: _searchController.text.trim());

  Future<void> _openDetail(
    BuildContext context,
    ProductionSilo silo, {
    bool showHistory = false,
    bool showWithdraw = false,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductionSiloDetailScreen(
          siloId: silo.id,
          showHistory: showHistory,
          showWithdraw: showWithdraw,
        ),
      ),
    );
    if (context.mounted) await _refresh(context);
  }

  void _showSiloForm(BuildContext context) {
    Navigator.of(context).push<ProductionSilo>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProductionSiloCubit>(),
          child: const ProductionSiloFormScreen(),
        ),
      ),
    );
  }
}

class _ProductionSiloTile extends StatelessWidget {
  final ProductionSilo silo;
  final VoidCallback onTap;
  final VoidCallback? onFill;
  final VoidCallback? onWithdraw;
  final VoidCallback onHistory;

  const _ProductionSiloTile({
    required this.silo,
    required this.onTap,
    required this.onFill,
    required this.onWithdraw,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    color: PernitColors.surface,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: PernitColors.borderMuted),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: PernitColors.borderSoft,
              foregroundColor: PernitColors.primary,
              child: Icon(Icons.storage_rounded),
            ),
            title: Text(
              silo.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text([silo.code, ?silo.productionLineName].join(' · ')),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: onTap,
          ),
          const SizedBox(height: 6),
          SiloVisual(silo: silo),
          const SizedBox(height: 14),
          SiloActionButtons(
            onFill: onFill,
            onWithdraw: onWithdraw,
            onHistory: onHistory,
          ),
        ],
      ),
    ),
  );
}
