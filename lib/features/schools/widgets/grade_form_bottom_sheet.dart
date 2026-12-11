import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';

import '../bloc/schools_bloc.dart';

class GradeFormBottomSheet extends StatefulWidget {
  final bool isAdmin;

  const GradeFormBottomSheet({
    super.key,
    required this.isAdmin,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isAdmin,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => GradeFormBottomSheet(isAdmin: isAdmin),
    );
  }

  @override
  State<GradeFormBottomSheet> createState() => _GradeFormBottomSheetState();
}

class _GradeFormBottomSheetState extends State<GradeFormBottomSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _orderCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _orderCtrl = TextEditingController(text: '7');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _orderCtrl.dispose();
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تعریف پایه تحصیلی',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              SizedBox(height: 14.h),
              CoreTextField(
                controller: _titleCtrl,
                hint: 'عنوان پایه (مثال: هفتم)',
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _orderCtrl,
                keyboardType: TextInputType.number,
                hint: 'ترتیب عددی پایه (مثال: 7)',
              ),
              SizedBox(height: 16.h),
              CustomElevatedButton(
                loading: saving,
                text: 'ثبت پایه',
                onTap: () {
                  if (_titleCtrl.text.trim().isEmpty) return;
                  bloc.add(
                    CreateGradeEvent(
                      title: _titleCtrl.text,
                      levelOrder: int.tryParse(_orderCtrl.text) ?? 1,
                      isAdmin: widget.isAdmin,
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
