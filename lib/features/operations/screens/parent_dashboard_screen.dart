import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/notification_bell_button.dart';
import 'package:school_flutter_frontend/features/operations/bloc/operations_bloc.dart';
import 'package:school_flutter_frontend/features/operations/models/assessment_models.dart';
import 'package:school_flutter_frontend/features/operations/models/operations_models.dart';
import 'package:school_flutter_frontend/features/operations/widgets/excel_export_bottom_sheet.dart';
import 'package:school_flutter_frontend/features/students/models/student_models.dart';

class ParentDashboardScreen extends StatefulWidget {
  /// 0 = خلاصه، 1 = حضور و غیاب، 2 = پرونده انضباطی، 3 = نمرات و ارزشیابی
  final int initialSection;

  const ParentDashboardScreen({super.key, this.initialSection = 0});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  List<StudentModel> _children = [];
  int? _selectedChildId;
  List<AttendanceRecordModel> _attendances = [];
  List<DisciplinaryRecordModel> _disciplines = [];
  List<AssessmentScoreModel> _assessmentScores = [];

  @override
  void initState() {
    super.initState();
    final bloc = BlocProvider.of<OperationsBloc>(context);
    final cached = bloc.cachedParentDashboard;
    if (cached != null) {
      _children = cached.children;
      _selectedChildId = cached.selectedChildId;
      _attendances = cached.attendances;
      _disciplines = cached.disciplines;
      _assessmentScores = cached.assessmentScores;
    } else if (widget.initialSection == 0) {
      bloc.add(GetParentDashboardDataEvent());
    }
  }

