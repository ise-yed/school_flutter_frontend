import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/categories_list_filter.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_error.dart';
import 'package:school_flutter_frontend/core/widgets/pagination_indicator.dart';

import '../bloc/operations_bloc.dart';
import '../models/operations_models.dart';
import 'discipline_record_card.dart';

class DisciplineTab extends StatelessWidget {
  final PagingController<int, DisciplinaryRecordModel> pagingController;
  final String? categoryFilter;
  final ValueChanged<String?> onCategoryFilterChanged;
  final VoidCallback onRetry;
  final VoidCallback onAddNew;
  final void Function(DisciplinaryRecordModel item) onShowAuditHistory;
  final void Function(DisciplinaryRecordModel item) onEdit;

  const DisciplineTab({
    super.key,
    required this.pagingController,
    required this.categoryFilter,
    required this.onCategoryFilterChanged,
    required this.onRetry,
    required this.onAddNew,
    required this.onShowAuditHistory,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<OperationsBloc>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_discipline',
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        onPressed: onAddNew,
        icon: const Icon(Icons.note_add_rounded),
        label: const Text('ثبت مورد جدید'),
      ),
      body: BlocConsumer<OperationsBloc, OperationsState>(
        buildWhen: (previous, current) =>
            current is DisciplinaryRecordsLoadingState ||
            current is DisciplinaryRecordsSuccessState ||
            current is DisciplinaryRecordsFailedState,
        listener: (context, state) {
          if (state is DisciplinaryRecordsSuccessState) {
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
          } else if (state is DisciplinaryRecordsFailedState) {
            pagingController.error = state.message;
          }
        },
        builder: (context, state) {
          final isFirstPage = pagingController.itemList == null ||
              pagingController.itemList!.isEmpty;

          return Column(
            children: [
              SizedBox(height: 10.h),
              CategoriesListFilter(
                categories: [
                  'همه دسته‌ها',
                  ...DisciplineCategory.labelsFa.values,
                ],
                onCategorySelected: (selectedLabel) {
                  if (selectedLabel == 'همه دسته‌ها') {
                    onCategoryFilterChanged(null);
                  } else {
                    final matched = DisciplineCategory.labelsFa.entries
                        .where((e) => e.value == selectedLabel)
                        .map((e) => e.key)
                        .firstOrNull;
                    onCategoryFilterChanged(matched);
                  }
                },
              ),
              SizedBox(height: 8.h),
              if (state is DisciplinaryRecordsLoadingState && isFirstPage)
                Expanded(child: GlobalLoadingSection())
              else if (state is DisciplinaryRecordsFailedState && isFirstPage)
                Expanded(
                  child: GlobalErrorSection(
                    message: state.message,
                    onRetry: onRetry,
                  ),
                )
              else
                Expanded(
                  child: PagedListView<int, DisciplinaryRecordModel>(
                    pagingController: pagingController,
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 88.h),
                    builderDelegate:
                        PagedChildBuilderDelegate<DisciplinaryRecordModel>(
                      itemBuilder: (context, item, index) =>
                          DisciplineRecordCard(
                        item: item,
                        onShowAuditHistory: () => onShowAuditHistory(item),
                        onEdit: () => onEdit(item),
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
                          child: Text(
                            'هیچ مورد انضباطی یا تشویقی ثبت نشده است.',
                          ),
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
                            GetDisciplinaryRecordsListEvent(
                              page: failedPageKey,
                              category: categoryFilter,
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
      ),
    );
  }
}
