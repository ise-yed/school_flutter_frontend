import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/student_models.dart';

class StudentCard extends StatelessWidget {
  final StudentModel student;
  final bool isAdmin;
  final VoidCallback? onAssignParent;
  final VoidCallback? onEdit;
  final VoidCallback? onExportActivityReport;
  const StudentCard({
    super.key,
    required this.student,
    this.isAdmin = false,
    this.onAssignParent,
    this.onEdit,
    this.onExportActivityReport,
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
            backgroundColor: AppColors.primary500.withValues(alpha: 0.12),
            child: Text(
              student.firstName.isNotEmpty
                  ? student.firstName.characters.first
                  : 'د',
              style: const TextStyle(
                color: AppColors.primary500,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${student.displayName} (فرزند ${student.fatherName.isNotEmpty ? student.fatherName : "—"})',
                  style: theme.textTheme.titleMedium,
                ),
                SizedBox(height: 4.h),
                Text(
                  'کد ملی: ${student.nationalCode} • کلاس: ${student.currentClassroomName ?? "ثبت‌نام نشده"}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isAdmin) ...[
            IconButton(
              tooltip: 'افزودن ولی',
              onPressed: onAssignParent,
              icon: const Icon(
                Icons.family_restroom_rounded,
                color: AppColors.primary500,
              ),
            ),
            IconButton(
              tooltip: 'ویرایش دانش‌آموز',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
          if (onExportActivityReport != null)
            IconButton(
              tooltip: 'خروجی اکسل کارنامه فعالیت دانش‌آموز',
              onPressed: onExportActivityReport,
              icon: const Icon(
                Icons.file_download_outlined,
                color: AppColors.primary500,
              ),
            ),
        ],
      ),
    );
  }
}
