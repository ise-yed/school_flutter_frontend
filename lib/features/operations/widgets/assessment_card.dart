import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/assessment_models.dart';

class AssessmentCard extends StatelessWidget {
  final AssessmentModel item;
  final VoidCallback onTap;
  final VoidCallback onExportExcel;
  final VoidCallback onShowHistory;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AssessmentCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onExportExcel,
    required this.onShowHistory,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canModify =
        currentUserModel.isSchoolAdmin ||
        (item.createdBy != null &&
            item.createdBy.toString() == currentUserModel.id);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: item.isPublishedToParents
              ? AppColors.primary500.withValues(alpha: 0.45)
              : theme.colorScheme.surfaceDim,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item.title} • ${item.subjectName}',
                            style: theme.textTheme.titleMedium,
                          ),
                          SizedBox(height: 3.h),
                          Text(
                            'کلاس ${item.classroomName} • ${item.assessmentTypeDisplay} • ${item.date}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: item.isPublishedToParents
                            ? AppColors.statusConfirmedBg
                            : AppColors.statusPendingPaymentBg,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        item.isPublishedToParents ? 'منتشرشده' : 'خصوصی',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: item.isPublishedToParents
                              ? AppColors.statusConfirmedFg
                              : AppColors.statusPendingPaymentFg,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 6.h,
                  children: [
                    _InfoBadge(
                      icon: Icons.people_outline_rounded,
                      label:
                          'ثبت‌شده: ${item.gradedCount} از ${item.totalStudentsCount}',
                    ),
                    _InfoBadge(
                      icon: Icons.grading_rounded,
                      label: item.isNumeric
                          ? 'عددی (از ${formatNumericScore(item.maxScore)})'
                          : 'توصیفی',
                    ),
                    if (item.isNumeric && item.averageScore != null)
                      _InfoBadge(
                        icon: Icons.analytics_outlined,
                        label:
                            'میانگین: ${formatNumericScore(item.averageScore!)}',
                        highlight: true,
                      ),
                  ],
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'ثبت: ${item.createdByName ?? "—"}',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'خروجی اکسل ریزنمرات',
                          onPressed: onExportExcel,
                          icon: const Icon(
                            Icons.file_download_outlined,
                            size: 20,
                            color: AppColors.primary500,
                          ),
                        ),
                        IconButton(
                          tooltip: 'تاریخچه تغییرات',
                          onPressed: onShowHistory,
                          icon: const Icon(
                            Icons.history_rounded,
                            size: 20,
                            color: AppColors.primary500,
                          ),
                        ),
                        if (canModify) ...[
                          IconButton(
                            tooltip: 'ویرایش مشخصات',
                            onPressed: onEdit,
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                          IconButton(
                            tooltip: 'حذف ارزشیابی',
                            onPressed: onDelete,
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _InfoBadge({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.primary50
            : theme.colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14.r,
            color: highlight
                ? AppColors.primary500
                : theme.colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: highlight ? AppColors.primary500 : null,
            ),
          ),
        ],
      ),
    );
  }
}
