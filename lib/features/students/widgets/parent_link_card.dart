import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/student_models.dart';

class ParentLinkCard extends StatelessWidget {
  final ParentStudentLinkModel link;
  final VoidCallback? onChangePhone;
  final VoidCallback? onVerify;
  final VoidCallback? onUnverify;

  const ParentLinkCard({
    super.key,
    required this.link,
    this.onChangePhone,
    this.onVerify,
    this.onUnverify,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: link.isVerified
              ? theme.colorScheme.surfaceDim
              : AppColors.yellow,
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
                  'دانش‌آموز: ${link.studentFullName} (کد ملی: ${link.studentNationalCode})',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: link.isVerified
                      ? AppColors.statusConfirmedBg
                      : AppColors.statusPendingPaymentBg,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  link.isVerified ? 'تأییدشده' : 'در انتظار تأیید مدرسه',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: link.isVerified
                        ? AppColors.statusConfirmedFg
                        : AppColors.statusPendingPaymentFg,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            'موبایل ولی (${link.relationDisplayFa}): ${link.parentPhone}',
            style: theme.textTheme.bodySmall,
          ),
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onChangePhone,
                icon: const Icon(
                  Icons.phone_callback_rounded,
                  size: 16,
                ),
                label: Text(
                  'تغییر شماره',
                  style: theme.textTheme.labelMedium,
                ),
              ),
              SizedBox(width: 8.w),
              if (!link.isVerified)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    fixedSize: const Size(125, 36),
                  ),
                  onPressed: onVerify,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('تأیید اتصال'),
                )
              else
                TextButton(
                  onPressed: onUnverify,
                  child: Text(
                    'لغو تأیید',
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
