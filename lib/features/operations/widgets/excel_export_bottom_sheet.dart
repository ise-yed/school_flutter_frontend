import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/features/operations/bloc/operations_bloc.dart';
import 'package:school_flutter_frontend/features/operations/models/operations_models.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';
import 'package:school_flutter_frontend/features/students/models/student_models.dart';
import 'package:toastification/toastification.dart';

enum ExcelExportMode { disciplineOnly, fullActivity }

class ExcelExportBottomSheet extends StatefulWidget {
  final List<ClassroomModel> classrooms;
  final ExcelExportMode initialMode;
  final int? initialClassroomId;
  final String? initialCategory;
  final StudentModel? fixedStudent;

  const ExcelExportBottomSheet({
    super.key,
    required this.classrooms,
    this.initialMode = ExcelExportMode.disciplineOnly,
    this.initialClassroomId,
    this.initialCategory,
    this.fixedStudent,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ClassroomModel> classrooms,
    ExcelExportMode initialMode = ExcelExportMode.disciplineOnly,
    int? initialClassroomId,
    String? initialCategory,
    StudentModel? fixedStudent,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => ExcelExportBottomSheet(
        classrooms: classrooms,
        initialMode: initialMode,
        initialClassroomId: initialClassroomId,
        initialCategory: initialCategory,
        fixedStudent: fixedStudent,
      ),
    );
  }

  @override
  State<ExcelExportBottomSheet> createState() => _ExcelExportBottomSheetState();
}

