import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';

class ClassroomCard extends StatelessWidget {
  final ClassroomModel classroom;
  final bool isAdmin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ClassroomCard({
    super.key,
    required this.classroom,
    this.isAdmin = false,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: theme.colorScheme.surfaceDim),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: AppColors.primary500.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: const Icon(
              Icons.class_rounded,
              color: AppColors.primary500,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(classroom.name, style: theme.textTheme.headlineMedium),
                SizedBox(height: 4.h),
                Text(
                  'پایه ${classroom.gradeTitle} • سال تحصیلی ${classroom.academicYearTitle}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isAdmin) ...[
            IconButton(
              tooltip: 'ویرایش کلاس',
              onPressed: onEdit,
              icon: const Icon(
                Icons.edit_outlined,
                color: AppColors.primary500,
              ),
            ),
            IconButton(
              tooltip: 'حذف کلاس',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
