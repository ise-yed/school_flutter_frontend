import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/notification_bell_button.dart';
import 'package:school_flutter_frontend/features/schools/bloc/schools_bloc.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:toastification/toastification.dart';

import '../widgets/widgets.dart';

class SchoolStructureScreen extends StatefulWidget {
  const SchoolStructureScreen({super.key});

  @override
  State<SchoolStructureScreen> createState() => _SchoolStructureScreenState();
}

class _SchoolStructureScreenState extends State<SchoolStructureScreen> {
  List<AcademicYearModel> _years = [];
  List<GradeModel> _grades = [];
  List<ClassroomModel> _classrooms = [];
  List<TeacherAssignmentModel> _assignments = [];
  List<StaffMemberModel> _staff = [];

  bool get _isAdmin => currentUserModel.isSchoolAdmin;

  @override
  void initState() {
    super.initState();
    _dispatchLoad();
  }

  void _dispatchLoad() {
    BlocProvider.of<SchoolsBloc>(context)
        .add(GetSchoolStructureDataEvent(isAdmin: _isAdmin));
  }

  void _showClassroomFormDialog({ClassroomModel? classroom}) {
    ClassroomFormBottomSheet.show(
      context,
      classroom: classroom,
      years: _years,
      grades: _grades,
      isAdmin: _isAdmin,
    );
  }

