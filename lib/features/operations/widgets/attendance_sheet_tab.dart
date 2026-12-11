import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';

import '../bloc/operations_bloc.dart';
import '../models/operations_models.dart';
import 'attendance_sheet_student_card.dart';

class AttendanceSheetTab extends StatelessWidget {
  final List<ClassroomModel> classrooms;
  final int? selectedClassroomId;
  final String selectedJalaliDate;
  final int selectedSessionNumber;
  final AttendanceSheetModel? currentSheet;
  final ValueChanged<int?> onClassroomChanged;
  final ValueChanged<String> onDateChanged;
  final ValueChanged<int> onSessionChanged;
  final void Function(int studentIndex, String newStatus) onStudentStatusChanged;
  final VoidCallback onSubmit;

  const AttendanceSheetTab({
    super.key,
    required this.classrooms,
    required this.selectedClassroomId,
    required this.selectedJalaliDate,
    required this.selectedSessionNumber,
    required this.currentSheet,
    required this.onClassroomChanged,
    required this.onDateChanged,
    required this.onSessionChanged,
    required this.onStudentStatusChanged,
    required this.onSubmit,
  });

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showPersianDatePicker(
      context: context,
      initialDate: Jalali.now(),
      firstDate: Jalali(1400, 1),
      lastDate: Jalali(1415, 12),
    );
    if (picked != null) {
      final dateStr =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      onDateChanged(dateStr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<OperationsBloc, OperationsState>(
      buildWhen: (previous, current) =>
          current is AttendanceSheetLoadingState ||
          current is AttendanceSheetSuccessState ||
          current is AttendanceSheetFailedState ||
          current is BulkSubmitAttendanceLoadingState ||
          current is BulkSubmitAttendanceSuccessState ||
          current is BulkSubmitAttendanceFailedState,
      builder: (context, state) {
        final isSheetLoading = state is AttendanceSheetLoadingState;
        final isSubmitting = state is BulkSubmitAttendanceLoadingState;

        return Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
              color: theme.colorScheme.surfaceBright,
              child: Column(
                children: [
                  if (classrooms.isNotEmpty)
                    DropdownWidget(
                      height: 50,
                      hintText: 'انتخاب کلاس',
                      defaultTitle: classrooms
                          .where((c) => c.id == selectedClassroomId)
                          .map((c) => c.name)
                          .firstOrNull,
                      dataList: classrooms
                          .map((c) => FilterModel(name: c.name, code: c.id))
                          .toList(),
                      onChanged: (item) => onClassroomChanged(item?.code),
                    ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(context),
                          icon: const Icon(
                            Icons.calendar_month_rounded,
                            size: 18,
                          ),
                          label: Text('تاریخ: $selectedJalaliDate'),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: DropdownWidget(
                          height: 44,
                          enableSearch: false,
                          hintText: 'انتخاب زنگ',
                          defaultTitle: selectedSessionNumber == 0
                              ? 'روزانه (۰)'
                              : 'زنگ $selectedSessionNumber',
                          dataList: [
                            FilterModel(name: 'روزانه (۰)', code: 0),
                            ...List.generate(
                              6,
                              (i) => FilterModel(
                                name: 'زنگ ${i + 1}',
                                code: i + 1,
                              ),
                            ),
                          ],
                          onChanged: (item) {
                            if (item != null) {
                              onSessionChanged(item.code);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: isSheetLoading
                  ? GlobalLoadingSection()
                  : currentSheet == null || currentSheet!.students.isEmpty
                      ? const Center(
                          child: Text(
                            'دانش‌آموزی در این کلاس یافت نشد یا به این زنگ دسترسی ندارید.',
                          ),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
                          itemCount: currentSheet!.students.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final st = currentSheet!.students[index];
                            return AttendanceSheetStudentCard(
                              index: index,
                              student: st,
                              onStatusChanged: (status) =>
                                  onStudentStatusChanged(index, status),
                            );
                          },
                        ),
            ),
            if (currentSheet != null && currentSheet!.students.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                child: CustomElevatedButton(
                  loading: isSubmitting,
                  text:
                      'ثبت یک‌جای حضور و غیاب کلاس (${currentSheet!.students.length} نفر)',
                  onTap: onSubmit,
                ),
              ),
          ],
        );
      },
    );
  }
}
