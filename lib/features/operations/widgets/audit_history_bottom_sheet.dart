import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';

import '../bloc/operations_bloc.dart';

class AuditHistoryBottomSheet extends StatelessWidget {
  final String title;
  final int recordId;
  final bool isAttendance;
  final bool isAssessment;
  const AuditHistoryBottomSheet({
    super.key,
    required this.title,
    required this.recordId,
    required this.isAttendance,
    this.isAssessment = false,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required int recordId,
    required bool isAttendance,
    bool isAssessment = false,
  }) {
    BlocProvider.of<OperationsBloc>(context).add(
      GetRecordAuditHistoryEvent(
        recordId: recordId,
        isAttendance: isAttendance,
        isAssessment: isAssessment,
      ),
    );

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => AuditHistoryBottomSheet(
        title: title,
        recordId: recordId,
        isAttendance: isAttendance,
        isAssessment: isAssessment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<OperationsBloc, OperationsState>(
      buildWhen: (previous, current) =>
          current is RecordAuditHistoryLoadingState ||
          current is RecordAuditHistorySuccessState ||
          current is RecordAuditHistoryFailedState,
      builder: (context, state) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.headlineMedium),
                SizedBox(height: 12.h),
                if (state is RecordAuditHistoryLoadingState)
                  SizedBox(height: 160.h, child: GlobalLoadingSection())
                else if (state is RecordAuditHistoryFailedState)
                  Text(
                    state.message,
                    style: const TextStyle(color: AppColors.error),
                  )
                else if (state is RecordAuditHistorySuccessState)
                  if (state.logs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('هیچ سابقه تغییری ثبت نشده است.'),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: 340.h),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: state.logs.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 10.h),
                        itemBuilder: (context, i) {
                          final log = state.logs[i];
                          return Container(
                            padding: EdgeInsets.all(12.r),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceBright,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: theme.colorScheme.surfaceDim,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${log.actionLabelFa} توسط ${log.actorName ?? "کاربر"}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      log.actorRole ?? '',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6.h),
                                ...log.changes.entries.map((entry) {
                                  final val = entry.value;
                                  if (val is Map) {
                                    return Text(
                                      '• ${entry.key}: «${val['old'] ?? "—"}» ⬅ «${val['new'] ?? "—"}»',
                                      style: theme.textTheme.bodySmall,
                                    );
                                  }
                                  return Text(
                                    '• ${entry.key}: $val',
                                    style: theme.textTheme.bodySmall,
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}
