import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/search_box_widget.dart';
import 'package:school_flutter_frontend/core/widgets/categories_list_filter.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_error.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_indicator.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';

import '../models/student_models.dart';
import 'student_card.dart';

class StudentsTab extends StatefulWidget {
  final bool isAdmin;
  final List<ClassroomModel> classrooms;
  final PagingController<int, StudentModel> pagingController;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final ValueChanged<int?> onClassroomFilterSelected;
  final VoidCallback onAddStudent;
  final ValueChanged<StudentModel> onEditStudent;
  final ValueChanged<StudentModel> onAssignParent;
  final ValueChanged<StudentModel> onExportStudentActivity;
  const StudentsTab({
    super.key,
    required this.isAdmin,
    required this.classrooms,
    required this.pagingController,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onClassroomFilterSelected,
    required this.onAddStudent,
    required this.onEditStudent,
    required this.onAssignParent,
    required this.onExportStudentActivity,
  });

  @override
  State<StudentsTab> createState() => _StudentsTabState();
}

class _StudentsTabState extends State<StudentsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_students',
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              onPressed: widget.onAddStudent,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('دانش‌آموز جدید'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 8.h),
            child: SearchBoxWidget(
              controller: widget.searchController,
              backColor: theme.colorScheme.surfaceBright,
              haveFilter: false,
              onChanged: widget.onSearchChanged,
              onCloseTap: widget.onSearchClear,
            ),
          ),
          if (widget.classrooms.isNotEmpty)
            CategoriesListFilter(
              categories: [
                'همه کلاس‌ها',
                ...widget.classrooms.map((c) => c.name),
              ],
              onCategorySelected: (selectedName) {
                if (selectedName == 'همه کلاس‌ها') {
                  widget.onClassroomFilterSelected(null);
                } else {
                  final matched = widget.classrooms
                      .where((c) => c.name == selectedName)
                      .firstOrNull;
                  widget.onClassroomFilterSelected(matched?.id);
                }
              },
            ),
          SizedBox(height: 8.h),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => widget.pagingController.refresh(),
              child: PagedListView<int, StudentModel>.separated(
                pagingController: widget.pagingController,
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 88.h),
                separatorBuilder: (context, index) => SizedBox(height: 10.h),
                builderDelegate: PagedChildBuilderDelegate<StudentModel>(
                  itemBuilder: (context, st, index) => StudentCard(
                    onExportActivityReport: () =>
                        widget.onExportStudentActivity(st),
                    student: st,
                    isAdmin: widget.isAdmin,
                    onAssignParent: () => widget.onAssignParent(st),
                    onEdit: () => widget.onEditStudent(st),
                  ),
                  firstPageProgressIndicatorBuilder: (_) =>
                      GlobalLoadingSection(),
                  firstPageErrorIndicatorBuilder: (_) => GlobalErrorSection(
                    message: widget.pagingController.error
                        .toString()
                        .replaceFirst('Exception: ', ''),
                    onRetry: widget.pagingController.retryLastFailedRequest,
                  ),
                  noItemsFoundIndicatorBuilder: (context) => SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                    child: const Center(child: Text('دانش‌آموزی یافت نشد.')),
                  ),
                  newPageProgressIndicatorBuilder: (_) =>
                      const GlobalPaginationLoadingSection(),
                  newPageErrorIndicatorBuilder: (_) =>
                      GlobalPaginationErrorSection(
                        message: widget.pagingController.error
                            .toString()
                            .replaceFirst('Exception: ', ''),
                        onRetry: widget.pagingController.retryLastFailedRequest,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
