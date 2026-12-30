import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';
import 'package:toastification/toastification.dart';

import '../models/student_models.dart';

class ExcelImportTab extends StatefulWidget {
  final List<ClassroomModel> classrooms;
  final List<ImportLogModel> importLogs;
  final VoidCallback onStudentImportCompleted;
  final VoidCallback onParentImportCompleted;

  const ExcelImportTab({
    super.key,
    required this.classrooms,
    required this.importLogs,
    required this.onStudentImportCompleted,
    required this.onParentImportCompleted,
  });

  @override
  State<ExcelImportTab> createState() => _ExcelImportTabState();
}

class _ExcelImportTabState extends State<ExcelImportTab>
    with AutomaticKeepAliveClientMixin {
  ImportAnalyzeResult? _analyzeResult;
  ImportPreviewResult? _previewResult;
  int? _targetClassroomId;
  int _headerRow = 1;
  Map<String, dynamic> _mapping = {};
  final Map<String, Map<String, String>> _rowOverrides = {};
  final Map<String, TextEditingController> _firstNameControllers = {};
  final Map<String, TextEditingController> _lastNameControllers = {};
  bool _allowClassroomTransfer = false;
  bool _saveMapping = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _disposeWarningControllers();
    super.dispose();
  }

  void _disposeWarningControllers() {
    for (final c in _firstNameControllers.values) {
      c.dispose();
    }
    for (final c in _lastNameControllers.values) {
      c.dispose();
    }
    _firstNameControllers.clear();
    _lastNameControllers.clear();
  }

  void _syncWarningControllers(List warnings) {
    _disposeWarningControllers();
    for (final w in warnings) {
      final rowNum = w['row_number'].toString();
      _firstNameControllers[rowNum] = TextEditingController(
        text:
            _rowOverrides[rowNum]?['first_name'] ??
            w['first_name']?.toString() ??
            '',
      );
      _lastNameControllers[rowNum] = TextEditingController(
        text:
            _rowOverrides[rowNum]?['last_name'] ??
            w['last_name']?.toString() ??
            '',
      );
    }
  }

  Future<({Uint8List bytes, String name})?> _pickExcelFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xlsm'],
    );
    if (result.isEmpty) return null;
    final picked = result.first;
    final bytes = await picked.readAsBytes();

    return (bytes: bytes, name: picked.name);
  }

  Future<void> _handleStep1AnalyzeExcel() async {
    final file = await _pickExcelFile();
    if (file == null || !mounted) return;

    setState(() {
      _previewResult = null;
      _rowOverrides.clear();
      _disposeWarningControllers();
    });

    BlocProvider.of<StudentsBloc>(context)
        .add(AnalyzeExcelEvent(fileBytes: file.bytes, fileName: file.name));
  }

  void _handleStep2PreviewExcel() {
    if (_analyzeResult == null || _targetClassroomId == null) {
      showCustomSnackBar(
        context: context,
        title: 'انتخاب کلاس',
        content: 'لطفاً کلاس مقصد را مشخص کنید.',
        status: ToastificationType.warning,
      );
      return;
    }

    BlocProvider.of<StudentsBloc>(context).add(
      PreviewExcelEvent(
        importLogId: _analyzeResult!.importLogId,
        classroomId: _targetClassroomId!,
        mapping: _mapping,
        sheetName: _analyzeResult!.selectedSheet,
        headerRow: _headerRow,
        rowOverrides: _rowOverrides,
      ),
    );
  }

  void _handleStep3CommitExcel() {
    if (_analyzeResult == null || _targetClassroomId == null) return;

    BlocProvider.of<StudentsBloc>(context).add(
      CommitExcelEvent(
        importLogId: _analyzeResult!.importLogId,
        classroomId: _targetClassroomId!,
        mapping: _mapping,
        allowClassroomTransfer: _allowClassroomTransfer,
        saveMapping: _saveMapping,
        sheetName: _analyzeResult!.selectedSheet,
        headerRow: _headerRow,
        rowOverrides: _rowOverrides,
      ),
    );
  }

  Future<void> _handleParentExcelImport() async {
    final file = await _pickExcelFile();
    if (file == null || !mounted) return;

    BlocProvider.of<StudentsBloc>(
      context,
    ).add(ImportParentsExcelEvent(fileBytes: file.bytes, fileName: file.name));
  }

  Widget _buildColumnMappingDropdown({
    required String label,
    required String fieldKey,
  }) {
    final columns = _analyzeResult?.columns ?? [];
    final currentCol = _mapping[fieldKey]?.toString();

    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          SizedBox(height: 4.h),
          DropdownWidget(
            height: 48,
            enableSearch: false,
            hintText: 'انتخاب ستون',
            defaultTitle: (currentCol != null && columns.contains(currentCol))
                ? currentCol
                : '— انتخاب نشده —',
            dataList: [
              FilterModel(name: '— انتخاب نشده —', code: -1),
              ...List.generate(
                columns.length,
                (i) => FilterModel(name: columns[i], code: i),
              ),
            ],
            onChanged: (item) {
              setState(() {
                if (item == null || item.code == -1) {
                  _mapping[fieldKey] = null;
                } else {
                  _mapping[fieldKey] = columns[item.code];
                }
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return BlocConsumer<StudentsBloc, StudentsState>(
      listenWhen: (previous, current) =>
          current is ExcelAnalyzeSuccessState ||
          current is ExcelAnalyzeFailedState ||
          current is ExcelPreviewSuccessState ||
          current is ExcelPreviewFailedState ||
          current is ExcelCommitSuccessState ||
          current is ExcelCommitFailedState ||
          current is ImportParentsExcelSuccessState ||
          current is ImportParentsExcelFailedState,
      listener: (context, state) {
        if (state is ExcelAnalyzeSuccessState) {
          final analyzed = state.result;
          setState(() {
            _analyzeResult = analyzed;
            _headerRow = analyzed.guessedHeaderRow;
            _mapping = Map<String, dynamic>.from(analyzed.suggestedMapping);
            _targetClassroomId =
                analyzed.suggestedClassroomId ??
                (widget.classrooms.isNotEmpty
                    ? widget.classrooms.first.id
                    : null);
          });
        } else if (state is ExcelAnalyzeFailedState) {
          showCustomSnackBar(
            context: context,
            title: 'خطا در تحلیل اکسل',
            content: state.message,
            status: ToastificationType.error,
          );
        } else if (state is ExcelPreviewSuccessState) {
          _syncWarningControllers(state.result.warnings);
          setState(() {
            _previewResult = state.result;
          });
        } else if (state is ExcelPreviewFailedState) {
          showCustomSnackBar(
            context: context,
            title: 'خطا در پیش‌نمایش',
            content: state.message,
            status: ToastificationType.error,
          );
        } else if (state is ExcelCommitSuccessState) {
          _disposeWarningControllers();
          setState(() {
            _analyzeResult = null;
            _previewResult = null;
            _rowOverrides.clear();
          });
          widget.onStudentImportCompleted();
          showCustomSnackBar(
            context: context,
            title: 'ثبت نهایی انجام شد',
            content:
                '${state.result.createdCount} دانش‌آموز جدید و ${state.result.updatedCount} بروزرسانی ثبت شد.',
            status: ToastificationType.success,
          );
        } else if (state is ExcelCommitFailedState) {
          showCustomSnackBar(
            context: context,
            title: 'خطا در ثبت نهایی',
            content: state.message,
            status: ToastificationType.error,
          );
        } else if (state is ImportParentsExcelSuccessState) {
          widget.onParentImportCompleted();
          showCustomSnackBar(
            context: context,
            title: 'ایمپورت اولیا انجام شد',
            content:
                'تعداد اتصال موفق: ${state.linkedCount} | خطا: ${state.errorCount}',
            status: ToastificationType.success,
          );
        } else if (state is ImportParentsExcelFailedState) {
          showCustomSnackBar(
            context: context,
            title: 'خطا در ایمپورت اولیا',
            content: state.message,
            status: ToastificationType.error,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is ExcelAnalyzeLoadingState ||
          current is ExcelAnalyzeSuccessState ||
          current is ExcelAnalyzeFailedState ||
          current is ExcelPreviewLoadingState ||
          current is ExcelPreviewSuccessState ||
          current is ExcelPreviewFailedState ||
          current is ExcelCommitLoadingState ||
          current is ExcelCommitSuccessState ||
          current is ExcelCommitFailedState ||
          current is ImportParentsExcelLoadingState ||
          current is ImportParentsExcelSuccessState ||
          current is ImportParentsExcelFailedState,
      builder: (context, state) {
        final importBusy =
            state is ExcelAnalyzeLoadingState ||
            state is ExcelPreviewLoadingState ||
            state is ExcelCommitLoadingState ||
            state is ImportParentsExcelLoadingState;

        return ListView(
          padding: EdgeInsets.all(20.r),
          children: [
            // کارت آپلود فایل اکسل دانش‌آموزان (مرحله ۱)
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceBright,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: theme.colorScheme.surfaceDim),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ایمپورت ۳ مرحله‌ای اکسل دانش‌آموزان کلاس',
                    style: theme.textTheme.headlineMedium,
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'فایل اکسل (.xlsx) کلاس را انتخاب کنید؛ سیستم سرستون‌ها و نام‌های ترکیبی را هوشمند تشخیص می‌دهد.',
                    style: theme.textTheme.bodySmall,
                  ),
                  SizedBox(height: 14.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomElevatedButton(
                          loading: importBusy,
                          text: '۱. انتخاب و تحلیل اکسل کلاس',
                          onTap: _handleStep1AnalyzeExcel,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    height: 48.h,
                    child: OutlinedButton.icon(
                      onPressed: importBusy ? null : _handleParentExcelImport,
                      icon: const Icon(Icons.contact_phone_outlined),
                      label: Text(
                        'ایمپورت اکسل دوم (کد ملی دانش‌آموز + موبایل ولی)',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // نمایش مرحله ۲: تنظیم کلاس مقصد و نگاشت ستون‌ها پس از Analyze
            if (_analyzeResult != null) ...[
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceBright,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.primary500),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '۲. تنظیم کلاس مقصد و نگاشت ستون‌ها',
                      style: theme.textTheme.headlineMedium,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'شیت: ${_analyzeResult!.selectedSheet} • ردیف سرستون تشخیص‌داده‌شده: $_headerRow',
                      style: theme.textTheme.bodySmall,
                    ),
                    SizedBox(height: 12.h),
                    DropdownWidget(
                      hintText: 'انتخاب کلاس مقصد',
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
                    SizedBox(height: 12.h),
                    _buildColumnMappingDropdown(
                      label: 'ستون کد ملی (الزامی)',
                      fieldKey: 'national_code',
                    ),
                    _buildColumnMappingDropdown(
                      label: 'ستون ترکیبی اسم و فامیل',
                      fieldKey: 'full_name',
                    ),
                    _buildColumnMappingDropdown(
                      label: 'ستون نام (در صورت جدا بودن)',
                      fieldKey: 'first_name',
                    ),
                    _buildColumnMappingDropdown(
                      label: 'ستون نام خانوادگی (در صورت جدا بودن)',
                      fieldKey: 'last_name',
                    ),
                    _buildColumnMappingDropdown(
                      label: 'ستون نام پدر',
                      fieldKey: 'father_name',
                    ),
                    _buildColumnMappingDropdown(
                      label: 'ستون موبایل ولی (اختیاری)',
                      fieldKey: 'parent_phone',
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'تفکیک خودکار ستون اسم به نام و نام خانوادگی',
                      ),
                      value: _mapping['split_full_name'] == true,
                      activeThumbColor: AppColors.primary500,
                      onChanged: (v) =>
                          setState(() => _mapping['split_full_name'] = v),
                    ),
                    SizedBox(height: 10.h),
                    CustomElevatedButton(
                      loading: importBusy,
                      text: '۲. مشاهده پیش‌نمایش و بررسی خطاها',
                      onTap: _handleStep2PreviewExcel,
                    ),
                  ],
                ),
              ),
            ],

            // نمایش مرحله ۳: نتیجه پیش‌نمایش، اصلاح نام‌های چندکلمه‌ای و دکمه ثبت نهایی (Commit)
            if (_previewResult != null) ...[
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceBright,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.green, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '۳. پیش‌نمایش پیش از ثبت در کلاس «${_previewResult!.classroomName}»',
                      style: theme.textTheme.headlineMedium,
                    ),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        Chip(
                          label: Text(
                            'کل ردیف‌ها: ${_previewResult!.totalRows}',
                          ),
                        ),
                        Chip(
                          label: Text('سالم: ${_previewResult!.validCount}'),
                          backgroundColor: AppColors.statusConfirmedBg,
                        ),
                        Chip(
                          label: Text(
                            'جدید: ${_previewResult!.newStudents.length}',
                          ),
                        ),
                        Chip(
                          label: Text(
                            'موجود: ${_previewResult!.existingStudents.length}',
                          ),
                        ),
                        if (_previewResult!.errorCount > 0)
                          Chip(
                            label: Text('خطا: ${_previewResult!.errorCount}'),
                            backgroundColor: AppColors.statusCancelledBg,
                          ),
                      ],
                    ),

                    // هشدارهای نام‌های بیش از دو کلمه با کنترلرهای مدیریت‌شده در State
                    if (_previewResult!.warnings.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Text(
                        'هشدار نام‌های چندکلمه‌ای (در صورت نیاز اصلاح کنید):',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.yellow,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      ..._previewResult!.warnings.map((w) {
                        final rowNum = w['row_number'].toString();
                        final fCtrl = _firstNameControllers[rowNum];
                        final lCtrl = _lastNameControllers[rowNum];
                        return Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          padding: EdgeInsets.all(10.r),
                          decoration: BoxDecoration(
                            color: AppColors.statusPendingPaymentBg,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ردیف $rowNum: ${w['student_name']}',
                                style: theme.textTheme.bodySmall,
                              ),
                              SizedBox(height: 6.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: fCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'نام',
                                        isDense: true,
                                      ),
                                      onChanged: (v) {
                                        _rowOverrides.putIfAbsent(
                                          rowNum,
                                          () => {},
                                        );
                                        _rowOverrides[rowNum]!['first_name'] =
                                            v;
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: TextField(
                                      controller: lCtrl,
                                      decoration: const InputDecoration(
                                        labelText: 'نام خانوادگی',
                                        isDense: true,
                                      ),
                                      onChanged: (v) {
                                        _rowOverrides.putIfAbsent(
                                          rowNum,
                                          () => {},
                                        );
                                        _rowOverrides[rowNum]!['last_name'] = v;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],

                    // نمایش خطاهای داخل فایل
                    if (_previewResult!.errors.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Text(
                        'ردیف‌های دارای خطا (ثبت نخواهند شد):',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      ..._previewResult!.errors.map(
                        (err) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.h),
                          child: Text(
                            '• ردیف ${err['row_number']}: ${err['error_reason']}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    ],

                    if (_previewResult!.hasTransferCandidates)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'تأیید جابه‌جایی دانش‌آموزانی که قبلاً در کلاس دیگری بوده‌اند',
                        ),
                        value: _allowClassroomTransfer,
                        activeThumbColor: AppColors.primary500,
                        onChanged: (v) =>
                            setState(() => _allowClassroomTransfer = v),
                      ),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'ذخیره الگوی نگاشت ستون‌ها برای دفعات بعد',
                      ),
                      value: _saveMapping,
                      activeThumbColor: AppColors.primary500,
                      onChanged: (v) => setState(() => _saveMapping = v),
                    ),

                    SizedBox(height: 12.h),
                    CustomElevatedButton(
                      loading: importBusy,
                      text: '۳. تأیید و ثبت نهایی در دیتابیس',
                      onTap: _handleStep3CommitExcel,
                    ),
                  ],
                ),
              ),
            ],

            // تاریخچه لاگ‌های ایمپورت قبلی
            SizedBox(height: 24.h),
            Text(
              'تاریخچه ایمپورت‌های اکسل',
              style: theme.textTheme.headlineMedium,
            ),
            SizedBox(height: 8.h),
            if (widget.importLogs.isEmpty)
              Text(
                'هنوز فایلی ایمپورت نشده است.',
                style: theme.textTheme.bodySmall,
              )
            else
              ...widget.importLogs.map(
                (log) => Container(
                  margin: EdgeInsets.only(bottom: 10.h),
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceBright,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: theme.colorScheme.surfaceDim),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${log.originalFilename} (${log.classroomName ?? "—"})',
                              style: theme.textTheme.titleMedium,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'کل: ${log.totalRows} | ایجاد: ${log.createdCount} | بروزرسانی: ${log.updatedCount} | خطا: ${log.errorCount}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary50,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          log.status,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
