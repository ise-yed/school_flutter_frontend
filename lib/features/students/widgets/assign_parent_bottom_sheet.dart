import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';
import 'package:toastification/toastification.dart';

import '../models/student_models.dart';

class AssignParentBottomSheet extends StatefulWidget {
  final StudentModel? student;
  final VoidCallback onSuccess;

  const AssignParentBottomSheet({
    super.key,
    this.student,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    StudentModel? student,
    required VoidCallback onSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) =>
          AssignParentBottomSheet(student: student, onSuccess: onSuccess),
    );
  }

  @override
  State<AssignParentBottomSheet> createState() =>
      _AssignParentBottomSheetState();
}

class _AssignParentBottomSheetState extends State<AssignParentBottomSheet> {
  late final TextEditingController _ncCtrl;
  late final TextEditingController _phoneCtrl;
  String _selectedRelation = 'FATHER';

  final List<FilterModel> _relationItems = [
    FilterModel(name: 'پدر', code: 1, id: 'FATHER'),
    FilterModel(name: 'مادر', code: 2, id: 'MOTHER'),
    FilterModel(name: 'سرپرست', code: 3, id: 'GUARDIAN'),
  ];

  @override
  void initState() {
    super.initState();
    _ncCtrl = TextEditingController(text: widget.student?.nationalCode ?? '');
    _phoneCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _ncCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_phoneCtrl.text.trim().isEmpty ||
        (widget.student == null && _ncCtrl.text.trim().isEmpty)) {
      showCustomSnackBar(
        context: context,
        title: 'اطلاعات ناقص',
        content: 'شماره موبایل ولی و کد ملی دانش‌آموز را وارد کنید.',
        status: ToastificationType.warning,
      );
      return;
    }

    BlocProvider.of<StudentsBloc>(context).add(
      AssignParentEvent(
        studentId: widget.student?.id,
        studentNationalCode: widget.student == null ? _ncCtrl.text : null,
        phoneNumber: _phoneCtrl.text,
        relation: _selectedRelation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentRelationTitle = _relationItems
        .firstWhere(
          (r) => r.id == _selectedRelation,
          orElse: () => _relationItems.first,
        )
        .name;

    return BlocConsumer<StudentsBloc, StudentsState>(
      listenWhen: (previous, current) =>
          current is AssignParentSuccessState ||
          current is AssignParentFailedState,
      listener: (ctx, state) {
        if (state is AssignParentSuccessState) {
          Navigator.pop(ctx);
          widget.onSuccess();
          showCustomSnackBar(
            context: context,
            title: 'موفق',
            content: 'شماره ولی با موفقیت متصل و تأیید شد.',
            status: ToastificationType.success,
          );
        } else if (state is AssignParentFailedState) {
          showCustomSnackBar(
            context: ctx,
            title: 'خطا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is AssignParentLoadingState ||
          current is AssignParentSuccessState ||
          current is AssignParentFailedState,
      builder: (ctx, state) {
        final saving = state is AssignParentLoadingState;

        return Padding(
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
                widget.student != null
                    ? 'ثبت ولی برای «${widget.student!.displayName}»'
                    : 'ثبت و اتصال ولی به دانش‌آموز',
                style: theme.textTheme.headlineMedium,
              ),
              SizedBox(height: 16.h),
              if (widget.student == null) ...[
                CoreTextField(
                  controller: _ncCtrl,
                  keyboardType: TextInputType.number,
                  hint: 'کد ملی دانش‌آموز',
                ),
                SizedBox(height: 12.h),
              ],
              CoreTextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                hint: 'شماره موبایل ولی (0912xxxxxxx)',
              ),
              SizedBox(height: 12.h),
              DropdownWidget(
                hintText: 'نسبت با دانش‌آموز',
                enableSearch: false,
                defaultTitle: currentRelationTitle,
                dataList: _relationItems,
                onChanged: (item) {
                  if (item?.id != null) {
                    setState(() => _selectedRelation = item!.id!);
                  }
                },
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                loading: saving,
                text: 'ثبت و تأیید اتصال ولی',
                onTap: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
