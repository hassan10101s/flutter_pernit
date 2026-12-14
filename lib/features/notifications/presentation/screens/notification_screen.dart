import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../notifications/presentation/bloc/notification_cubit.dart';
import '../../../notifications/presentation/bloc/notification_state.dart';
import '../../domain/entities/notification.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<NotificationCubit>().loadMore();
    }
  }

  Future<void> _refreshNotifications() async {
    final cubit = context.read<NotificationCubit>();
    cubit.refresh();
    await cubit.stream.firstWhere(
      (s) => s is NotificationLoaded || s is NotificationError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationTitle),
        actions: [
          BlocBuilder<NotificationCubit, NotificationState>(
            builder: (context, state) {
              if (state is NotificationLoaded && state.unreadCount > 0) {
                return PernitActionIconButton(
                  icon: Icons.done_all_rounded,
                  tooltip: l10n.notificationMarkAllRead,
                  onPressed: () =>
                      context.read<NotificationCubit>().markAllRead(),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<NotificationCubit, NotificationState>(
        listener: (context, state) {},
        builder: (context, state) {
          return switch (state) {
            NotificationInitial() || NotificationLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            NotificationLoaded s => _buildLoaded(l10n, s),
            NotificationError s => _buildError(l10n, s),
          };
        },
      ),
    );
  }

  Widget _buildLoaded(AppLocalizations l10n, NotificationLoaded state) {
    if (state.notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshNotifications,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          children: [
            SizedBox(height: MediaQuery.sizeOf(context).height * 0.24),
            Icon(
              Icons.notifications_off_outlined,
              size: 64.r,
              color: PernitColors.textMuted,
            ),
            verticalSpace(16),
            Center(
              child: Text(
                l10n.notificationEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: PernitColors.textMuted,
                  fontSize: 16.sp,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshNotifications,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
        controller: _scrollController,
        itemCount: state.notifications.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.notifications.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _NotificationItem(
            notification: state.notifications[index],
            onTap: () {
              context.read<NotificationCubit>().markRead(
                state.notifications[index].id,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildError(AppLocalizations l10n, NotificationError state) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 64.r, color: PernitColors.danger),
          verticalSpace(16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.w),
            child: Text(
              FailureMessageLocalizer.messageForFailure(l10n, state.failure),
              textAlign: TextAlign.center,
              style: TextStyle(color: PernitColors.textMuted, fontSize: 16.sp),
            ),
          ),
          verticalSpace(16),
          PernitButton(
            fullWidth: false,
            height: 44,
            variant: PernitButtonVariant.outlined,
            onPressed: () => context.read<NotificationCubit>().refresh(),
            icon: Icons.refresh_rounded,
            label: l10n.notificationRetry,
          ),
        ],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final Notification notification;
  final VoidCallback onTap;

  const _NotificationItem({required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      color: notification.isRead
          ? PernitColors.surface
          : PernitColors.primarySurface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Badge(
                isLabelVisible: !notification.isRead,
                backgroundColor: PernitColors.primary,
                smallSize: 9,
                child: _typeIcon(),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontWeight: notification.isRead
                                  ? FontWeight.normal
                                  : FontWeight.w600,
                              fontSize: 14.sp.clamp(14, 17).toDouble(),
                              color: PernitColors.textStrong,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        horizontalSpace(8),
                        Text(
                          _formatTime(l10n, notification.createdAt),
                          style: TextStyle(
                            fontSize: 12.sp.clamp(11, 13).toDouble(),
                            color: PernitColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    verticalSpace(4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 13.sp.clamp(13, 15).toDouble(),
                        color: PernitColors.textMuted,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeIcon() {
    final (
      Color color,
      IconData icon,
    ) = switch (notification.notificationType) {
      NotificationType.success => (
        PernitColors.success,
        Icons.check_circle_outline,
      ),
      NotificationType.warning => (
        PernitColors.amberDark,
        Icons.warning_amber_outlined,
      ),
      NotificationType.error => (PernitColors.danger, Icons.error_outline),
      NotificationType.info => (PernitColors.primary, Icons.info_outline),
    };
    return PernitIconDisc(icon, color: color, size: 36);
  }

  String _formatTime(AppLocalizations l10n, DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return l10n.notificationJustNow;
    if (diff.inMinutes < 60) return l10n.notificationMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.notificationHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.notificationDaysAgo(diff.inDays);
    return '${dt.month}/${dt.day}';
  }
}

Widget verticalSpace(double height) => SizedBox(height: height.h);
Widget horizontalSpace(double width) => SizedBox(width: width.w);
