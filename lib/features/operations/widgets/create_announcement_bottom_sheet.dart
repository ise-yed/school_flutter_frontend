import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:toastification/toastification.dart';

import '../bloc/operations_bloc.dart';

class CreateAnnouncementBottomSheet extends StatefulWidget {
  final List<GradeModel> grades;
  final List<ClassroomModel> classrooms;
  final VoidCallback onSuccess;

  const CreateAnnouncementBottomSheet({
    super.key,
    required this.grades,
    required this.classrooms,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required List<GradeModel> grades,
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
      builder: (ctx) => CreateAnnouncementBottomSheet(
        grades: grades,
        classrooms: classrooms,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<CreateAnnouncementBottomSheet> createState() =>
      _CreateAnnouncementBottomSheetState();
}

class _CreateAnnouncementBottomSheetState
    extends State<CreateAnnouncementBottomSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  String _targetType = 'SCHOOL';
  int? _targetGradeId;
  int? _targetClassroomId;
  bool _chInApp = true;
  bool _chPush = true;
  bool _chSms = false;

  final List<FilterModel> _targetItems = [
    FilterModel(name: 'کل مدرسه', code: 1, id: 'SCHOOL'),
    FilterModel(name: 'یک پایه تحصیلی', code: 2, id: 'GRADE'),
    FilterModel(name: 'یک کلاس مشخص', code: 3, id: 'CLASSROOM'),
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _bodyCtrl = TextEditingController();
    _targetGradeId = widget.grades.isNotEmpty ? widget.grades.first.id : null;
    _targetClassroomId = widget.classrooms.isNotEmpty
        ? widget.classrooms.first.id
        : null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<OperationsBloc>(context);
    final currentTargetTitle = _targetItems
        .firstWhere(
          (t) => t.id == _targetType,
          orElse: () => _targetItems.first,
        )
        .name;

    return BlocConsumer<OperationsBloc, OperationsState>(
      listenWhen: (previous, current) =>
          current is CreateAnnouncementSuccessState ||
          current is CreateAnnouncementFailedState,
      listener: (context, state) {
        if (state is CreateAnnouncementSuccessState) {
          Navigator.pop(context);
          widget.onSuccess();
          showCustomSnackBar(
            context: context,
            title: 'ارسال شد',
            content: 'اعلان با موفقیت ثبت و در صف ارسال قرار گرفت.',
            status: ToastificationType.success,
          );
        } else if (state is CreateAnnouncementFailedState) {
          showCustomSnackBar(
            context: context,
            title: 'خطا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is CreateAnnouncementLoadingState ||
          current is CreateAnnouncementSuccessState ||
          current is CreateAnnouncementFailedState,
      builder: (context, state) {
        final saving = state is CreateAnnouncementLoadingState;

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
                'ارسال اعلان به اولیا',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 14.h),
              DropdownWidget(
                hintText: 'مخاطبان اعلان',
                enableSearch: false,
                defaultTitle: currentTargetTitle,
                dataList: _targetItems,
                onChanged: (item) {
                  if (item?.id != null) {
                    setState(() => _targetType = item!.id!);
                  }
                },
              ),
              if (_targetType == 'GRADE' && widget.grades.isNotEmpty) ...[
                SizedBox(height: 12.h),
                DropdownWidget(
                  hintText: 'انتخاب پایه هدف',
                  enableSearch: false,
                  defaultTitle: widget.grades
                      .where((g) => g.id == _targetGradeId)
                      .map((g) => g.title)
                      .firstOrNull,
                  dataList: widget.grades
                      .map((g) => FilterModel(name: g.title, code: g.id))
                      .toList(),
                  onChanged: (item) =>
                      setState(() => _targetGradeId = item?.code),
                ),
              ],
              if (_targetType == 'CLASSROOM' &&
                  widget.classrooms.isNotEmpty) ...[
                SizedBox(height: 12.h),
                DropdownWidget(
                  hintText: 'انتخاب کلاس هدف',
                  defaultTitle: widget.classrooms
                      .where((c) => c.id == _targetClassroomId)
                      .map((c) => c.name)
                      .firstOrNull,
                  dataList: widget.classrooms
                      .map((c) => FilterModel(name: c.name, code: c.id))
                      .toList(),
                  onChanged: (item) =>
                      setState(() => _targetClassroomId = item?.code),
                ),
              ],
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _titleCtrl,
                hint: 'عنوان اعلان (مثال: جلسه اولیا و مربیان)',
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _bodyCtrl,
                maxLines: 3,
                textFieldHeight: 96,
                hint: 'متن کامل اطلاعیه...',
              ),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                children: [
                  FilterChip(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .tertiaryFixedDim,
                    selectedColor: AppColors.primary500,
                    labelStyle: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(
                          color: _chInApp
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),

                    label: const Text('درون‌برنامه‌ای'),
                    selected: _chInApp,
                    onSelected: (v) => setState(() => _chInApp = v),
                  ),
                  FilterChip(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .tertiaryFixedDim,
                    selectedColor: AppColors.primary500,
                    labelStyle: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(
                          color: _chPush
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                    label: const Text('پوش‌نوتیفیکیشن (FCM)'),
                    selected: _chPush,
                    onSelected: (v) => setState(() => _chPush = v),
                  ),
                  FilterChip(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .tertiaryFixedDim,
                    selectedColor: AppColors.primary500,
                    labelStyle: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(
                          color: _chSms
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                    label: const Text('پیامک (SMS)'),
                    selected: _chSms,
                    onSelected: (v) => setState(() => _chSms = v),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              CustomElevatedButton(
                loading: saving,
                text: 'ارسال اعلان',
                onTap: () {
                  final channels = <String>[
                    if (_chInApp) 'in_app',
                    if (_chPush) 'push',
                    if (_chSms) 'sms',
                  ];
                  if (_titleCtrl.text.trim().isEmpty ||
                      _bodyCtrl.text.trim().isEmpty ||
                      channels.isEmpty) {
                    return;
                  }
                  bloc.add(
                    CreateAnnouncementEvent(
                      title: _titleCtrl.text,
                      body: _bodyCtrl.text,
                      targetType: _targetType,
                      targetGradeId: _targetGradeId,
                      targetClassroomId: _targetClassroomId,
                      channels: channels,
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
