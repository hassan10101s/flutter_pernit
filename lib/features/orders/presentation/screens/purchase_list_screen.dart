import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../core/routing/routes.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../domain/entities/purchase_order.dart';
import '../bloc/purchase_list_cubit.dart';
import '../bloc/orders_list_state.dart';
import '../widgets/purchase_filter_bar.dart';
import '../widgets/orders_list_body.dart';
import '../widgets/purchase_order_tile.dart';

class PurchaseListScreen extends StatelessWidget {
  const PurchaseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PurchaseListCubit>()..load(),
      child: const _PurchaseListView(),
    );
  }
}

class PurchaseListPanel extends StatefulWidget {
  const PurchaseListPanel({super.key});

  @override
  State<PurchaseListPanel> createState() => _PurchaseListPanelState();
}

class _PurchaseListPanelState extends State<PurchaseListPanel> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      children: [
        Column(
          children: [
            PurchaseFilterBar(
              searchController: _searchController,
              onSearchChanged: _onSearchChanged,
            ),
            Expanded(
              child:
                  BlocConsumer<
                    PurchaseListCubit,
                    OrdersListState<PurchaseOrder>
                  >(
                    listener: (context, state) {
                      if (state.failure != null) {
                        showFailure(context, state.failure!);
                      }
                    },
                    builder: (context, state) => OrdersListBody<PurchaseOrder>(
                      state: state,
                      emptyText: l10n.purchaseOrderNoOrders,
                      onRefresh: () => context.read<PurchaseListCubit>().load(),
                      onLoadMore: () =>
                          context.read<PurchaseListCubit>().loadMore(),
                      itemBuilder: (order) => PurchaseOrderTile(order: order),
                    ),
                  ),
            ),
          ],
        ),
        if (hasPermission(Permissions.addPurchaseOrder))
          Positioned(
            bottom: 16.r,
            right: 16.r,
            child: PernitFloatingActionButton(
              heroTag: 'purchase-list-create',
              tooltip: l10n.purchaseOrderCreate,
              onPressed: () async {
                final changed = await Navigator.pushNamed(
                  context,
                  Routes.purchaseOrderForm,
                );
                if (changed == true && context.mounted) {
                  context.read<PurchaseListCubit>().load();
                }
              },
              icon: Icons.add_rounded,
            ),
          ),
      ],
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) context.read<PurchaseListCubit>().setSearch(value);
    });
  }
}

class _PurchaseListView extends StatefulWidget {
  const _PurchaseListView();

  @override
  State<_PurchaseListView> createState() => _PurchaseListViewState();
}

class _PurchaseListViewState extends State<_PurchaseListView> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.purchaseOrdersTitle)),
      body: const PurchaseListPanel(),
    );
  }
}