  Future<void> _handleDeleteClassroom(ClassroomModel c) async {
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'حذف کلاس «${c.name}»',
      content: 'آیا از حذف و غیرفعال‌سازی این کلاس اطمینان دارید؟',
    );
    if (!confirmed || !mounted) return;
    BlocProvider.of<SchoolsBloc>(context).add(
      DeactivateClassroomEvent(
        classroomId: c.id,
        classroomName: c.name,
        isAdmin: _isAdmin,
      ),
    );
  }

  void _showCreateAssignmentDialog() {
    AssignmentFormBottomSheet.show(
      context,
      staff: _staff,
      classrooms: _classrooms,
      isAdmin: _isAdmin,
    );
  }

  Future<void> _handleDeleteAssignment(TeacherAssignmentModel a) async {
    final ok = await showConfirmDeleteDialog(
      context: context,
      title: 'حذف زنگ کلاسی',
      content:
          'آیا از حذف درس «${a.subjectName}» در زنگ ${a.sessionNumber} اطمینان دارید؟',
    );
    if (!ok || !mounted) return;
    BlocProvider.of<SchoolsBloc>(context).add(
      DeleteTeacherAssignmentEvent(
        assignmentId: a.id,
        isAdmin: _isAdmin,
      ),
    );
  }

  void _showCreateAcademicYearDialog() {
    AcademicYearFormBottomSheet.show(
      context,
      years: _years,
      isAdmin: _isAdmin,
    );
  }

  void _handleSetCurrentAcademicYear(AcademicYearModel y) {
    BlocProvider.of<SchoolsBloc>(context).add(
      SetCurrentAcademicYearEvent(
        yearId: y.id,
        isAdmin: _isAdmin,
      ),
    );
  }

  void _handleDeleteAcademicYear(AcademicYearModel y) {
    BlocProvider.of<SchoolsBloc>(context).add(
      DeleteAcademicYearEvent(
        yearId: y.id,
        isAdmin: _isAdmin,
      ),
    );
  }

  void _showCreateGradeDialog() {
    GradeFormBottomSheet.show(
      context,
      isAdmin: _isAdmin,
    );
  }

  void _handleDeleteGrade(GradeModel g) {
    BlocProvider.of<SchoolsBloc>(context).add(
      DeleteGradeEvent(gradeId: g.id, isAdmin: _isAdmin),
    );
  }

  void _showStaffFormDialog({StaffMemberModel? existing}) {
    StaffFormBottomSheet.show(
      context,
      existing: existing,
      isAdmin: _isAdmin,
    );
  }

  Future<void> _handleDeleteStaff(StaffMemberModel s) async {
    final confirmed = await showConfirmDeleteDialog(
      context: context,
      title: 'حذف «${s.fullName}»',
      content: 'آیا از حذف این کاربر از کادر مدرسه اطمینان دارید؟',
    );
    if (!confirmed || !mounted) return;
    BlocProvider.of<SchoolsBloc>(context).add(
      DeleteStaffMemberEvent(
        staffId: s.id,
        fullName: s.fullName,
        isAdmin: _isAdmin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      Tab(height: 38.h, text: 'کلاس‌ها'),
      Tab(height: 38.h, text: 'برنامه معلمان'),
      if (_isAdmin) Tab(height: 38.h, text: 'سال تحصیلی و پایه'),
      if (_isAdmin) Tab(height: 38.h, text: 'کادر و معلمان'),
    ];

    return DefaultTabController(
      key: ValueKey('school_structure_tabs_${_isAdmin}_${tabs.length}'),
      length: tabs.length,
      child: Scaffold(
        body: SafeArea(
          child: BlocConsumer<SchoolsBloc, SchoolsState>(
            buildWhen: (previous, current) =>
                current is SchoolStructureLoadingState ||
                current is SchoolStructureSuccessState ||
                current is SchoolStructureFailedState,
            listener: (context, state) {
              if (state is SchoolStructureSuccessState) {
                _years = state.years;
                _grades = state.grades;
                _classrooms = state.classrooms;
                _assignments = state.assignments;
                _staff = state.staff;
              } else if (state is SchoolsActionSuccessState) {
                showCustomSnackBar(
                  context: context,
                  title: 'موفق',
                  content: state.message,
                  status: ToastificationType.success,
                );
              } else if (state is SchoolsActionFailedState) {
                showCustomSnackBar(
                  context: context,
                  title: 'خطا',
                  content: state.message,
                  status: ToastificationType.error,
                );
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isAdmin
                                    ? 'ساختار آموزشی و کادر مدرسه'
                                    : 'کلاس‌ها و برنامه هفتگی من',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '${currentUserModel.displayName} • ${currentUserModel.roleDisplayFa}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const NotificationBellButton(),
                        IconButton(
                          onPressed: _dispatchLoad,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    isScrollable: _isAdmin,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelColor: AppColors.primary500,
                    unselectedLabelColor:
                        Theme.of(context).colorScheme.onSurfaceVariant,
                    indicatorColor: AppColors.primary500,
                    labelStyle: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'IRANYekan',
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'IRANYekan',
                    ),
                    tabs: tabs,
                  ),
                  Expanded(
                    child: state is SchoolStructureLoadingState
                        ? GlobalLoadingSection()
                        : state is SchoolStructureFailedState
                            ? GlobalErrorSection(
                                message: state.message,
                                onRetry: _dispatchLoad,
                              )
                            : TabBarView(
                                children: [
                                  ClassroomsTab(
                                    classrooms: _classrooms,
                                    isAdmin: _isAdmin,
                                    onAddClassroom: () =>
                                        _showClassroomFormDialog(),
                                    onEditClassroom: (c) =>
                                        _showClassroomFormDialog(classroom: c),
                                    onDeleteClassroom: _handleDeleteClassroom,
                                  ),
                                  AssignmentsTab(
                                    assignments: _assignments,
                                    isAdmin: _isAdmin,
                                    onAddAssignment:
                                        _showCreateAssignmentDialog,
                                    onDeleteAssignment:
                                        _handleDeleteAssignment,
                                  ),
                                  if (_isAdmin)
                                    AcademicYearsAndGradesTab(
                                      years: _years,
                                      grades: _grades,
                                      onAddAcademicYear:
                                          _showCreateAcademicYearDialog,
                                      onSetCurrentAcademicYear:
                                          _handleSetCurrentAcademicYear,
                                      onDeleteAcademicYear:
                                          _handleDeleteAcademicYear,
                                      onAddGrade: _showCreateGradeDialog,
                                      onDeleteGrade: _handleDeleteGrade,
                                    ),
                                  if (_isAdmin)
                                    StaffTab(
                                      staff: _staff,
                                      currentUserId: currentUserModel.id,
                                      onAddStaff: () =>
                                          _showStaffFormDialog(),
                                      onEditStaff: (s) =>
                                          _showStaffFormDialog(existing: s),
                                      onDeleteStaff: _handleDeleteStaff,
                                    ),
                                ],
                              ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
