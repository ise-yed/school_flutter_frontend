import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:toastification/toastification.dart';

import '../bloc/operations_bloc.dart';
import '../models/assessment_models.dart';

class AssessmentFormBottomSheet extends StatefulWidget {
  final AssessmentModel? existing;
  final List<ClassroomModel> classrooms;
  final String defaultDate;
  final ValueChanged<AssessmentModel> onSuccess;

  const AssessmentFormBottomSheet({
    super.key,
    this.existing,
    required this.classrooms,
    required this.defaultDate,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    AssessmentModel? existing,
    required List<ClassroomModel> classrooms,
    required String defaultDate,
    required ValueChanged<AssessmentModel> onSuccess,
  }) async {
    if (classrooms.isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'کلاسی یافت نشد',
        content: 'هیچ کلاس فعالی در محدوده دسترسی شما ثبت نشده است.',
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
      builder: (ctx) => AssessmentFormBottomSheet(
        existing: existing,
        classrooms: classrooms,
        defaultDate: defaultDate,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<AssessmentFormBottomSheet> createState() =>
      _AssessmentFormBottomSheetState();
}

class _AssessmentFormBottomSheetState extends State<AssessmentFormBottomSheet> {
  late int? _selectedClassroomId;
  late String _selectedType;
  late String _selectedGradingType;
  late String _selectedDate;
  late bool _isPublishedToParents;
  late final TextEditingController _subjectCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _maxScoreCtrl;
  late final TextEditingController _descCtrl;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _selectedClassroomId = ex?.classroom ?? widget.classrooms.first.id;
    _selectedType = ex?.assessmentType ?? AssessmentType.written;
    _selectedGradingType = ex?.gradingType ?? GradingType.numeric;
    _selectedDate = ex?.date ?? widget.defaultDate;
    _isPublishedToParents = ex?.isPublishedToParents ?? false;
    _subjectCtrl = TextEditingController(text: ex?.subjectName ?? '');
    _titleCtrl = TextEditingController(text: ex?.title ?? '');
    _maxScoreCtrl = TextEditingController(
      text: formatNumericScore(ex?.maxScore ?? 20.0),
    );
    _descCtrl = TextEditingController(text: ex?.description ?? '');
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _titleCtrl.dispose();
    _maxScoreCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _normalizeNumber(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    var out = input.trim();
    for (int i = 0; i < 10; i++) {
      out = out.replaceAll(persian[i], '$i').replaceAll(arabic[i], '$i');
    }
    return out.replaceAll('٫', '.').replaceAll('/', '.').replaceAll(',', '.');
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

  void _submit() {
    if (_selectedClassroomId == null ||
        _subjectCtrl.text.trim().isEmpty ||
        _titleCtrl.text.trim().isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'اطلاعات ناقص',
        content: 'انتخاب کلاس، نام درس و عنوان ارزشیابی الزامی است.',
        status: ToastificationType.warning,
      );
      return;
    }

    double maxScore = 20.0;
    if (_selectedGradingType == GradingType.numeric) {
      final parsed = double.tryParse(_normalizeNumber(_maxScoreCtrl.text));
      if (parsed == null || parsed <= 0) {
        showCustomSnackBar(
          context: context,
          title: 'سقف نمره نامعتبر',
          content: 'لطفاً یک عدد معتبر بزرگ‌تر از صفر برای سقف نمره وارد کنید.',
          status: ToastificationType.warning,
        );
        return;
      }
      maxScore = parsed;
    }

    context.read<OperationsBloc>().add(
      SaveAssessmentEvent(
        existingId: widget.existing?.id,
        classroomId: _selectedClassroomId!,
        subjectName: _subjectCtrl.text,
        title: _titleCtrl.text,
        assessmentType: _selectedType,
        date: _selectedDate,
        gradingType: _selectedGradingType,
        maxScore: maxScore,
        description: _descCtrl.text,
        isPublishedToParents: _isPublishedToParents,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.existing != null;
    final canChangeClassroom = !isEdit || (widget.existing!.gradedCount == 0);

    return BlocConsumer<OperationsBloc, OperationsState>(
      listenWhen: (previous, current) =>
          current is SaveAssessmentSuccessState ||
          current is SaveAssessmentFailedState,
      listener: (ctx, state) {
        if (state is SaveAssessmentSuccessState) {
          Navigator.pop(ctx);
          widget.onSuccess(state.assessment);
          showCustomSnackBar(
            context: context,
            title: 'موفق',
            content: state.isEdit ? 'مشخصات ارزشیابی بروزرسانی شد.' : 'ارزشیابی جدید ایجاد شد؛ اکنون می‌توانید نمرات دانش‌آموزان را وارد کنید.',
            status: ToastificationType.success,
          );
        } else if (state is SaveAssessmentFailedState) {
          showCustomSnackBar(
            context: ctx,
            title: 'خطا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is SaveAssessmentLoadingState ||
          current is SaveAssessmentSuccessState ||
          current is SaveAssessmentFailedState,
      builder: (ctx, state) {
        final saving = state is SaveAssessmentLoadingState;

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
                isEdit
                    ? 'ویرایش مشخصات ارزشیابی'
                    : 'ایجاد ارزشیابی / امتحان جدید',
                style: theme.textTheme.headlineMedium,
              ),
              SizedBox(height: 14.h),
              DropdownWidget(
                hintText: 'انتخاب کلاس',
                isEnabled: canChangeClassroom,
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
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: CoreTextField(
                      controller: _subjectCtrl,
                      hint: 'نام درس (مثال: ریاضی)',
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CoreTextField(
                      controller: _titleCtrl,
                      hint: 'عنوان (مثال: امتحان فصل ۲)',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: DropdownWidget(
                      hintText: 'نوع ارزشیابی',
                      enableSearch: false,
                      defaultTitle: AssessmentType.labelsFa[_selectedType],
                      dataList: AssessmentType.labelsFa.entries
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
                          setState(() => _selectedType = item!.id!);
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, 54.h),
                      ),
                      onPressed: () async {
                        final d = await _pickJalaliDate(ctx);
                        if (d != null) setState(() => _selectedDate = d);
                      },
                      icon: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: Text(_selectedDate),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: DropdownWidget(
                      hintText: 'نوع نمره‌دهی',
                      enableSearch: false,
                      defaultTitle: GradingType.labelsFa[_selectedGradingType],
                      dataList: [
                        FilterModel(
                          name: 'عددی (مثل ۲۰)',
                          code: 1,
                          id: GradingType.numeric,
                        ),
                        FilterModel(
                          name: 'توصیفی (خیلی خوب/...)',
                          code: 2,
                          id: GradingType.descriptive,
                        ),
                      ],
                      onChanged: (item) {
                        if (item?.id != null) {
                          setState(() => _selectedGradingType = item!.id!);
                        }
                      },
                    ),
                  ),
                  if (_selectedGradingType == GradingType.numeric) ...[
                    SizedBox(width: 10.w),
                    Expanded(
                      child: CoreTextField(
                        controller: _maxScoreCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        hint: 'سقف نمره (پیش‌فرض ۲۰)',
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _descCtrl,
                maxLines: 2,
                textFieldHeight: 78,
                hint: 'توضیحات اختیاری درباره امتحان یا بودجه‌بندی...',
              ),
              SizedBox(height: 6.h),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('نمایش نتیجه به اولیا'),
                subtitle: Text(
                  'در حالت خاموش، اولیا تا زمان انتشار شما نتیجه‌ای نمی‌بینند',
                  style: theme.textTheme.bodySmall,
                ),
                value: _isPublishedToParents,
                activeThumbColor: AppColors.primary500,
                onChanged: (v) => setState(() => _isPublishedToParents = v),
              ),
              SizedBox(height: 14.h),
              CustomElevatedButton(
                loading: saving,
                text: isEdit ? 'ذخیره تغییرات' : 'ایجاد ارزشیابی و ورود نمرات',
                onTap: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
