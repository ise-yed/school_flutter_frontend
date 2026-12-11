import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';

import '../bloc/schools_bloc.dart';

class CreateSchoolBottomSheet extends StatefulWidget {
  const CreateSchoolBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => const CreateSchoolBottomSheet(),
    );
  }

  @override
  State<CreateSchoolBottomSheet> createState() =>
      _CreateSchoolBottomSheetState();
}

class _CreateSchoolBottomSheetState extends State<CreateSchoolBottomSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _codeCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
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

        return Padding(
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
                  'تعریف مدرسه جدید',
                  style: Theme.of(ctx).textTheme.headlineMedium,
                ),
                SizedBox(height: 16.h),
                CoreTextField(
                  controller: _nameCtrl,
                  hint: 'نام مدرسه (مثال: دبیرستان البرز)',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'الزامی است' : null,
                ),
                SizedBox(height: 12.h),
                CoreTextField(
                  controller: _codeCtrl,
                  hint: 'کد یکتای انگلیسی (مثال: alborz)',
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'الزامی است' : null,
                ),
                SizedBox(height: 20.h),
                CustomElevatedButton(
                  loading: saving,
                  text: 'ثبت مدرسه',
                  onTap: () {
                    if (!_formKey.currentState!.validate()) return;
                    bloc.add(
                      CreateSchoolEvent(
                        name: _nameCtrl.text,
                        code: _codeCtrl.text,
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
