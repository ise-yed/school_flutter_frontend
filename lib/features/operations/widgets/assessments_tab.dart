import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/categories_list_filter.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_error.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_indicator.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:toastification/toastification.dart';

import '../bloc/operations_bloc.dart';
import '../models/assessment_models.dart';
import 'assessment_card.dart';

class AssessmentsTab extends StatelessWidget {
  final List<ClassroomModel> classrooms;
  final int? classroomFilter;
  final PagingController<int, AssessmentModel> pagingController;
  final ValueChanged<int?> onClassroomFilterChanged;
  final VoidCallback onRetry;
  final VoidCallback onAddNew;
  final ValueChanged<AssessmentModel> onOpenSheet;
  final ValueChanged<AssessmentModel> onEdit;
  final ValueChanged<AssessmentModel> onDelete;
  final ValueChanged<AssessmentModel> onExportExcel;
  final ValueChanged<AssessmentModel> onShowHistory;

  const AssessmentsTab({
    super.key,
    required this.classrooms,
    required this.classroomFilter,
    required this.pagingController,
    required this.onClassroomFilterChanged,
    required this.onRetry,
    required this.onAddNew,
    required this.onOpenSheet,
    required this.onEdit,
    required this.onDelete,
    required this.onExportExcel,
    required this.onShowHistory,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<OperationsBloc>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_assessments',
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        onPressed: onAddNew,
        icon: const Icon(Icons.assignment_add),
        label: const Text('ارزشیابی جدید'),
      ),
      body: BlocConsumer<OperationsBloc, OperationsState>(
        listenWhen: (previous, current) =>
            current is AssessmentsListSuccessState ||
            current is AssessmentsListFailedState ||
            current is DeleteAssessmentSuccessState ||
            current is DeleteAssessmentFailedState ||
            current is ExportAssessmentExcelSuccessState ||
            current is ExportAssessmentExcelFailedState,
        listener: (context, state) {
          if (state is AssessmentsListSuccessState) {
            if (state.classroomId != classroomFilter) return;
            final newItems = state.response.results;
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
          } else if (state is AssessmentsListFailedState) {
            pagingController.error = state.message;
          } else if (state is DeleteAssessmentSuccessState) {
            showCustomSnackBar(
              context: context,
              title: 'حذف شد',
              content: 'ارزشیابی با موفقیت حذف شد.',
              status: ToastificationType.success,
            );
            onRetry();
          } else if (state is DeleteAssessmentFailedState) {
            showCustomSnackBar(
              context: context,
              title: 'خطا در حذف',
              content: state.message,
              status: ToastificationType.error,
            );
          } else if (state is ExportAssessmentExcelSuccessState) {
            showCustomSnackBar(
              context: context,
              title: 'خروجی اکسل آماده شد',
              content: 'فایل ریزنمرات ارزشیابی ذخیره و باز شد.',
              status: ToastificationType.success,
            );
          } else if (state is ExportAssessmentExcelFailedState) {
            showCustomSnackBar(
              context: context,
              title: 'خطا در خروجی اکسل',
              content: state.message,
              status: ToastificationType.error,
            );
          }
        },
        buildWhen: (previous, current) =>
            current is AssessmentsListLoadingState ||
            current is AssessmentsListSuccessState ||
            current is AssessmentsListFailedState,
        builder: (context, state) {
          final isFirstPage =
              pagingController.itemList == null ||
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
              if (state is AssessmentsListLoadingState && isFirstPage)
                Expanded(child: GlobalLoadingSection())
              else if (state is AssessmentsListFailedState && isFirstPage)
                Expanded(
                  child: GlobalErrorSection(
                    message: state.message,
                    onRetry: onRetry,
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => onRetry(),
                    child: PagedListView<int, AssessmentModel>(
                      pagingController: pagingController,
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 88.h),
                      builderDelegate:
                          PagedChildBuilderDelegate<AssessmentModel>(
                            itemBuilder: (context, item, index) =>
                                AssessmentCard(
                                  item: item,
                                  onTap: () => onOpenSheet(item),
                                  onExportExcel: () => onExportExcel(item),
                                  onShowHistory: () => onShowHistory(item),
                                  onEdit: () => onEdit(item),
                                  onDelete: () => onDelete(item),
                                ),
                            firstPageProgressIndicatorBuilder: (_) =>
                                GlobalLoadingSection(),
                            firstPageErrorIndicatorBuilder: (_) =>
                                GlobalErrorSection(
                                  message: pagingController.error
                                      .toString()
                                      .replaceFirst('Exception: ', ''),
                                  onRetry:
                                      pagingController.retryLastFailedRequest,
                                ),
                            noItemsFoundIndicatorBuilder: (context) => SizedBox(
                              height: MediaQuery.of(context).size.height * 0.4,
                              child: const Center(
                                child: Text(
                                  'هنوز ارزشیابی یا امتحانی ثبت نشده است.',
                                ),
                              ),
                            ),
                            newPageProgressIndicatorBuilder: (_) =>
                                const GlobalPaginationLoadingSection(),
                            newPageErrorIndicatorBuilder: (_) =>
                                GlobalPaginationErrorSection(
                                  message: pagingController.error
                                      .toString()
                                      .replaceFirst('Exception: ', ''),
                                  onRetry: () {
                                    final failedPageKey =
                                        pagingController.nextPageKey ?? 1;
                                    bloc.add(
                                      GetAssessmentsListEvent(
                                        page: failedPageKey,
                                        classroomId: classroomFilter,
                                      ),
                                    );
                                  },
                                ),
                          ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
