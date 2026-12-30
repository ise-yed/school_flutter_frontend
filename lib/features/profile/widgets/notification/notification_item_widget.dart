import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/format_reminder_date.dart';
import 'package:school_flutter_frontend/features/profile/model/notification_model.dart';

class NotificationsItemWidget extends StatelessWidget {
  final bool isActive;
  final NotificationDoc notificationdata;
  final VoidCallback? onTap;

  const NotificationsItemWidget({
    super.key,
    this.isActive = true,
    required this.notificationdata,
    this.onTap,
  });

  Widget _buildTypeIcon(String type, BuildContext context) {
    Color bgColor;
    String iconPath;

    switch (type) {
      case 'announcement':
        bgColor = AppColors.primary500;
        iconPath = 'assets/icons/notification.svg';
        break;

      case 'attendance_alert':
        bgColor = AppColors.yellow;
        iconPath = 'assets/icons/calendar.svg';
        break;

      case 'discipline_notice':
        bgColor = AppColors.error;
        iconPath = 'assets/icons/warning.svg';
        break;

      case 'assessment_result':
        bgColor = AppColors.secondary;
        iconPath = 'assets/icons/check-circle.svg';
        break;

      default:
        bgColor = Theme.of(context).colorScheme.primary;
        iconPath = 'assets/icons/notification.svg';
        break;
    }

    return Container(
      height: 48.r,
      width: 48.r,
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SvgPicture.asset(
          iconPath,
          width: 22.r,
          height: 22.r,
          colorFilter: ColorFilter.mode(bgColor, BlendMode.srcIn),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = !notificationdata.isRead;
    final dateInfo = formatReminderDateTime(
      notificationdata.createdAt.toIso8601String(),
    );
    final dateStr = dateInfo['date'] ?? '';
    final timeStr = dateInfo['time'] ?? '';
    final formattedTime = timeStr.isNotEmpty
        ? '$dateStr  •  $timeStr'
        : dateStr;

    final theme = Theme.of(context);
    final cardBg = isUnread
        ? theme.colorScheme.primary.withValues(alpha: 0.05)
        : theme.colorScheme.shadow;

    final border = isUnread
        ? Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
            width: 1,
          )
        : null;

    return Container(
      margin: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 23.h),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20.r),
        border: border,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.1),
            blurRadius: 10.r,
            offset: Offset(0, 1.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(20.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTypeIcon(notificationdata.type, context),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notificationdata.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 14.5.sp,
                              ),
                            ),
                          ),
                          if (isUnread) ...[
                            SizedBox(width: 6.w),
                            Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        notificationdata.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12.sp,
                          color: isUnread
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        formattedTime,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.sp,
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