  void _loadParentData({int? childId, bool forceRefresh = true}) {
    BlocProvider.of<OperationsBloc>(context).add(
      GetParentDashboardDataEvent(childId: childId, forceRefresh: forceRefresh),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: BlocConsumer<OperationsBloc, OperationsState>(
          listenWhen: (previous, current) =>
              current is ParentDashboardSuccessState ||
              current is OperationsInitial,
          listener: (context, state) {
            if (state is ParentDashboardSuccessState) {
              setState(() {
                _children = state.children;
                _selectedChildId = state.selectedChildId;
                _attendances = state.attendances;
                _disciplines = state.disciplines;
                _assessmentScores = state.assessmentScores;
              });
            } else if (state is OperationsInitial) {
              setState(() {
                _children = [];
                _selectedChildId = null;
                _attendances = [];
                _disciplines = [];
                _assessmentScores = [];
              });
            }
          },
          buildWhen: (previous, current) =>
              current is ParentDashboardLoadingState ||
              current is ParentDashboardSuccessState ||
              current is ParentDashboardFailedState ||
              current is OperationsInitial,
          builder: (context, state) {
            if (state is ParentDashboardLoadingState && _children.isEmpty) {
              return GlobalLoadingSection();
            }

            if (state is ParentDashboardFailedState && _children.isEmpty) {
              return GlobalErrorSection(
                message: state.message,
                onRetry: () => _loadParentData(childId: _selectedChildId),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                _loadParentData(childId: _selectedChildId);
              },
              child: ListView(
                padding: EdgeInsets.all(20.r),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'پنل اولیا • ${currentUserModel.displayName}',
                              style: theme.textTheme.headlineMedium,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'مشاهده وضعیت تحصیلی، حضور و غیاب، انضباط و نمرات فرزند',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_selectedChildId != null)
                            IconButton(
                              tooltip: 'دانلود کارنامه اکسل فرزند',
                              onPressed: () {
                                final selectedChild = _children
                                    .where((c) => c.id == _selectedChildId)
                                    .firstOrNull;
                                if (selectedChild == null) return;
                                ExcelExportBottomSheet.show(
                                  context,
                                  classrooms: const [],
                                  initialMode: ExcelExportMode.fullActivity,
                                  fixedStudent: selectedChild,
                                );
                              },
                              icon: const Icon(
                                Icons.file_download_outlined,
                                color: AppColors.primary500,
                              ),
                            ),
                          const NotificationBellButton(),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  if (_children.isNotEmpty)
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: _children.map((child) {
                        final selected = child.id == _selectedChildId;
                        return ChoiceChip(
                          label: Text(
                            '${child.displayName} (${child.currentClassroomName ?? "بدون کلاس"})',
                          ),
                          selected: selected,
                          selectedColor: AppColors.primary500,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => _loadParentData(childId: child.id),
                        );
                      }).toList(),
                    ),
                  SizedBox(height: 16.h),
                  if (widget.initialSection == 0) _buildOverviewSection(),
                  if (widget.initialSection == 0 ||
                      widget.initialSection == 3) ...[
                    SizedBox(height: 16.h),
                    Text(
                      'نتایج ارزشیابی و امتحانات فرزند',
                      style: theme.textTheme.headlineMedium,
                    ),
                    SizedBox(height: 8.h),
                    _buildAssessmentScoresList(),
                  ],
                  if (widget.initialSection == 0 ||
                      widget.initialSection == 1) ...[
                    SizedBox(height: 16.h),
                    Text(
                      'سوابق حضور و غیاب فرزند',
                      style: theme.textTheme.headlineMedium,
                    ),
                    SizedBox(height: 8.h),
                    _buildAttendanceList(),
                  ],
                  if (widget.initialSection == 0 ||
                      widget.initialSection == 2) ...[
                    SizedBox(height: 20.h),
                    Text(
                      'پرونده انضباطی و تشویقی فرزند',
                      style: theme.textTheme.headlineMedium,
                    ),
                    SizedBox(height: 8.h),
                    _buildDisciplineList(),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOverviewSection() {
    final presentCount = _attendances
        .where((a) => a.status == AttendanceStatus.present)
        .length;
    final lateCount = _attendances
        .where((a) => a.status == AttendanceStatus.late)
        .length;
    final absentCount = _attendances
        .where(
          (a) =>
              a.status == AttendanceStatus.unexcusedAbsence ||
              a.status == AttendanceStatus.excusedAbsence,
        )
        .length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'حاضر',
            count: presentCount,
            color: AppColors.green,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _buildStatCard(
            label: 'تأخیر',
            count: lateCount,
            color: AppColors.yellow,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _buildStatCard(
            label: 'غیبت',
            count: absentCount,
            color: AppColors.error,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _buildStatCard(
            label: 'ارزشیابی',
            count: _assessmentScores.length,
            color: AppColors.primary500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required int count,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 6.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBright,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: theme.textTheme.headlineMedium?.copyWith(color: color),
          ),
          SizedBox(height: 4.h),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildAssessmentScoresList() {
    final theme = Theme.of(context);
    if (_assessmentScores.isEmpty) {
      return Text(
        'هنوز نتیجه ارزشیابی منتشرشده‌ای ثبت نشده است.',
        style: theme.textTheme.bodySmall,
      );
    }

    return Column(
      children: _assessmentScores
          .map(
            (sc) => Container(
              margin: EdgeInsets.only(bottom: 10.h),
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
                          '${sc.subjectName} • ${sc.assessmentTitle}',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: sc.isAbsent
                              ? AppColors.statusCancelledBg
                              : AppColors.statusConfirmedBg,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          sc.displayResult,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: sc.isAbsent
                                ? AppColors.statusCancelledFg
                                : AppColors.statusConfirmedFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${sc.assessmentTypeDisplay} • تاریخ ${sc.assessmentDate} • کلاس ${sc.classroomName}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (sc.note.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Text(
                      'یادداشت معلم: ${sc.note}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildAttendanceList() {
    final theme = Theme.of(context);
    if (_attendances.isEmpty) {
      return Text(
        'هنوز سابقه حضور و غیابی ثبت نشده است.',
        style: theme.textTheme.bodySmall,
      );
    }

    return Column(
      children: _attendances
          .map(
            (rec) => Container(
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
                          'تاریخ ${rec.date} (${rec.sessionLabelFa})',
                          style: theme.textTheme.titleMedium,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'کلاس ${rec.classroomName}${rec.note.isNotEmpty ? " • ${rec.note}" : ""}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: rec.status == AttendanceStatus.present
                          ? AppColors.statusConfirmedBg
                          : AppColors.statusCancelledBg,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      AttendanceStatus.labelFa(rec.status),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: rec.status == AttendanceStatus.present
                            ? AppColors.statusConfirmedFg
                            : AppColors.statusCancelledFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDisciplineList() {
    final theme = Theme.of(context);
    if (_disciplines.isEmpty) {
      return Text(
        'هیچ مورد انضباطی یا تشویقی ثبت نشده است.',
        style: theme.textTheme.bodySmall,
      );
    }

    return Column(
      children: _disciplines
          .map(
            (d) => Container(
              margin: EdgeInsets.only(bottom: 10.h),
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
                      Text(
                        d.categoryDisplay,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(d.date, style: theme.textTheme.bodySmall),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(d.description, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
