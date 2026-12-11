import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:school_flutter_frontend/features/students/models/student_models.dart';
import 'package:toastification/toastification.dart';

import '../bloc/operations_bloc.dart';
import '../models/operations_models.dart';

class DisciplineFormBottomSheet extends StatefulWidget {
  final DisciplinaryRecordModel? existing;
  final List<StudentModel> students;
  final String defaultDate;
  final VoidCallback onSuccess;

  const DisciplineFormBottomSheet({
    super.key,
    this.existing,
    required this.students,
    required this.defaultDate,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    DisciplinaryRecordModel? existing,
    required List<StudentModel> students,
    required String defaultDate,
    required VoidCallback onSuccess,
  }) async {
    if (students.isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'دانش‌آموزی یافت نشد',
        content: 'هیچ دانش‌آموز فعالی در کلاس‌های شما ثبت نشده است.',
        status: ToastificationType.warning,
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => DisciplineFormBottomSheet(
        existing: existing,
        students: students,
        defaultDate: defaultDate,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<DisciplineFormBottomSheet> createState() =>
      _DisciplineFormBottomSheetState();
}

class _DisciplineFormBottomSheetState extends State<DisciplineFormBottomSheet> {
  late int? _selectedStudentId;
  late String _selectedCategory;
  late String _selectedDate;
  late final TextEditingController _descCtrl;
  late final TextEditingController _scoreCtrl;

  @override
  void initState() {
    super.initState();
    _selectedStudentId = widget.existing?.student ?? widget.students.first.id;
    _selectedCategory =
        widget.existing?.category ?? DisciplineCategory.behavioral;
    _selectedDate = widget.existing?.date ?? widget.defaultDate;
    _descCtrl =
        TextEditingController(text: widget.existing?.description ?? '');
    _scoreCtrl = TextEditingController(
      text: (widget.existing?.scoreImpact ?? 0).toString(),
    );
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _scoreCtrl.dispose();
    super.dispose();
  }

  Future<String?> _pickJalaliDate(BuildContext context) async {
    final picked = await showPersianDatePicker(
      context: context,
      initialDate: Jalali.now(),
      firstDate: Jalali(1400, 1),
      lastDate: Jalali(1415, 12),
    );
    if (picked == null) return null;
    return '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<OperationsBloc>(context);

    return BlocConsumer<OperationsBloc, OperationsState>(
      listenWhen: (previous, current) =>
          current is SaveDisciplinaryRecordSuccessState ||
          current is SaveDisciplinaryRecordFailedState,
      listener: (context, state) {
        if (state is SaveDisciplinaryRecordSuccessState) {
          Navigator.pop(context);
          widget.onSuccess();
          showCustomSnackBar(
            context: context,
            title: 'موفق',
            content: widget.existing == null
                ? 'مورد انضباطی / تشویقی ثبت شد.'
                : 'پرونده انضباطی بروزرسانی شد.',
            status: ToastificationType.success,
          );
        } else if (state is SaveDisciplinaryRecordFailedState) {
          showCustomSnackBar(
            context: context,
            title: 'خطا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is SaveDisciplinaryRecordLoadingState ||
          current is SaveDisciplinaryRecordSuccessState ||
          current is SaveDisciplinaryRecordFailedState,
      builder: (context, state) {
        final saving = state is SaveDisciplinaryRecordLoadingState;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? 'ثبت مورد انضباطی / تشویقی جدید'
                    : 'ویرایش پرونده انضباطی',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 16.h),
              if (widget.existing == null) ...[
                DropdownWidget(
                  hintText: 'انتخاب دانش‌آموز',
                  defaultTitle: widget.students
                      .where((s) => s.id == _selectedStudentId)
                      .map(
                        (s) =>
                            '${s.displayName} (${s.currentClassroomName ?? ""})',
                      )
                      .firstOrNull,
                  dataList: widget.students
                      .map(
                        (s) => FilterModel(
                          name:
                              '${s.displayName} (${s.currentClassroomName ?? ""})',
                          code: s.id,
                        ),
                      )
                      .toList(),
                  onChanged: (item) =>
                      setState(() => _selectedStudentId = item?.code),
                ),
                SizedBox(height: 12.h),
              ],
              DropdownWidget(
                hintText: 'دسته‌بندی',
                enableSearch: false,
                defaultTitle:
                    DisciplineCategory.labelsFa[_selectedCategory],
                dataList: DisciplineCategory.labelsFa.entries
                    .toList()
                    .asMap()
                    .entries
                    .map(
                      (e) => FilterModel(
                        name: e.value.value,
                        code: e.key,
                        id: e.value.key,
                      ),
                    )
                    .toList(),
                onChanged: (item) {
                  if (item?.id != null) {
                    setState(() => _selectedCategory = item!.id!);
                  }
                },
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await _pickJalaliDate(context);
                        if (d != null) {
                          setState(() => _selectedDate = d);
                        }
                      },
                      icon: const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                      ),
                      label: Text('تاریخ: $_selectedDate'),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CoreTextField(
                      controller: _scoreCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                      ),
                      hint: 'تأثیر نمره (مثلاً -1 یا +2)',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _descCtrl,
                maxLines: 3,
                textFieldHeight: 96,
                hint: 'شرح دقیق مورد انضباطی یا تشویقی...',
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                loading: saving,
                text: widget.existing == null
                    ? 'ثبت در پرونده'
                    : 'ذخیره تغییرات',
                onTap: () {
                  if (_descCtrl.text.trim().isEmpty ||
                      _selectedStudentId == null) {
                    return;
                  }
                  final impact =
                      int.tryParse(_scoreCtrl.text.trim()) ?? 0;
                  bloc.add(
                    SaveDisciplinaryRecordEvent(
                      existingId: widget.existing?.id,
                      studentId: _selectedStudentId!,
                      date: _selectedDate,
                      category: _selectedCategory,
                      description: _descCtrl.text,
                      scoreImpact: impact,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
