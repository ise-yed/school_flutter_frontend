import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';

class SuperuserSchoolCard extends StatelessWidget {
  final SchoolModel school;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onAddAdmin;

  const SuperuserSchoolCard({
    super.key,
    required this.school,
    required this.onToggleActive,
    required this.onAddAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: theme.colorScheme.surfaceDim,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: AppColors.primary500.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary500,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      school.name,
                      style: theme.textTheme.headlineMedium,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'کد مدرسه: ${school.code}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                value: school.isActive,
                activeThumbColor: AppColors.primary500,
                onChanged: onToggleActive,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.w,
                  vertical: 4.h,
                ),
                decoration: BoxDecoration(
                  color: school.isActive
                      ? AppColors.statusConfirmedBg
                      : AppColors.statusCancelledBg,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  school.isActive ? 'فعال' : 'غیرفعال',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: school.isActive
                        ? AppColors.statusConfirmedFg
                        : AppColors.statusCancelledFg,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onAddAdmin,
                icon: const Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 18,
                ),
                label: const Text('تعریف ادمین مدرسه'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
