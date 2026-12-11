import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/operations_models.dart';

class AttendanceSheetStudentCard extends StatelessWidget {
  final int index;
  final AttendanceSheetStudentItem student;
  final ValueChanged<String> onStatusChanged;

  const AttendanceSheetStudentCard({
    super.key,
    required this.index,
    required this.student,
    required this.onStatusChanged,
  });

  Widget _buildStatusChoiceChip({
    required BuildContext context,
    required String statusValue,
    required String label,
    required Color activeColor,
  }) {
    final isSelected = student.status == statusValue;
    return ChoiceChip(
      backgroundColor: Theme.of(context).colorScheme.surfaceTint,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      selected: isSelected,
      selectedColor: activeColor,
      onSelected: (_) => onStatusChanged(statusValue),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: theme.colorScheme.surfaceDim,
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
                  '${index + 1}. ${student.fullName} (فرزند ${student.fatherName})',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                student.nationalCode,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              _buildStatusChoiceChip(
                context: context,
                statusValue: AttendanceStatus.present,
                label: 'حاضر',
                activeColor: AppColors.green,
              ),
              _buildStatusChoiceChip(
                context: context,
                statusValue: AttendanceStatus.late,
                label: 'تأخیر',
                activeColor: AppColors.yellow,
              ),
              _buildStatusChoiceChip(
                context: context,
                statusValue: AttendanceStatus.unexcusedAbsence,
                label: 'غایب غیرموجه',
                activeColor: AppColors.error,
              ),
              _buildStatusChoiceChip(
                context: context,
                statusValue: AttendanceStatus.excusedAbsence,
                label: 'غایب موجه',
                activeColor: AppColors.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
