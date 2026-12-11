import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';

class AcademicYearCard extends StatelessWidget {
  final AcademicYearModel academicYear;
  final VoidCallback? onSetCurrent;
  final VoidCallback? onDelete;

  const AcademicYearCard({
    super.key,
    required this.academicYear,
    this.onSetCurrent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: academicYear.isCurrent
              ? AppColors.primary500
              : theme.colorScheme.surfaceDim,
          width: academicYear.isCurrent ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(academicYear.title, style: theme.textTheme.titleMedium),
                SizedBox(height: 4.h),
                Text(
                  'از ${academicYear.startDate} تا ${academicYear.endDate}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (academicYear.isCurrent)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 4.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.statusConfirmedBg,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'سال جاری',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.statusConfirmedFg,
                ),
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: onSetCurrent,
                  icon: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: const Text('تبدیل به سال جاری'),
                ),
                IconButton(
                  tooltip: 'حذف سال تحصیلی',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 20,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
