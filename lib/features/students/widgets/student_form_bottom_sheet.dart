import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';
import 'package:toastification/toastification.dart';

import '../models/student_models.dart';

class StudentFormBottomSheet extends StatefulWidget {
  final StudentModel? existing;
  final List<ClassroomModel> classrooms;
  final VoidCallback onSuccess;

  const StudentFormBottomSheet({
    super.key,
    this.existing,
    required this.classrooms,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    StudentModel? existing,
    required List<ClassroomModel> classrooms,
    required VoidCallback onSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => StudentFormBottomSheet(
        existing: existing,
        classrooms: classrooms,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<StudentFormBottomSheet> createState() => _StudentFormBottomSheetState();
}

class _StudentFormBottomSheetState extends State<StudentFormBottomSheet> {
  late final TextEditingController _fNameCtrl;
  late final TextEditingController _lNameCtrl;
  late final TextEditingController _fatherCtrl;
  late final TextEditingController _ncCtrl;
  late final TextEditingController _codeCtrl;

  int? _selectedClassroomId;

  @override
  void initState() {
    super.initState();
    _fNameCtrl = TextEditingController(text: widget.existing?.firstName ?? '');
    _lNameCtrl = TextEditingController(text: widget.existing?.lastName ?? '');
    _fatherCtrl = TextEditingController(
      text: widget.existing?.fatherName ?? '',
    );
    _ncCtrl = TextEditingController(text: widget.existing?.nationalCode ?? '');
    _codeCtrl = TextEditingController(text: widget.existing?.studentCode ?? '');
    _selectedClassroomId =
        widget.existing?.currentClassroomId ??
        (widget.classrooms.isNotEmpty ? widget.classrooms.first.id : null);
  }

  @override
  void dispose() {
    _fNameCtrl.dispose();
    _lNameCtrl.dispose();
    _fatherCtrl.dispose();
    _ncCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_fNameCtrl.text.trim().isEmpty ||
        _lNameCtrl.text.trim().isEmpty ||
        _ncCtrl.text.trim().isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'اطلاعات ناقص',
        content: 'نام، نام خانوادگی و کد ملی الزامی هستند.',
        status: ToastificationType.warning,
      );
      return;
    }

    BlocProvider.of<StudentsBloc>(context).add(
      SaveStudentEvent(
        existingId: widget.existing?.id,
        firstName: _fNameCtrl.text,
        lastName: _lNameCtrl.text,
        fatherName: _fatherCtrl.text,
        nationalCode: _ncCtrl.text,
        studentCode: _codeCtrl.text,
        selectedClassroomId: _selectedClassroomId,
        previousClassroomId: widget.existing?.currentClassroomId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<StudentsBloc, StudentsState>(
      listenWhen: (previous, current) =>
          current is SaveStudentSuccessState ||
          current is SaveStudentFailedState,
      listener: (ctx, state) {
        if (state is SaveStudentSuccessState) {
          Navigator.pop(ctx);
          widget.onSuccess();
          showCustomSnackBar(
            context: context,
            title: 'موفق',
            content: state.isEdit
                ? 'مشخصات دانش‌آموز بروزرسانی شد.'
                : 'دانش‌آموز جدید با موفقیت ثبت شد.',
            status: ToastificationType.success,
          );
        } else if (state is SaveStudentFailedState) {
          showCustomSnackBar(
            context: ctx,
            title: 'خطا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is SaveStudentLoadingState ||
          current is SaveStudentSuccessState ||
          current is SaveStudentFailedState,
      builder: (ctx, state) {
        final saving = state is SaveStudentLoadingState;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? 'ثبت دانش‌آموز جدید'
                    : 'ویرایش مشخصات دانش‌آموز',
                style: theme.textTheme.headlineMedium,
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: CoreTextField(controller: _fNameCtrl, hint: 'نام'),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CoreTextField(
                      controller: _lNameCtrl,
                      hint: 'نام خانوادگی',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: CoreTextField(
                      controller: _fatherCtrl,
                      hint: 'نام پدر',
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CoreTextField(
                      controller: _ncCtrl,
                      keyboardType: TextInputType.number,
                      hint: 'کد ملی ۱۰ رقمی',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _codeCtrl,
                keyboardType: TextInputType.number,
                hint: 'کد دانش‌آموزی / سناد (اختیاری)',
              ),
              if (widget.classrooms.isNotEmpty) ...[
                SizedBox(height: 12.h),
                DropdownWidget(
                  hintText: 'کلاس دانش‌آموز',
                  defaultTitle: widget.classrooms
                      .where((c) => c.id == _selectedClassroomId)
                      .map((c) => c.name)
                      .firstOrNull,
                  dataList: widget.classrooms
                      .map((c) => FilterModel(name: c.name, code: c.id))
                      .toList(),
                  onChanged: (item) =>
                      setState(() => _selectedClassroomId = item?.code),
                ),
              ],
              SizedBox(height: 20.h),
              CustomElevatedButton(
                loading: saving,
                text: widget.existing == null
                    ? 'ثبت دانش‌آموز'
                    : 'ذخیره تغییرات',
                onTap: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