class _ExcelExportBottomSheetState extends State<ExcelExportBottomSheet> {
  late ExcelExportMode _mode;
  int? _selectedClassroomId;
  String? _selectedCategory;
  String? _dateFrom;
  String? _dateTo;
  bool _includePresent = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _selectedClassroomId = widget.initialClassroomId;
    _selectedCategory = widget.initialCategory;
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
    if (_mode == ExcelExportMode.disciplineOnly) {
      context.read<OperationsBloc>().add(
        ExportDisciplineExcelEvent(
          classroomId: widget.fixedStudent == null
              ? _selectedClassroomId
              : null,
          studentId: widget.fixedStudent?.id,
          category: _selectedCategory,
          dateFrom: _dateFrom,
          dateTo: _dateTo,
        ),
      );
    } else if (widget.fixedStudent != null) {
      context.read<StudentsBloc>().add(
        ExportStudentActivityExcelEvent(
          studentId: widget.fixedStudent!.id,
          nationalCode: widget.fixedStudent!.nationalCode,
          dateFrom: _dateFrom,
          dateTo: _dateTo,
        ),
      );
    } else {
      context.read<StudentsBloc>().add(
        ExportClassActivityExcelEvent(
          classroomId: _selectedClassroomId,
          dateFrom: _dateFrom,
          dateTo: _dateTo,
          includePresent: _includePresent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSingleStudent = widget.fixedStudent != null;

    final classroomItems = [
      FilterModel(name: 'همه کلاس‌های مجاز', code: -1),
      ...widget.classrooms.map((c) => FilterModel(name: c.name, code: c.id)),
    ];

    final categoryItems = [
      FilterModel(name: 'همه دسته‌ها', code: -1, id: ''),
      ...DisciplineCategory.labelsFa.entries.toList().asMap().entries.map(
        (e) => FilterModel(name: e.value.value, code: e.key, id: e.value.key),
      ),
    ];

    return MultiBlocListener(
      listeners: [
        BlocListener<OperationsBloc, OperationsState>(
          listenWhen: (prev, curr) =>
              curr is ExportDisciplineExcelSuccessState ||
              curr is ExportDisciplineExcelFailedState,
          listener: (ctx, state) {
            if (state is ExportDisciplineExcelSuccessState) {
              Navigator.pop(ctx);
              showCustomSnackBar(
                context: context,
                title: 'خروجی اکسل آماده شد',
                content: 'گزارش اکسل پرونده‌های انضباطی ذخیره و باز شد.',
                status: ToastificationType.success,
              );
            } else if (state is ExportDisciplineExcelFailedState) {
              showCustomSnackBar(
                context: ctx,
                title: 'خطا در خروجی اکسل',
                content: state.message,
                status: ToastificationType.error,
              );
            }
          },
        ),
        BlocListener<StudentsBloc, StudentsState>(
          listenWhen: (prev, curr) =>
              curr is ExportExcelReportSuccessState ||
              curr is ExportExcelReportFailedState,
          listener: (ctx, state) {
            if (state is ExportExcelReportSuccessState) {
              Navigator.pop(ctx);
              showCustomSnackBar(
                context: context,
                title: 'خروجی اکسل آماده شد',
                content: state.message,
                status: ToastificationType.success,
              );
            } else if (state is ExportExcelReportFailedState) {
              showCustomSnackBar(
                context: ctx,
                title: 'خطا در خروجی اکسل',
                content: state.message,
                status: ToastificationType.error,
              );
            }
          },
        ),
      ],
      child: BlocBuilder<OperationsBloc, OperationsState>(
        buildWhen: (prev, curr) =>
            curr is ExportDisciplineExcelLoadingState ||
            curr is ExportDisciplineExcelSuccessState ||
            curr is ExportDisciplineExcelFailedState,
        builder: (ctx, opState) {
          return BlocBuilder<StudentsBloc, StudentsState>(
            buildWhen: (prev, curr) =>
                curr is ExportExcelReportLoadingState ||
                curr is ExportExcelReportSuccessState ||
                curr is ExportExcelReportFailedState,
            builder: (ctx, stState) {
              final isExporting =
                  opState is ExportDisciplineExcelLoadingState ||
                  stState is ExportExcelReportLoadingState;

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isSingleStudent
                              ? 'خروجی اکسل «${widget.fixedStudent!.displayName}»'
                              : 'دریافت خروجی اکسل گزارش‌ها',
                          style: theme.textTheme.headlineMedium,
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: SvgPicture.asset(
                            "assets/icons/remove.svg",
                            width: 24.w,
                            height: 24.h,
                            colorFilter: ColorFilter.mode(
                              Theme.of(context).colorScheme.onSurface,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // انتخاب نوع گزارش
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        ChoiceChip(
                          backgroundColor: theme.colorScheme.outline,
                          label: const Text('فقط پرونده انضباطی'),
                          selected: _mode == ExcelExportMode.disciplineOnly,
                          selectedColor: AppColors.primary500,
                          labelStyle: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: _mode == ExcelExportMode.disciplineOnly
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurface,
                              ),

                          onSelected: (_) => setState(
                            () => _mode = ExcelExportMode.disciplineOnly,
                          ),
                        ),
                        ChoiceChip(
                          backgroundColor: theme.colorScheme.outline,
                          label: const Text('کارنامه جامع (حضور + انضباطی)'),
                          selected: _mode == ExcelExportMode.fullActivity,
                          selectedColor: AppColors.primary500,
                          labelStyle: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: _mode != ExcelExportMode.disciplineOnly
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                          onSelected: (_) => setState(
                            () => _mode = ExcelExportMode.fullActivity,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    if (!isSingleStudent && widget.classrooms.isNotEmpty) ...[
                      DropdownWidget(
                        hintText: 'محدوده کلاس',
                        defaultTitle: _selectedClassroomId == null
                            ? 'همه کلاس‌های مجاز'
                            : widget.classrooms
                                  .where((c) => c.id == _selectedClassroomId)
                                  .map((c) => c.name)
                                  .firstOrNull,
                        dataList: classroomItems,
                        onChanged: (item) {
                          setState(() {
                            _selectedClassroomId =
                                (item == null || item.code == -1)
                                ? null
                                : item.code;
                          });
                        },
                      ),
                      SizedBox(height: 12.h),
                    ],

                    if (_mode == ExcelExportMode.disciplineOnly) ...[
                      DropdownWidget(
                        hintText: 'دسته‌بندی انضباطی',

                        enableSearch: false,
                        defaultTitle: _selectedCategory == null
                            ? 'همه دسته‌ها'
                            : DisciplineCategory.labelsFa[_selectedCategory],
                        dataList: categoryItems,
                        onChanged: (item) {
                          setState(() {
                            _selectedCategory =
                                (item == null ||
                                    item.code == -1 ||
                                    (item.id?.isEmpty ?? true))
                                ? null
                                : item.id;
                          });
                        },
                      ),
                      SizedBox(height: 12.h),
                    ] else if (!isSingleStudent) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'نمایش رکوردهای «حاضر» در شیت ریز حضور و غیاب',
                        ),
                        subtitle: Text(
                          'در حالت عادی فقط غیبت‌ها و تأخیرها در شیت ۳ می‌آیند',
                          style: theme.textTheme.bodySmall,
                        ),
                        value: _includePresent,
                        activeThumbColor: AppColors.primary500,
                        onChanged: (v) => setState(() => _includePresent = v),
                      ),
                    ],

                    // بازه تاریخ شمسی اختیاری
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final d = await _pickJalaliDate(ctx);
                              if (d != null) setState(() => _dateFrom = d);
                            },
                            icon: const Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                            ),
                            label: Text(
                              _dateFrom ?? 'از تاریخ',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final d = await _pickJalaliDate(ctx);
                              if (d != null) setState(() => _dateTo = d);
                            },
                            icon: const Icon(Icons.event_rounded, size: 16),
                            label: Text(
                              _dateTo ?? 'تا تاریخ',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_dateFrom != null || _dateTo != null)
                      Align(
                        alignment: AlignmentDirectional.center,
                        child: TextButton(
                          onPressed: () => setState(() {
                            _dateFrom = null;
                            _dateTo = null;
                          }),
                          child: Text(
                            'پاک کردن بازه تاریخ',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                      ),

                    SizedBox(height: 18.h),
                    CustomElevatedButton(
                      loading: isExporting,
                      text: 'دریافت و باز کردن فایل اکسل',
                      onTap: _submit,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
