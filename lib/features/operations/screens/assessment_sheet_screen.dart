import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:toastification/toastification.dart';

import '../bloc/operations_bloc.dart';
import '../models/assessment_models.dart';
import '../widgets/audit_history_bottom_sheet.dart';

class AssessmentSheetScreen extends StatefulWidget {
  final int assessmentId;
  final AssessmentModel? initialAssessment;

  const AssessmentSheetScreen({
    super.key,
    required this.assessmentId,
    this.initialAssessment,
  });

  @override
  State<AssessmentSheetScreen> createState() => _AssessmentSheetScreenState();
}

class _AssessmentSheetScreenState extends State<AssessmentSheetScreen> {
  AssessmentModel? _assessment;
  List<AssessmentSheetStudentItem> _students = [];

  final Map<int, TextEditingController> _scoreControllers = {};
  final Map<int, TextEditingController> _noteControllers = {};

  bool get _canModify {
    final a = _assessment;
    if (a == null) return false;
    return currentUserModel.isSchoolAdmin ||
        (a.createdBy != null && a.createdBy.toString() == currentUserModel.id);
  }

  @override
  void initState() {
    super.initState();
    _assessment = widget.initialAssessment;
    _loadSheet();
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    for (final c in _scoreControllers.values) {
      c.dispose();
    }
    for (final c in _noteControllers.values) {
      c.dispose();
    }
    _scoreControllers.clear();
    _noteControllers.clear();
  }

  void _syncControllers(List<AssessmentSheetStudentItem> students) {
    _disposeControllers();
    for (final st in students) {
      _scoreControllers[st.studentId] = TextEditingController(
        text: st.score != null ? formatNumericScore(st.score!) : '',
      );
      _noteControllers[st.studentId] = TextEditingController(text: st.note);
    }
  }

  void _loadSheet() {
    context.read<OperationsBloc>().add(
      GetAssessmentSheetEvent(assessmentId: widget.assessmentId),
    );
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

  void _submitScores() {
    final assessment = _assessment;
    if (assessment == null || !_canModify) return;

    final List<Map<String, dynamic>> payload = [];

    for (final st in _students) {
      final noteText = _noteControllers[st.studentId]?.text.trim() ?? '';

      if (st.isAbsent) {
        payload.add({
          'student_id': st.studentId,
          'is_absent': true,
          'note': noteText,
        });
        continue;
      }

      if (assessment.isNumeric) {
        final rawText = _scoreControllers[st.studentId]?.text.trim() ?? '';
        if (rawText.isEmpty) {
          if (st.scoreId != null) {
            payload.add({'student_id': st.studentId, 'clear': true});
          }
          continue;
        }
        final parsed = double.tryParse(_normalizeNumber(rawText));
        if (parsed == null || parsed < 0 || parsed > assessment.maxScore) {
          showCustomSnackBar(
            context: context,
            title: 'نمره نامعتبر',
            content:
                'نمره «${st.displayName}» باید عددی بین ۰ تا ${formatNumericScore(assessment.maxScore)} باشد.',
            status: ToastificationType.warning,
          );
          return;
        }
        payload.add({
          'student_id': st.studentId,
          'score': parsed,
          'is_absent': false,
          'note': noteText,
        });
      } else {
        if (st.descriptiveGrade.isEmpty) {
          if (st.scoreId != null) {
            payload.add({'student_id': st.studentId, 'clear': true});
          }
          continue;
        }
        payload.add({
          'student_id': st.studentId,
          'descriptive_grade': st.descriptiveGrade,
          'is_absent': false,
          'note': noteText,
        });
      }
    }

    if (payload.isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'نمره‌ای وارد نشده است',
        content: 'لطفاً حداقل برای یک دانش‌آموز نمره یا وضعیت غیبت ثبت کنید.',
        status: ToastificationType.warning,
      );
      return;
    }

    context.read<OperationsBloc>().add(
      BulkSubmitAssessmentScoresEvent(
        assessmentId: assessment.id,
        scores: payload,
      ),
    );
  }

