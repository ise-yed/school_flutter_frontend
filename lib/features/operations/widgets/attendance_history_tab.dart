import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:school_flutter_frontend/core/widgets/categories_list_filter.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_error.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_indicator.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';

import '../bloc/operations_bloc.dart';
import '../models/operations_models.dart';
import 'attendance_record_card.dart';

class AttendanceHistoryTab extends StatelessWidget {
  final List<ClassroomModel> classrooms;
  final int? classroomFilter;
  final PagingController<int, AttendanceRecordModel> pagingController;
  final ValueChanged<int?> onClassroomFilterChanged;
  final VoidCallback onRetry;
  final void Function(AttendanceRecordModel record) onShowAuditHistory;

  const AttendanceHistoryTab({
    super.key,
    required this.classrooms,
    required this.classroomFilter,
    required this.pagingController,
    required this.onClassroomFilterChanged,
    required this.onRetry,
    required this.onShowAuditHistory,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<OperationsBloc>(context);

    return BlocConsumer<OperationsBloc, OperationsState>(
      buildWhen: (previous, current) =>
          current is AttendanceRecordsLoadingState ||
          current is AttendanceRecordsSuccessState ||
          current is AttendanceRecordsFailedState,
      listener: (context, state) {
        if (state is AttendanceRecordsSuccessState) {
          final newItems = state.recordsResponse.results;
          final nextPageKey = state.nextPage;

          if (!state.hasPrevPage && state.page == 1) {
            pagingController.value = PagingState(
              nextPageKey: nextPageKey,
              error: null,
              itemList: [],
            );
          }

          if (nextPageKey == null) {
            pagingController.appendLastPage(newItems);
          } else {
            pagingController.appendPage(newItems, nextPageKey);
          }
        } else if (state is AttendanceRecordsFailedState) {
          pagingController.error = state.message;
        }
      },
      builder: (context, state) {
        final isFirstPage = pagingController.itemList == null ||
            pagingController.itemList!.isEmpty;

        return Column(
          children: [
            SizedBox(height: 10.h),
            if (classrooms.isNotEmpty)
              CategoriesListFilter(
                categories: ['همه کلاس‌ها', ...classrooms.map((c) => c.name)],
                onCategorySelected: (name) {
                  if (name == 'همه کلاس‌ها') {
                    onClassroomFilterChanged(null);
                  } else {
                    final matched = classrooms
                        .where((c) => c.name == name)
                        .map((c) => c.id)
                        .firstOrNull;
                    onClassroomFilterChanged(matched);
                  }
                },
              ),
            SizedBox(height: 8.h),
            if (state is AttendanceRecordsLoadingState && isFirstPage)
              Expanded(child: GlobalLoadingSection())
            else if (state is AttendanceRecordsFailedState && isFirstPage)
              Expanded(
                child: GlobalErrorSection(
                  message: state.message,
                  onRetry: onRetry,
                ),
              )
            else
              Expanded(
                child: PagedListView<int, AttendanceRecordModel>(
                  pagingController: pagingController,
                  padding: EdgeInsets.all(20.r),
                  builderDelegate:
                      PagedChildBuilderDelegate<AttendanceRecordModel>(
                    itemBuilder: (context, rec, index) =>
                        AttendanceRecordCard(
                      record: rec,
                      onShowAuditHistory: () => onShowAuditHistory(rec),
                    ),
                    firstPageProgressIndicatorBuilder: (_) =>
                        GlobalLoadingSection(),
                    firstPageErrorIndicatorBuilder: (_) =>
                        GlobalErrorSection(
                      message: pagingController.error
                          .toString()
                          .replaceFirst('Exception: ', ''),
                      onRetry: pagingController.retryLastFailedRequest,
                    ),
                    noItemsFoundIndicatorBuilder: (context) => SizedBox(
                      height: MediaQuery.of(context).size.height * 0.4,
                      child: const Center(
                        child: Text('هیچ سابقه حضور و غیابی یافت نشد.'),
                      ),
                    ),
                    newPageProgressIndicatorBuilder: (_) =>
                        GlobalPaginationLoadingSection(),
                    newPageErrorIndicatorBuilder: (_) =>
                        GlobalPaginationErrorSection(
                      message: pagingController.error
                          .toString()
                          .replaceFirst('Exception: ', ''),
                      onRetry: () {
                        final failedPageKey =
                            pagingController.nextPageKey ?? 1;
                        bloc.add(
                          GetAttendanceRecordsListEvent(
                            page: failedPageKey,
                            classroomId: classroomFilter,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
