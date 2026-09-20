import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_sheet_header.dart';

class EntityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leading;
  final Widget? badge;
  final List<Widget> trailing;
  final List<Widget> footer;
  final VoidCallback? onTap;

  const EntityCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leading,
    this.badge,
    this.trailing = const [],
    this.footer = const [],
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 10.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(leading, color: PernitColors.primary),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: PernitColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (badge != null) ...[
                    SizedBox(width: 8.w),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 136.w),
                          child: badge!,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (trailing.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(
                    spacing: 4.w,
                    runSpacing: 4.h,
                    children: trailing,
                  ),
                ),
              ],
              if (footer.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Wrap(spacing: 6.w, runSpacing: 6.h, children: footer),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      'completed' || 'confirmed' => PernitStatusBadgeTone.success,
      'cancelled' => PernitStatusBadgeTone.danger,
      _ => PernitStatusBadgeTone.pending,
    };
    return PernitStatusBadge(label: status, tone: tone);
  }
}

class SmallInfo extends StatelessWidget {
  final String text;

  const SmallInfo(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: PernitColors.background,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String message;

  const EmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 36.r, color: PernitColors.textMuted),
          SizedBox(height: 8.h),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class SheetHeader extends StatelessWidget {
  final String title;

  const SheetHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) => PernitSheetHeader(title: title);
}

class ErrorScaffold extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;

  const ErrorScaffold({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              SizedBox(height: 12.h),
              PernitButton(
                label: l10n.commonRetry,
                icon: Icons.refresh_rounded,
                fullWidth: false,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
