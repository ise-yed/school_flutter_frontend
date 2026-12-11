import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';

class StaffCard extends StatelessWidget {
  final StaffMemberModel staff;
  final bool isSelf;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const StaffCard({
    super.key,
    required this.staff,
    required this.isSelf,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: theme.colorScheme.surfaceDim),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary500.withValues(
              alpha: 0.12,
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary500,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.fullName,
                  style: theme.textTheme.titleMedium,
                ),
                SizedBox(height: 2.h),
                Text(
                  '${staff.roleDisplayFa} • نام کاربری: ${staff.username}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'ویرایش',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
          if (!isSelf)
            IconButton(
              tooltip: 'حذف کادر / معلم',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}
