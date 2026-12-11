import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

import '../models/operations_models.dart';

class AttendanceRecordCard extends StatelessWidget {
  final AttendanceRecordModel record;
  final VoidCallback onShowAuditHistory;

  const AttendanceRecordCard({
    super.key,
    required this.record,
    required this.onShowAuditHistory,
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
        border: Border.all(color: theme.colorScheme.surfaceDim),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.studentFullName} • ${AttendanceStatus.labelFa(record.status)}',
                  style: theme.textTheme.titleMedium,
                ),
                SizedBox(height: 4.h),
                Text(
                  'کلاس ${record.classroomName} • تاریخ ${record.date} (${record.sessionLabelFa})',
                  style: theme.textTheme.bodySmall,
                ),
                if (record.note.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    'توضیحات: ${record.note}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'تاریخچه تغییرات (AuditLog)',
            onPressed: onShowAuditHistory,
            icon: const Icon(
              Icons.history_rounded,
              color: AppColors.primary500,
            ),
          ),
        ],
      ),
    );
  }
}
