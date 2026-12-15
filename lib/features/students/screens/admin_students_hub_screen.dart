import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/notification_bell_button.dart';
import 'package:school_flutter_frontend/features/operations/widgets/excel_export_bottom_sheet.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/students/bloc/students_bloc.dart';
import 'package:toastification/toastification.dart';

import '../models/student_models.dart';
import '../widgets/widgets.dart';

class AdminStudentsHubScreen extends StatefulWidget {
  const AdminStudentsHubScreen({super.key});

  @override
  State<AdminStudentsHubScreen> createState() => _AdminStudentsHubScreenState();
}

class _AdminStudentsHubScreenState extends State<AdminStudentsHubScreen> {
  final PagingController<int, StudentModel> _studentsPagingController =
      PagingController(firstPageKey: 1);
  final PagingController<int, ParentStudentLinkModel>
  _parentLinksPagingController = PagingController(firstPageKey: 1);

  final TextEditingController _studentSearchController =
      TextEditingController();
  final TextEditingController _parentSearchController = TextEditingController();

  bool _hasLoadedMeta = false;
  List<ClassroomModel> _classrooms = [];
  List<ImportLogModel> _importLogs = [];

  int? _selectedClassroomFilter;
  String _searchQuery = '';
  bool? _parentVerifiedFilter; // null = همه | false = در انتظار تأیید | true = تأییدشده
  String _parentSearchQuery = '';

  bool get _isAdmin => currentUserModel.isSchoolAdmin;

  @override
  void initState() {
    super.initState();

    _studentsPagingController.addPageRequestListener((pageKey) {
      BlocProvider.of<StudentsBloc>(context).add(
        GetStudentsListEvent(
          page: pageKey,
          classroomId: _selectedClassroomFilter,
          query: _searchQuery.trim(),
        ),
      );
    });

    _parentLinksPagingController.addPageRequestListener((pageKey) {
      if (!_isAdmin) return;
      final parsed = _parseParentSearch(_parentSearchQuery);
      BlocProvider.of<StudentsBloc>(context).add(
        GetParentLinksListEvent(
          page: pageKey,
          isVerified: _parentVerifiedFilter,
          classroomId: _selectedClassroomFilter,
          nationalCode: parsed.nationalCode,
          phoneNumber: parsed.phoneNumber,
        ),
      );
    });

    _loadMetaData();
  }

  @override
  void dispose() {
    _studentsPagingController.dispose();
    _parentLinksPagingController.dispose();
    _studentSearchController.dispose();
    _parentSearchController.dispose();
    super.dispose();
  }

  String _normalizeDigits(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    var out = input;
    for (int i = 0; i < 10; i++) {
      out = out.replaceAll(persian[i], '$i').replaceAll(arabic[i], '$i');
    }
    return out;
  }

