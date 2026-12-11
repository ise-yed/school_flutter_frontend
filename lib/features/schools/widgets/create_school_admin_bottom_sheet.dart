import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';

import '../bloc/schools_bloc.dart';
import '../models/school_models.dart';

class CreateSchoolAdminBottomSheet extends StatefulWidget {
  final SchoolModel school;

  const CreateSchoolAdminBottomSheet({
    super.key,
    required this.school,
  });

  static Future<void> show(
    BuildContext context, {
    required SchoolModel school,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => CreateSchoolAdminBottomSheet(school: school),
    );
  }

  @override
  State<CreateSchoolAdminBottomSheet> createState() =>
      _CreateSchoolAdminBottomSheetState();
}

class _CreateSchoolAdminBottomSheetState
    extends State<CreateSchoolAdminBottomSheet> {
  late final TextEditingController _userCtrl;
  late final TextEditingController _passCtrl;
  late final TextEditingController _fNameCtrl;
  late final TextEditingController _lNameCtrl;
  late final TextEditingController _phoneCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _userCtrl = TextEditingController();
    _passCtrl = TextEditingController();
    _fNameCtrl = TextEditingController();
    _lNameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _fNameCtrl.dispose();
    _lNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<SchoolsBloc>(context);

    return BlocConsumer<SchoolsBloc, SchoolsState>(
      listener: (ctx, state) {
        if (state is SchoolsActionSuccessState) {
          Navigator.pop(ctx);
        }
      },
      builder: (ctx, state) {
        final saving = state is SchoolsActionLoadingState;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.h,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تعریف ادمین برای «${widget.school.name}»',
                  style: Theme.of(ctx).textTheme.headlineMedium,
                ),
                SizedBox(height: 16.h),
                CoreTextField(
                  controller: _userCtrl,
                  hint: 'نام کاربری ادمین (مثال: ${widget.school.code}_admin)',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'الزامی است' : null,
                ),
                SizedBox(height: 12.h),
                CoreTextField(
                  controller: _passCtrl,
                  obscure: true,
                  hint: 'رمز عبور (حداقل ۶ کاراکتر)',
                  validator: (v) => (v == null || v.length < 6)
                      ? 'رمز عبور باید حداقل ۶ کاراکتر باشد'
                      : null,
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: CoreTextField(
                        controller: _fNameCtrl,
                        hint: 'نام (اختیاری)',
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: CoreTextField(
                        controller: _lNameCtrl,
                        hint: 'نام خانوادگی (اختیاری)',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                CoreTextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  hint: 'شماره موبایل (اختیاری - 0912xxxxxxx)',
                ),
                SizedBox(height: 20.h),
                CustomElevatedButton(
                  loading: saving,
                  text: 'ایجاد ادمین مدرسه',
                  onTap: () {
                    if (!_formKey.currentState!.validate()) return;
                    bloc.add(
                      CreateSchoolAdminEvent(
                        schoolId: widget.school.id,
                        username: _userCtrl.text,
                        password: _passCtrl.text,
                        firstName: _fNameCtrl.text,
                        lastName: _lNameCtrl.text,
                        phoneNumber: _phoneCtrl.text,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
