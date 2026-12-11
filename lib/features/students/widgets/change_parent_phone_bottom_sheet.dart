import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';
import 'package:toastification/toastification.dart';

import '../models/student_models.dart';

class ChangeParentPhoneBottomSheet extends StatefulWidget {
  final ParentStudentLinkModel link;
  final VoidCallback onSuccess;

  const ChangeParentPhoneBottomSheet({
    super.key,
    required this.link,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required ParentStudentLinkModel link,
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
          ChangeParentPhoneBottomSheet(link: link, onSuccess: onSuccess),
    );
  }

  @override
  State<ChangeParentPhoneBottomSheet> createState() =>
      _ChangeParentPhoneBottomSheetState();
}

class _ChangeParentPhoneBottomSheetState
    extends State<ChangeParentPhoneBottomSheet> {
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController(text: widget.link.parentPhone);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_phoneCtrl.text.trim().isEmpty) return;

    BlocProvider.of<StudentsBloc>(context).add(
      ChangeParentPhoneEvent(
        linkId: widget.link.id,
        phoneNumber: _phoneCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<StudentsBloc, StudentsState>(
      listenWhen: (previous, current) =>
          current is ChangeParentPhoneSuccessState ||
          current is ChangeParentPhoneFailedState,
      listener: (ctx, state) {
        if (state is ChangeParentPhoneSuccessState) {
          Navigator.pop(ctx);
          widget.onSuccess();
          showCustomSnackBar(
            context: context,
            title: 'موفق',
            content: 'شماره موبایل ولی با موفقیت تغییر یافت.',
            status: ToastificationType.success,
          );
        } else if (state is ChangeParentPhoneFailedState) {
          showCustomSnackBar(
            context: ctx,
            title: 'خطا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is ChangeParentPhoneLoadingState ||
          current is ChangeParentPhoneSuccessState ||
          current is ChangeParentPhoneFailedState,
      builder: (ctx, state) {
        final saving = state is ChangeParentPhoneLoadingState;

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
                'تغییر شماره موبایل ولی (${widget.link.studentFullName})',
                style: theme.textTheme.headlineMedium,
              ),
              SizedBox(height: 14.h),
              CoreTextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                hint: 'شماره موبایل جدید (0912xxxxxxx)',
              ),
              SizedBox(height: 18.h),
              CustomElevatedButton(
                loading: saving,
                text: 'ذخیره شماره جدید',
                onTap: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
