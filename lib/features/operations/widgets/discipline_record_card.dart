import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/operations_models.dart';

class DisciplineRecordCard extends StatelessWidget {
  final DisciplinaryRecordModel item;
  final VoidCallback onShowAuditHistory;
  final VoidCallback onEdit;

  const DisciplineRecordCard({
    super.key,
    required this.item,
    required this.onShowAuditHistory,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMerit =
        item.category == DisciplineCategory.merit || item.scoreImpact > 0;
    final canEdit =
        currentUserModel.isSchoolAdmin ||
        (item.createdBy != null &&
            item.createdBy.toString() == currentUserModel.id);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isMerit ? AppColors.green : AppColors.surfaceDim,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${item.studentFullName} (${item.classroomName ?? ""})',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: isMerit
                      ? AppColors.statusConfirmedBg
                      : AppColors.statusCancelledBg,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  item.categoryDisplay,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isMerit
                        ? AppColors.statusConfirmedFg
                        : AppColors.statusCancelledFg,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(item.description, style: theme.textTheme.bodyMedium),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'تاریخ: ${item.date} • نمره: ${item.scoreImpact} • ثبت: ${item.createdByName ?? "—"}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'تاریخچه تغییرات (AuditLog)',
                    onPressed: onShowAuditHistory,
                    icon: const Icon(
                      Icons.history_rounded,
                      size: 20,
                      color: AppColors.primary500,
                    ),
                  ),
                  if (canEdit)
                    IconButton(
                      tooltip: 'ویرایش',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
