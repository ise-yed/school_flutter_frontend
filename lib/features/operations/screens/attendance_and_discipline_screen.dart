import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/notification_bell_button.dart';
import 'package:school_flutter_frontend/features/operations/bloc/operations_bloc.dart';
import 'package:school_flutter_frontend/features/operations/models/operations_models.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/students/models/student_models.dart';
import 'package:toastification/toastification.dart';

import '../widgets/widgets.dart';

class AttendanceAndDisciplineScreen extends StatefulWidget {
  final int initialTabIndex;

  const AttendanceAndDisciplineScreen({super.key, this.initialTabIndex = 0});

  @override
  State<AttendanceAndDisciplineScreen> createState() =>
      _AttendanceAndDisciplineScreenState();
}

class _AttendanceAndDisciplineScreenState
    extends State<AttendanceAndDisciplineScreen> {
  final PagingController<int, AttendanceRecordModel>
      _attendancePagingController = PagingController(firstPageKey: 1);
  final PagingController<int, DisciplinaryRecordModel>
      _disciplinePagingController = PagingController(firstPageKey: 1);

  List<ClassroomModel> _classrooms = [];
  List<GradeModel> _grades = [];
  List<StudentModel> _students = [];

  // وضعیت تب ۱: برگه حضور و غیاب کلاسی
  int? _sheetClassroomId;
  late String _sheetJalaliDate;
  int _sheetSessionNumber = 1;
  AttendanceSheetModel? _currentSheet;

  // وضعیت فیلتر تب ۲ و تب ۳
  int? _historyClassroomFilter;
  String? _disciplineCategoryFilter;

  // وضعیت تب ۴ (اعلان‌ها و لاگ ارسال ویژه ادمین مدرسه)
  List<AnnouncementModel> _announcements = [];
  List<NotificationDeliveryModel> _deliveries = [];

  bool get _isAdmin => currentUserModel.isSchoolAdmin;

  @override
  void initState() {
    super.initState();
    final nowJ = Jalali.now();
    _sheetJalaliDate =
        '${nowJ.year}-${nowJ.month.toString().padLeft(2, '0')}-${nowJ.day.toString().padLeft(2, '0')}';

    final bloc = BlocProvider.of<OperationsBloc>(context);

    _attendancePagingController.addPageRequestListener((pageKey) {
      bloc.add(
        GetAttendanceRecordsListEvent(
          page: pageKey,
          classroomId: _historyClassroomFilter,
        ),
      );
    });

    _disciplinePagingController.addPageRequestListener((pageKey) {
      bloc.add(
        GetDisciplinaryRecordsListEvent(
          page: pageKey,
          category: _disciplineCategoryFilter,
        ),
      );
    });

    _loadAllInitial();
  }

  @override
  void dispose() {
    _attendancePagingController.dispose();
    _disciplinePagingController.dispose();
    super.dispose();
  }

  void _loadAllInitial() {
    final bloc = BlocProvider.of<OperationsBloc>(context);
    bloc.add(GetOperationsMetaDataEvent());
    if (_isAdmin) {
      bloc.add(GetAnnouncementsAndDeliveriesEvent(page: 1));
    }
  }

  void _loadAttendanceSheet() {
    if (_sheetClassroomId == null) return;
    BlocProvider.of<OperationsBloc>(context).add(
      GetAttendanceSheetEvent(
        classroomId: _sheetClassroomId!,
        date: _sheetJalaliDate,
        sessionNumber: _sheetSessionNumber,
      ),
    );
  }

  void _resetAndReloadAttendanceHistory() {
    final bloc = BlocProvider.of<OperationsBloc>(context);
    _attendancePagingController.value = const PagingState(
      nextPageKey: null,
      error: null,
      itemList: [],
    );
    bloc.add(
      GetAttendanceRecordsListEvent(
        page: 1,
        classroomId: _historyClassroomFilter,
      ),
    );
  }

  void _resetAndReloadDisciplineList() {
    final bloc = BlocProvider.of<OperationsBloc>(context);
    _disciplinePagingController.value = const PagingState(
      nextPageKey: null,
      error: null,
      itemList: [],
    );
    bloc.add(
      GetDisciplinaryRecordsListEvent(
        page: 1,
        category: _disciplineCategoryFilter,
      ),
    );
  }

  void _submitAttendanceSheet() {
    if (_currentSheet == null || _currentSheet!.students.isEmpty) return;
    final records = _currentSheet!.students
        .map(
          (s) => {
            'student_id': s.studentId,
            'status': s.status,
            'note': s.note,
          },
        )
        .toList();

    BlocProvider.of<OperationsBloc>(context).add(
      BulkSubmitAttendanceEvent(
        classroomId: _currentSheet!.classroomId,
        date: _sheetJalaliDate,
        sessionNumber: _sheetSessionNumber,
        defaultPresentForOthers: true,
        records: records,
      ),
    );
  }

  void _showAuditHistoryBottomSheet({
    required String title,
    required int recordId,
    required bool isAttendance,
  }) {
    AuditHistoryBottomSheet.show(
      context,
      title: title,
      recordId: recordId,
      isAttendance: isAttendance,
    );
  }

  void _showDisciplineFormDialog({DisciplinaryRecordModel? existing}) {
    DisciplineFormBottomSheet.show(
      context,
      existing: existing,
      students: _students,
      defaultDate: _sheetJalaliDate,
      onSuccess: _resetAndReloadDisciplineList,
    );
  }

  void _showCreateAnnouncementDialog() {
    CreateAnnouncementBottomSheet.show(
      context,
      grades: _grades,
      classrooms: _classrooms,
      onSuccess: () =>
          context.read<OperationsBloc>().add(GetAnnouncementsAndDeliveriesEvent(page: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      Tab(height: 38.h, text: 'ثبت حضور کلاسی'),
      Tab(height: 38.h, text: 'سوابق حضور'),
      Tab(height: 38.h, text: 'پرونده انضباطی'),
      if (_isAdmin) Tab(height: 38.h, text: 'اعلان‌ها و لاگ ارسال'),
    ];

    final safeInitIndex = widget.initialTabIndex < tabs.length
        ? widget.initialTabIndex
        : 0;

    return DefaultTabController(
      key: ValueKey('attendance_discipline_tabs_${_isAdmin}_${tabs.length}'),
      length: tabs.length,
      initialIndex: safeInitIndex,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: BlocConsumer<OperationsBloc, OperationsState>(
            listenWhen: (previous, current) =>
                current is OperationsMetaDataSuccessState ||
                current is AttendanceSheetSuccessState ||
                current is AttendanceSheetFailedState ||
                current is BulkSubmitAttendanceSuccessState ||
                current is BulkSubmitAttendanceFailedState ||
                current is AnnouncementsSuccessState,
            listener: (context, state) {
              if (state is OperationsMetaDataSuccessState) {
                setState(() {
                  _classrooms = state.classrooms;
                  _grades = state.grades;
                  _students = state.students;
                  if (_sheetClassroomId == null && _classrooms.isNotEmpty) {
                    _sheetClassroomId = _classrooms.first.id;
                  }
                });
                if (_sheetClassroomId != null) {
                  _loadAttendanceSheet();
                }
              } else if (state is AttendanceSheetSuccessState) {
                setState(() {
                  _currentSheet = state.sheet;
                });
              } else if (state is AttendanceSheetFailedState) {
                setState(() {
                  _currentSheet = null;
                });
                showCustomSnackBar(
                  context: context,
                  title: 'عدم دسترسی یا خطا در دریافت لیست کلاس',
                  content: state.message,
                  status: ToastificationType.error,
                );
              } else if (state is BulkSubmitAttendanceSuccessState) {
                showCustomSnackBar(
                  context: context,
                  title: 'ثبت حضور و غیاب انجام شد',
                  content:
                      'ایجاد: ${state.createdCount} | ویرایش: ${state.updatedCount}',
                  status: ToastificationType.success,
                );
                _resetAndReloadAttendanceHistory();
              } else if (state is BulkSubmitAttendanceFailedState) {
                showCustomSnackBar(
                  context: context,
                  title: 'خطا در ثبت حضور و غیاب',
                  content: state.message,
                  status: ToastificationType.error,
                );
              } else if (state is AnnouncementsSuccessState) {
                setState(() {
                  _announcements = state.announcements;
                  _deliveries = state.deliveries;
                });
              }
            },
            buildWhen: (previous, current) =>
                current is OperationsMetaDataLoadingState ||
                current is OperationsMetaDataSuccessState ||
                current is OperationsMetaDataFailedState,
            builder: (context, state) {
              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isAdmin
                              ? 'حضور و غیاب، انضباط و اعلان‌ها'
                              : 'حضور و غیاب و انضباط کلاس من',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const NotificationBellButton(),
                            IconButton(
                              onPressed: () {
                                _loadAllInitial();
                                _resetAndReloadAttendanceHistory();
                                _resetAndReloadDisciplineList();
                              },
                              icon: const Icon(Icons.refresh_rounded),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    isScrollable: true,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelColor: AppColors.primary500,
                    unselectedLabelColor: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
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
                    child: state is OperationsMetaDataLoadingState &&
                            _classrooms.isEmpty
                        ? GlobalLoadingSection()
                        : state is OperationsMetaDataFailedState &&
                                _classrooms.isEmpty
                            ? GlobalErrorSection(
                                message: state.message,
                                onRetry: _loadAllInitial,
                              )
                            : TabBarView(
                                children: [
                                  AttendanceSheetTab(
                                    classrooms: _classrooms,
                                    selectedClassroomId: _sheetClassroomId,
                                    selectedJalaliDate: _sheetJalaliDate,
                                    selectedSessionNumber: _sheetSessionNumber,
                                    currentSheet: _currentSheet,
                                    onClassroomChanged: (id) {
                                      setState(() => _sheetClassroomId = id);
                                      _loadAttendanceSheet();
                                    },
                                    onDateChanged: (d) {
                                      setState(() => _sheetJalaliDate = d);
                                      _loadAttendanceSheet();
                                    },
                                    onSessionChanged: (s) {
                                      setState(() => _sheetSessionNumber = s);
                                      _loadAttendanceSheet();
                                    },
                                    onStudentStatusChanged: (idx, status) {
                                      setState(() {
                                        _currentSheet?.students[idx].status =
                                            status;
                                      });
                                    },
                                    onSubmit: _submitAttendanceSheet,
                                  ),
                                  AttendanceHistoryTab(
                                    classrooms: _classrooms,
                                    classroomFilter: _historyClassroomFilter,
                                    pagingController:
                                        _attendancePagingController,
                                    onClassroomFilterChanged: (filter) {
                                      _historyClassroomFilter = filter;
                                      _resetAndReloadAttendanceHistory();
                                    },
                                    onRetry: _resetAndReloadAttendanceHistory,
                                    onShowAuditHistory: (rec) =>
                                        _showAuditHistoryBottomSheet(
                                      title:
                                          'تاریخچه تغییرات حضور «${rec.studentFullName}»',
                                      recordId: rec.id,
                                      isAttendance: true,
                                    ),
                                  ),
                                  DisciplineTab(
                                    pagingController:
                                        _disciplinePagingController,
                                    categoryFilter: _disciplineCategoryFilter,
                                    onCategoryFilterChanged: (filter) {
                                      _disciplineCategoryFilter = filter;
                                      _resetAndReloadDisciplineList();
                                    },
                                    onRetry: _resetAndReloadDisciplineList,
                                    onAddNew: () => _showDisciplineFormDialog(),
                                    onShowAuditHistory: (item) =>
                                        _showAuditHistoryBottomSheet(
                                      title:
                                          'تاریخچه تغییرات پرونده «${item.studentFullName}»',
                                      recordId: item.id,
                                      isAttendance: false,
                                    ),
                                    onEdit: (item) =>
                                        _showDisciplineFormDialog(
                                      existing: item,
                                    ),
                                  ),
                                  if (_isAdmin)
                                    AnnouncementsTab(
                                      announcements: _announcements,
                                      deliveries: _deliveries,
                                      onAddNew: _showCreateAnnouncementDialog,
                                      onRetry: () => context
                                          .read<OperationsBloc>()
                                          .add(
                                            GetAnnouncementsAndDeliveriesEvent(
                                              page: 1,
                                            ),
                                          ),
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
