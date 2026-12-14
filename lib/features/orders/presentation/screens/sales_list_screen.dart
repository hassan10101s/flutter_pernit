import '../../../../design_system/status_indicators/order_status_label.dart';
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
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../domain/entities/sales_order.dart';
import '../bloc/sales_list_cubit.dart';
import '../bloc/orders_list_state.dart';
import '../widgets/helpers.dart';
import '../widgets/entity_card.dart';
import '../widgets/orders_list_body.dart';

class SalesListScreen extends StatelessWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesListCubit>()..load(),
      child: const _SalesListView(),
    );
  }
}

class SalesListPanel extends StatefulWidget {
  const SalesListPanel({super.key});

  @override
  State<SalesListPanel> createState() => _SalesListPanelState();
}

class _SalesListPanelState extends State<SalesListPanel> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  String? _currentStatus;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesListCubit>();

    return Stack(
      children: [
        Column(
          children: [
            if (hasPermission(Permissions.completeRawMaterialSale))
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
                child: PernitButton(
                  label: l10n.bulkRawSaleTitle,
                  icon: Icons.local_shipping_outlined,
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.bulkRawSale),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 4.h),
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
            BlocBuilder<SalesListCubit, OrdersListState<SalesOrder>>(
              builder: (context, _) => Padding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 4.h),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final status in [
                        null,
                        'draft',
                        'confirmed',
                        'completed',
                        'cancelled',
                      ]) ...[
                        if (status != null) SizedBox(width: 6.w),
                        ChoiceChip(
                          label: Text(
                            status == null
                                ? l10n.purchaseOrderAll
                                : orderStatusLabel(l10n, status),
                          ),
                          selected: _currentStatus == status,
                          onSelected: (_) {
                            _currentStatus = status;
                            cubit.load(
                              search: _searchController.text.trim(),
                              status: status,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocConsumer<SalesListCubit, OrdersListState<SalesOrder>>(
                listener: (context, state) {
                  if (state.failure != null) {
                    showFailure(context, state.failure!);
                  }
                },
                builder: (context, state) => OrdersListBody<SalesOrder>(
                  state: state,
                  emptyText: l10n.salesOrderNoOrders,
                  onRefresh: () => cubit.load(),
                  onLoadMore: () => cubit.loadMore(),
                  itemBuilder: (order) => _SalesOrderTile(order: order),
                ),
              ),
            ),
          ],
        ),
        if (hasPermission(Permissions.addSalesOrder))
          Positioned(
            bottom: 16.r,
            right: 16.r,
            child: PernitFloatingActionButton(
              heroTag: 'sales-list-create',
              tooltip: l10n.salesOrderCreate,
              onPressed: () async {
                final changed = await Navigator.pushNamed(
                  context,
                  Routes.salesOrderForm,
                );
                if (changed == true && context.mounted) {
                  cubit.load();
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
      if (mounted) {
        context.read<SalesListCubit>().setSearch(value);
      }
    });
  }
}

class _SalesListView extends StatefulWidget {
  const _SalesListView();

  @override
  State<_SalesListView> createState() => _SalesListViewState();
}

class _SalesListViewState extends State<_SalesListView> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesListCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.salesOrdersTitle)),
      floatingActionButton: hasPermission(Permissions.addSalesOrder)
          ? PernitFloatingActionButton(
              heroTag: 'sales-list-create',
              tooltip: l10n.salesOrderCreate,
              onPressed: () async {
                final changed = await Navigator.pushNamed(
                  context,
                  Routes.salesOrderForm,
                );
                if (changed == true && context.mounted) {
                  cubit.load();
                }
              },
              icon: Icons.add_rounded,
            )
          : null,
      body: const SalesListPanel(),
    );
  }
}

class _SalesOrderTile extends StatelessWidget {
  final SalesOrder order;

  const _SalesOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesListCubit>();
    return EntityCard(
      title: order.orderNo,
      subtitle: order.customerName,
      leading: Icons.point_of_sale_outlined,
      badge: StatusBadge(status: order.status),
      footer: [
        if (order.deliveryDate != null) SmallInfo(dateText(order.deliveryDate)),
        if (order.totalOrdered != null)
          SmallInfo('${l10n.salesOrderTotalOrdered}: ${order.totalOrdered}'),
        if (order.totalLoaded != null)
          SmallInfo('${l10n.salesOrderTotalLoaded}: ${order.totalLoaded}'),
      ],
      trailing: [
        PernitActionIconButton(
          tooltip: l10n.salesOrderStatusTitle,
          onPressed: () => Navigator.pushNamed(
            context,
            Routes.salesOrderStatus,
            arguments: order.id,
          ),
          icon: Icons.tune_outlined,
        ),
        if (hasPermission(Permissions.changeSalesOrder))
          PernitActionIconButton(
            tooltip: l10n.screenEditAction,
            onPressed: () async {
              final changed = await Navigator.pushNamed(
                context,
                Routes.salesOrderForm,
                arguments: order.id,
              );
              if (changed == true && context.mounted) {
                cubit.load();
              }
            },
            icon: Icons.edit_outlined,
          ),
        if (hasPermission(Permissions.deleteSalesOrder))
          PernitActionIconButton(
            tooltip: l10n.screenDeleteAction,
            onPressed: () async {
              if (await confirm(context, l10n.salesOrderDeleteConfirm)) {
                await cubit.delete(order.id);
              }
            },
            icon: Icons.delete_outline,
          ),
      ],
      onTap: () => Navigator.pushNamed(
        context,
        Routes.salesOrderDetail,
        arguments: order.id,
      ),
    );
  }
}