  Future<void> _showPublishDialog() async {
    final assessment = _assessment;
    if (assessment == null || !_canModify) return;

    final targetPublish = !assessment.isPublishedToParents;
    bool notifyParents = targetPublish;
    bool chInApp = true;
    bool chPush = true;
    bool chSms = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dlgCtx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(
            targetPublish
                ? 'انتشار نتایج برای اولیا'
                : 'مخفی‌کردن نتایج از اولیا',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                targetPublish
                    ? 'پس از انتشار، اولیای دانش‌آموزان این کلاس می‌توانند نمره فرزند خود را مشاهده کنند.'
                    : 'نتیجه این ارزشیابی از پنل اولیا مخفی خواهد شد.',
              ),
              if (targetPublish) ...[
                SizedBox(height: 12.h),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('ارسال اعلان به اولیا (اختیاری)'),
                  value: notifyParents,
                  activeColor: AppColors.primary500,
                  onChanged: (v) =>
                      setDlgState(() => notifyParents = v ?? false),
                ),
                if (notifyParents)
                  Wrap(
                    spacing: 6.w,
                    children: [
                      FilterChip(
                        label: const Text('درون‌برنامه‌ای'),
                        selected: chInApp,
                        onSelected: (v) => setDlgState(() => chInApp = v),
                      ),
                      FilterChip(
                        label: const Text('پوش (FCM)'),
                        selected: chPush,
                        onSelected: (v) => setDlgState(() => chPush = v),
                      ),
                      FilterChip(
                        label: const Text('پیامک'),
                        selected: chSms,
                        onSelected: (v) => setDlgState(() => chSms = v),
                      ),
                    ],
                  ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dlgCtx, false),
              child: const Text('انصراف'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: targetPublish
                    ? AppColors.primary500
                    : AppColors.error,
                fixedSize: const Size(110, 40),
              ),
              onPressed: () => Navigator.pop(dlgCtx, true),
              child: Text(targetPublish ? 'انتشار' : 'مخفی کن'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    final channels = <String>[
      if (chInApp) 'in_app',
      if (chPush) 'push',
      if (chSms) 'sms',
    ];

    context.read<OperationsBloc>().add(
      PublishAssessmentEvent(
        assessmentId: assessment.id,
        isPublishedToParents: targetPublish,
        notifyParents: targetPublish && notifyParents && channels.isNotEmpty,
        channels: channels,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(_assessment?.title ?? 'برگه نمرات ارزشیابی'),
        actions: [
          IconButton(
            tooltip: 'خروجی اکسل ریزنمرات',
            onPressed: () => context.read<OperationsBloc>().add(
              ExportAssessmentExcelEvent(assessmentId: widget.assessmentId),
            ),
            icon: const Icon(
              Icons.file_download_outlined,
              color: AppColors.primary500,
            ),
          ),
          IconButton(
            tooltip: 'تاریخچه تغییرات',
            onPressed: () => AuditHistoryBottomSheet.show(
              context,
              title: 'تاریخچه تغییرات ارزشیابی',
              recordId: widget.assessmentId,
              isAttendance: false,
              isAssessment: true,
            ),
            icon: const Icon(
              Icons.history_rounded,
              color: AppColors.primary500,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<OperationsBloc, OperationsState>(
          listenWhen: (prev, curr) =>
              curr is AssessmentSheetSuccessState ||
              curr is BulkSubmitAssessmentScoresSuccessState ||
              curr is BulkSubmitAssessmentScoresFailedState ||
              curr is PublishAssessmentSuccessState ||
              curr is PublishAssessmentFailedState,
          listener: (context, state) {
            if (state is AssessmentSheetSuccessState) {
              _syncControllers(state.sheet.students);
              setState(() {
                _assessment = state.sheet.assessment;
                _students = state.sheet.students;
              });
            } else if (state is BulkSubmitAssessmentScoresSuccessState) {
              showCustomSnackBar(
                context: context,
                title: 'نمرات ذخیره شد',
                content:
                    'ثبت جدید: ${state.createdCount} | ویرایش: ${state.updatedCount}${state.deletedCount > 0 ? " | پاک‌شده: ${state.deletedCount}" : ""}',
                status: ToastificationType.success,
              );
              _loadSheet();
            } else if (state is BulkSubmitAssessmentScoresFailedState) {
              showCustomSnackBar(
                context: context,
                title: 'خطا در ذخیره نمرات',
                content: state.message,
                status: ToastificationType.error,
              );
            } else if (state is PublishAssessmentSuccessState) {
              setState(() => _assessment = state.assessment);
              final pub = state.assessment.isPublishedToParents;
              final notifPart = state.notifiedParentsCount > 0
                  ? ' (اعلان به ${state.notifiedParentsCount} ولی ارسال شد)'
                  : '';
              showCustomSnackBar(
                context: context,
                title: pub ? 'منتشر شد' : 'مخفی شد',
                content: pub
                    ? 'نتایج برای اولیا قابل مشاهده شد$notifPart.'
                    : 'نتایج از پنل اولیا مخفی شد.',
                status: ToastificationType.success,
              );
            } else if (state is PublishAssessmentFailedState) {
              showCustomSnackBar(
                context: context,
                title: 'خطا',
                content: state.message,
                status: ToastificationType.error,
              );
            }
          },
          buildWhen: (prev, curr) =>
              curr is AssessmentSheetLoadingState ||
              curr is AssessmentSheetSuccessState ||
              curr is AssessmentSheetFailedState ||
              curr is BulkSubmitAssessmentScoresLoadingState ||
              curr is BulkSubmitAssessmentScoresSuccessState ||
              curr is BulkSubmitAssessmentScoresFailedState ||
              curr is PublishAssessmentLoadingState ||
              curr is PublishAssessmentSuccessState ||
              curr is PublishAssessmentFailedState,
          builder: (context, state) {
            final isSaving = state is BulkSubmitAssessmentScoresLoadingState;
            final isPublishing = state is PublishAssessmentLoadingState;

            if (state is AssessmentSheetLoadingState && _students.isEmpty) {
              return GlobalLoadingSection();
            }
            if (state is AssessmentSheetFailedState && _students.isEmpty) {
              return GlobalErrorSection(
                message: state.message,
                onRetry: _loadSheet,
              );
            }

            final assessment = _assessment;

            return Column(
              children: [
                if (assessment != null)
                  Container(
                    margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceBright,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: theme.colorScheme.surfaceDim),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${assessment.subjectName} • کلاس ${assessment.classroomName}',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              assessment.date,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${assessment.assessmentTypeDisplay} • ${assessment.isNumeric ? "نمره عددی از ${formatNumericScore(assessment.maxScore)}" : "ارزشیابی توصیفی"}${assessment.averageScore != null ? " • میانگین: ${formatNumericScore(assessment.averageScore!)}" : ""}',
                          style: theme.textTheme.bodySmall,
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  assessment.isPublishedToParents
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_outlined,
                                  size: 18.r,
                                  color: assessment.isPublishedToParents
                                      ? AppColors.green
                                      : AppColors.yellow,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  assessment.isPublishedToParents
                                      ? 'قابل مشاهده برای اولیا'
                                      : 'خصوصی (مخفی از اولیا)',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: assessment.isPublishedToParents
                                        ? AppColors.green
                                        : AppColors.yellow,
                                  ),
                                ),
                              ],
                            ),
                            if (_canModify)
                              TextButton(
                                onPressed: isPublishing
                                    ? null
                                    : _showPublishDialog,
                                child: Text(
                                  assessment.isPublishedToParents
                                      ? 'لغو انتشار'
                                      : 'انتشار برای اولیا',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _students.isEmpty
                      ? const Center(
                          child: Text('دانش‌آموز فعالی در این کلاس یافت نشد.'),
                        )
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 16.h),
                          itemCount: _students.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final st = _students[index];
                            return _buildStudentScoreCard(
                              context: context,
                              index: index,
                              student: st,
                              assessment: assessment!,
                            );
                          },
                        ),
                ),
                if (_canModify && _students.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                    child: CustomElevatedButton(
                      loading: isSaving,
                      text: 'ذخیره نمرات کلاس (${_students.length} نفر)',
                      onTap: _submitScores,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStudentScoreCard({
    required BuildContext context,
    required int index,
    required AssessmentSheetStudentItem student,
    required AssessmentModel assessment,
  }) {
    final theme = Theme.of(context);
    final scoreCtrl = _scoreControllers[student.studentId];
    final noteCtrl = _noteControllers[student.studentId];

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: student.isAbsent
              ? AppColors.error.withValues(alpha: 0.5)
              : theme.colorScheme.surfaceDim,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}. ${student.displayName}',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      'فرزند ${student.fatherName.isNotEmpty ? student.fatherName : "—"} • ${student.nationalCode}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              FilterChip(
                label: const Text('غایب'),
                selected: student.isAbsent,
                selectedColor: AppColors.error.withValues(alpha: 0.2),
                checkmarkColor: AppColors.error,
                onSelected: _canModify
                    ? (val) {
                        setState(() {
                          student.isAbsent = val;
                          if (val) {
                            scoreCtrl?.clear();
                            student.descriptiveGrade = '';
                          }
                        });
                      }
                    : null,
              ),
            ],
          ),
          if (!student.isAbsent) ...[
            SizedBox(height: 10.h),
            if (assessment.isNumeric)
              TextField(
                controller: scoreCtrl,
                enabled: _canModify,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  labelText:
                      'نمره (از ${formatNumericScore(assessment.maxScore)})',
                  hintText: 'مثال: 18.5',
                ),
              )
            else
              Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: DescriptiveGrade.labelsFa.entries.map((entry) {
                  final selected = student.descriptiveGrade == entry.key;
                  return ChoiceChip(
                    label: Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.primary500,
                    onSelected: _canModify
                        ? (v) {
                            setState(() {
                              student.descriptiveGrade = v ? entry.key : '';
                            });
                          }
                        : null,
                  );
                }).toList(),
              ),
          ],
          SizedBox(height: 8.h),
          TextField(
            controller: noteCtrl,
            enabled: _canModify,
            decoration: const InputDecoration(
              isDense: true,
              hintText: 'یادداشت کوتاه معلم برای این دانش‌آموز (اختیاری)',
            ),
          ),
        ],
      ),
    );
  }
}
