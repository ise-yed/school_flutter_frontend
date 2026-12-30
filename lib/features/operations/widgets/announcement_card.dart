import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/operations_models.dart';

class AnnouncementCard extends StatelessWidget {
  final AnnouncementModel announcement;

  const AnnouncementCard({super.key, required this.announcement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: theme.colorScheme.surfaceDim),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  announcement.title,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Chip(
                backgroundColor: AppColors.statusConfirmedBg,

                label: Text(
                  announcement.targetLabelFa,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.statusConfirmedFg,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(announcement.body, style: theme.textTheme.bodySmall),
          SizedBox(height: 6.h),
          Text(
            'کانال‌ها: ${announcement.channels.join(", ")}',
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
