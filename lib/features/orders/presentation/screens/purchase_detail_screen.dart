import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/purchase_order_detail.dart';
import '../bloc/purchase_detail_cubit.dart';
import '../bloc/purchase_lifecycle_cubit.dart';
import '../bloc/order_details_state.dart';
import '../bloc/order_action_state.dart';
import '../widgets/helpers.dart';
import '../widgets/entity_card.dart';
import '../widgets/orders_list_body.dart';
import '../widgets/purchase_detail_sheet.dart';

class PurchaseDetailScreen extends StatelessWidget {
  final int orderId;

  const PurchaseDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PurchaseDetailCubit>()..load(orderId)),
        BlocProvider(
          create: (_) => sl<PurchaseLifecycleCubit>()..load(orderId),
        ),
      ],
      child: _PurchaseDetailView(orderId: orderId),
    );
  }
}

class _PurchaseDetailView extends StatelessWidget {
  final int orderId;

  const _PurchaseDetailView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseDetailCubit>();
    return BlocConsumer<
      PurchaseLifecycleCubit,
      OrderActionState<PurchaseOrder>
    >(
      listener: (context, state) {
        if (state.failure != null) showFailure(context, state.failure!);
      },
      builder: (context, lifecycleState) {
        final order = lifecycleState.item;
        final isWorking =
            lifecycleState is OrderActionSubmitting<PurchaseOrder>;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.purchaseOrdersTitle),
            actions: [
              if (order != null &&
                  hasPermission(
                    order.isClosed
                        ? Permissions.reopenPurchaseOrder
                        : Permissions.closePurchaseOrder,
                  ))
                IconButton(
                  tooltip: order.isClosed
                      ? l10n.purchaseOrderReopen
                      : l10n.purchaseOrderClose,
                  onPressed: isWorking
                      ? null
                      : () => _changeLifecycle(context, order),
                  icon: Icon(
                    order.isClosed
                        ? Icons.lock_open_outlined
                        : Icons.lock_outline_rounded,
                  ),
                ),
            ],
          ),
          floatingActionButton:
              order != null &&
                  !order.isClosed &&
                  hasPermission(Permissions.addPurchaseOrderDetail)
              ? PernitFloatingActionButton(
                  heroTag: 'purchase-detail-create',
                  tooltip: l10n.purchaseOrderDetailCreate,
                  onPressed: () =>
                      showPurchaseDetailSheet(context, orderId: orderId),
                  icon: Icons.add_rounded,
                )
              : null,
          body: Column(
            children: [
              if (order != null) _PurchaseOrderHeader(order: order),
              Expanded(
                child:
                    BlocConsumer<
                      PurchaseDetailCubit,
                      OrderDetailsState<PurchaseOrderDetail>
                    >(
                      listener: (context, state) {
                        if (state.failure != null) {
                          showFailure(context, state.failure!);
                        }
                      },
                      builder: (context, state) =>
                          DetailsBody<PurchaseOrderDetail>(
                            state: state,
                            emptyText: l10n.purchaseOrderDetailNoItems,
                            onRefresh: () async {
                              await Future.wait([
                                cubit.load(orderId),
                                context.read<PurchaseLifecycleCubit>().load(
                                  orderId,
                                ),
                              ]);
                            },
                            onLoadMore: cubit.loadMore,
                            itemBuilder: (detail) => _PurchaseDetailTile(
                              detail: detail,
                              orderId: orderId,
                            ),
                          ),
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeLifecycle(
    BuildContext context,
    PurchaseOrder order,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final prompt = await promptPurchaseLifecycleReason(
      context,
      closing: !order.isClosed,
    );
    if (prompt == null || !context.mounted) return;
    final lifecycle = context.read<PurchaseLifecycleCubit>();
    final succeeded = order.isClosed
        ? await lifecycle.reopenOrder(order.id, reason: prompt)
        : await lifecycle.closeOrder(order.id, reason: prompt);
    if (succeeded && context.mounted) {
      await context.read<PurchaseDetailCubit>().load(order.id);
      if (context.mounted) {
        PernitFeedback.success(
          context,
          order.isClosed
              ? l10n.purchaseOrderReopenSuccess
              : l10n.purchaseOrderCloseSuccess,
        );
      }
    }
  }
}

class _PurchaseOrderHeader extends StatelessWidget {
  final PurchaseOrder order;

  const _PurchaseOrderHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.supplierName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PernitStatusBadge(
                label: order.isClosed
                    ? l10n.purchaseOrderClosed
                    : l10n.purchaseOrderOpen,
                tone: order.isClosed
                    ? PernitStatusBadgeTone.neutral
                    : PernitStatusBadgeTone.success,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              SmallInfo(purchaseStatusLabel(l10n, order.status)),
              SmallInfo(
                '${l10n.purchaseOrderTotalQuantity}: ${order.totalQuantity}',
              ),
              SmallInfo(
                '${l10n.purchaseOrderTotalAmount}: ${order.totalAmount}',
              ),
              if (order.createdByUsername != null)
                SmallInfo(
                  '${l10n.purchaseOrderCreatedBy}: ${order.createdByUsername}',
                ),
            ],
          ),
          if (order.isClosed) ...[
            SizedBox(height: 8.h),
            Text(
              l10n.purchaseOrderClosedReadOnly,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _PurchaseDetailTile extends StatelessWidget {
  final PurchaseOrderDetail detail;
  final int orderId;

  const _PurchaseDetailTile({required this.detail, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseDetailCubit>();
    return EntityCard(
      title: detail.rawMaterialName,
      subtitle:
          '${l10n.purchaseOrderDetailQuantity}: ${detail.quantity} ${detail.unitName}',
      leading: Icons.inventory_2_outlined,
      footer: [
        SmallInfo(
          '${l10n.purchaseOrderReceivedQuantity}: ${detail.receivedQuantity}',
        ),
        SmallInfo('${l10n.purchaseOrderAvailable}: ${detail.available}'),
        if (detail.priceUnit != null)
          Directionality(
            textDirection: TextDirection.ltr,
            child: SmallInfo(detail.priceUnit!),
          ),
      ],
      trailing: [
        if (!detail.purchaseOrderIsClosed) ...[
          if (hasPermission(Permissions.changePurchaseOrderDetail))
            PernitActionIconButton(
              tooltip: l10n.screenEditAction,
              onPressed: () => showPurchaseDetailSheet(
                context,
                orderId: orderId,
                detail: detail,
              ),
              icon: Icons.edit_outlined,
            ),
          if (hasPermission(Permissions.deletePurchaseOrderDetail))
            PernitActionIconButton(
              tooltip: l10n.screenDeleteAction,
              onPressed: () async {
                if (await confirm(
                  context,
                  l10n.purchaseOrderDetailDeleteConfirm,
                )) {
                  await cubit.delete(detail.id);
                }
              },
              icon: Icons.delete_outline,
            ),
        ],
      ],
    );
  }
}