  ({String? phoneNumber, String? nationalCode, String textFilter})
  _parseParentSearch(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return (phoneNumber: null, nationalCode: null, textFilter: '');
    }
    final normalized = _normalizeDigits(trimmed);
    final isNumeric = RegExp(r'^\d+$').hasMatch(normalized);
    if (isNumeric) {
      if (normalized.startsWith('09') ||
          (normalized.startsWith('9') && normalized.length >= 3)) {
        return (phoneNumber: normalized, nationalCode: null, textFilter: '');
      }
      return (phoneNumber: null, nationalCode: normalized, textFilter: '');
    }
    return (phoneNumber: null, nationalCode: null, textFilter: trimmed);
  }

  void _loadMetaData() {
    BlocProvider.of<StudentsBloc>(context)
        .add(GetStudentsMetaDataEvent(isAdmin: _isAdmin));
  }

  void _refreshAll() {
    _loadMetaData();
    _studentsPagingController.refresh();
    if (_isAdmin) {
      _parentLinksPagingController.refresh();
    }
  }

  void _refreshStudents() {
    _studentsPagingController.refresh();
  }

  void _refreshParentLinks() {
    if (!_isAdmin) return;
    _parentLinksPagingController.refresh();
  }

  void _verifyParentLink(ParentStudentLinkModel link) {
    BlocProvider.of<StudentsBloc>(context)
        .add(VerifyParentLinkEvent(linkId: link.id));
  }

  void _unverifyParentLink(ParentStudentLinkModel link) {
    BlocProvider.of<StudentsBloc>(context)
        .add(UnverifyParentLinkEvent(linkId: link.id));
  }

  void _showStudentFormDialog({StudentModel? existing}) {
    StudentFormBottomSheet.show(
      context,
      existing: existing,
      classrooms: _classrooms,
      onSuccess: _refreshStudents,
    );
  }

  void _showAssignParentDialog({StudentModel? student}) {
    AssignParentBottomSheet.show(
      context,
      student: student,
      onSuccess: _refreshParentLinks,
    );
  }

  void _showChangeParentPhoneDialog(ParentStudentLinkModel link) {
    ChangeParentPhoneBottomSheet.show(
      context,
      link: link,
      onSuccess: _refreshParentLinks,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      Tab(height: 38.h, text: 'دانش‌آموزان'),
      if (_isAdmin) Tab(height: 38.h, text: 'اتصال اولیا'),
      if (_isAdmin) Tab(height: 38.h, text: 'ایمپورت اکسل'),
    ];

    return DefaultTabController(
      key: ValueKey('students_hub_tabs_${_isAdmin}_${tabs.length}'),
      length: tabs.length,
      child: Scaffold(
        body: SafeArea(
          child: BlocConsumer<StudentsBloc, StudentsState>(
            listenWhen: (previous, current) =>
                current is StudentsMetaDataSuccessState ||
                current is StudentsListSuccessState ||
                current is StudentsListFailedState ||
                current is ParentLinksListSuccessState ||
                current is ParentLinksListFailedState ||
                current is ToggleParentLinkVerifySuccessState ||
                current is ToggleParentLinkVerifyFailedState ||
                current is ImportLogsSuccessState,
            listener: (context, state) {
              if (state is StudentsMetaDataSuccessState) {
                setState(() {
                  _hasLoadedMeta = true;
                  _classrooms = state.classrooms;
                  _importLogs = state.importLogs;
                });
              } else if (state is ImportLogsSuccessState) {
                setState(() {
                  _importLogs = state.importLogs;
                });
              } else if (state is StudentsListSuccessState) {
                // جلوگیری از اعمال پاسخ‌های قدیمی در جستجوی سریع
                if (state.classroomId != _selectedClassroomFilter ||
                    (state.query ?? '') != _searchQuery.trim()) {
                  return;
                }
                final newItems = state.response.results;
                final nextPageKey = state.nextPage;
                if (state.page == 1) {
                  _studentsPagingController.value = PagingState(
                    nextPageKey: nextPageKey,
                    error: null,
                    itemList: newItems,
                  );
                } else if (nextPageKey == null) {
                  _studentsPagingController.appendLastPage(newItems);
                } else {
                  _studentsPagingController.appendPage(newItems, nextPageKey);
                }
              } else if (state is StudentsListFailedState) {
                _studentsPagingController.error = state.message;
              } else if (state is ParentLinksListSuccessState) {
                final parsed = _parseParentSearch(_parentSearchQuery);
                if (state.classroomId != _selectedClassroomFilter ||
                    state.isVerified != _parentVerifiedFilter ||
                    state.nationalCode != parsed.nationalCode ||
                    state.phoneNumber != parsed.phoneNumber) {
                  return;
                }
                final newItems = state.response.results;
                final nextPageKey = state.nextPage;
                if (state.page == 1) {
                  _parentLinksPagingController.value = PagingState(
                    nextPageKey: nextPageKey,
                    error: null,
                    itemList: newItems,
                  );
                } else if (nextPageKey == null) {
                  _parentLinksPagingController.appendLastPage(newItems);
                } else {
                  _parentLinksPagingController.appendPage(
                    newItems,
                    nextPageKey,
                  );
                }
              } else if (state is ParentLinksListFailedState) {
                _parentLinksPagingController.error = state.message;
              } else if (state is ToggleParentLinkVerifySuccessState) {
                showCustomSnackBar(
                  context: context,
                  title: 'موفق',
                  content: state.message,
                  status: ToastificationType.success,
                );
                _refreshParentLinks();
              } else if (state is ToggleParentLinkVerifyFailedState) {
                showCustomSnackBar(
                  context: context,
                  title: 'خطا',
                  content: state.message,
                  status: ToastificationType.error,
                );
              }
            },
            buildWhen: (previous, current) =>
                current is StudentsMetaDataLoadingState ||
                current is StudentsMetaDataSuccessState ||
                current is StudentsMetaDataFailedState ||
                current is ImportLogsSuccessState,
            builder: (context, state) {
              final textFilter = _parseParentSearch(_parentSearchQuery)
                  .textFilter;

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isAdmin
                              ? 'دانش‌آموزان، اولیا و اکسل'
                              : 'جستجو و لیست دانش‌آموزان کلاس من',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const NotificationBellButton(),
                            IconButton(
                              onPressed: _refreshAll,
                              icon: const Icon(Icons.refresh_rounded),
                            ),
                            IconButton(
                              tooltip: 'خروجی اکسل جامع کلاس',
                              onPressed: () => ExcelExportBottomSheet.show(
                                context,
                                classrooms: _classrooms,
                                initialMode: ExcelExportMode.fullActivity,
                                initialClassroomId: _selectedClassroomFilter,
                              ),
                              icon: const Icon(
                                Icons.file_download_outlined,
                                color: AppColors.primary500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_isAdmin)
                    TabBar(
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
                    child:
                        state is StudentsMetaDataLoadingState && !_hasLoadedMeta
                        ? GlobalLoadingSection()
                        : state is StudentsMetaDataFailedState &&
                              !_hasLoadedMeta
                        ? GlobalErrorSection(
                            message: state.message,
                            onRetry: _loadMetaData,
                          )
                        : TabBarView(
                            children: [
                              StudentsTab(
                                onExportStudentActivity: (st) =>
                                    ExcelExportBottomSheet.show(
                                      context,
                                      classrooms: _classrooms,
                                      initialMode: ExcelExportMode.fullActivity,
                                      fixedStudent: st,
                                    ),

                                isAdmin: _isAdmin,
                                classrooms: _classrooms,
                                pagingController: _studentsPagingController,
                                searchController: _studentSearchController,
                                onSearchChanged: (val) {
                                  _searchQuery = val;
                                  _refreshStudents();
                                },
                                onSearchClear: () {
                                  _studentSearchController.clear();
                                  _searchQuery = '';
                                  _refreshStudents();
                                },
                                onClassroomFilterSelected: (classroomId) {
                                  _selectedClassroomFilter = classroomId;
                                  _refreshStudents();
                                  if (_isAdmin) {
                                    _refreshParentLinks();
                                  }
                                },
                                onAddStudent: () => _showStudentFormDialog(),
                                onEditStudent: (st) =>
                                    _showStudentFormDialog(existing: st),
                                onAssignParent: (st) =>
                                    _showAssignParentDialog(student: st),
                              ),
                              if (_isAdmin)
                                ParentLinksTab(
                                  pagingController:
                                      _parentLinksPagingController,
                                  searchController: _parentSearchController,
                                  textFilter: textFilter,
                                  onSearchChanged: (val) {
                                    final prevParsed = _parseParentSearch(
                                      _parentSearchQuery,
                                    );
                                    final nextParsed = _parseParentSearch(val);
                                    setState(() => _parentSearchQuery = val);
                                    if (prevParsed.phoneNumber !=
                                            nextParsed.phoneNumber ||
                                        prevParsed.nationalCode !=
                                            nextParsed.nationalCode) {
                                      _refreshParentLinks();
                                    }
                                  },
                                  onSearchClear: () {
                                    _parentSearchController.clear();
                                    final hadServerFilter =
                                        _parseParentSearch(_parentSearchQuery)
                                                .phoneNumber !=
                                            null ||
                                        _parseParentSearch(_parentSearchQuery)
                                                .nationalCode !=
                                            null;
                                    setState(() => _parentSearchQuery = '');
                                    if (hadServerFilter) {
                                      _refreshParentLinks();
                                    }
                                  },
                                  onVerifiedFilterSelected: (verified) {
                                    _parentVerifiedFilter = verified;
                                    _refreshParentLinks();
                                  },
                                  onAssignParent: () =>
                                      _showAssignParentDialog(),
                                  onChangePhone: _showChangeParentPhoneDialog,
                                  onVerify: _verifyParentLink,
                                  onUnverify: _unverifyParentLink,
                                ),
                              if (_isAdmin)
                                ExcelImportTab(
                                  classrooms: _classrooms,
                                  importLogs: _importLogs,
                                  onStudentImportCompleted: _refreshAll,
                                  onParentImportCompleted: _refreshParentLinks,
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
