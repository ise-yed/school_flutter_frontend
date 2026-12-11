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

import '../models/student_models.dart';
import 'parent_link_card.dart';

class ParentLinksTab extends StatefulWidget {
  final PagingController<int, ParentStudentLinkModel> pagingController;
  final TextEditingController searchController;
  final String textFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClear;
  final ValueChanged<bool?> onVerifiedFilterSelected;
  final VoidCallback onAssignParent;
  final ValueChanged<ParentStudentLinkModel> onChangePhone;
  final ValueChanged<ParentStudentLinkModel> onVerify;
  final ValueChanged<ParentStudentLinkModel> onUnverify;

  const ParentLinksTab({
    super.key,
    required this.pagingController,
    required this.searchController,
    required this.textFilter,
    required this.onSearchChanged,
    required this.onSearchClear,
    required this.onVerifiedFilterSelected,
    required this.onAssignParent,
    required this.onChangePhone,
    required this.onVerify,
    required this.onUnverify,
  });

  @override
  State<ParentLinksTab> createState() => _ParentLinksTabState();
}

class _ParentLinksTabState extends State<ParentLinksTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _matchesTextFilter(ParentStudentLinkModel link) {
    final q = widget.textFilter.trim();
    if (q.isEmpty) return true;
    return link.studentFullName.contains(q) ||
        link.studentNationalCode.contains(q) ||
        link.parentPhone.contains(q) ||
        link.fatherName.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_assign_parent',
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        onPressed: widget.onAssignParent,
        icon: const Icon(Icons.add_link_rounded),
        label: const Text('اتصال دستی ولی'),
      ),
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
          CategoriesListFilter(
            categories: const ['همه اولیا', 'در انتظار تأیید', 'تأییدشده'],
            onCategorySelected: (val) {
              if (val == 'همه اولیا') widget.onVerifiedFilterSelected(null);
              if (val == 'در انتظار تأیید') {
                widget.onVerifiedFilterSelected(false);
              }
              if (val == 'تأییدشده') widget.onVerifiedFilterSelected(true);
            },
          ),
          SizedBox(height: 8.h),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => widget.pagingController.refresh(),
              child: PagedListView<int, ParentStudentLinkModel>(
                pagingController: widget.pagingController,
                padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 88.h),
                builderDelegate:
                    PagedChildBuilderDelegate<ParentStudentLinkModel>(
                      itemBuilder: (context, link, index) {
                        if (!_matchesTextFilter(link)) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: ParentLinkCard(
                            link: link,
                            onChangePhone: () => widget.onChangePhone(link),
                            onVerify: () => widget.onVerify(link),
                            onUnverify: () => widget.onUnverify(link),
                          ),
                        );
                      },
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
                        child: const Center(
                          child: Text('هیچ رکورد اتصال ولی یافت نشد.'),
                        ),
                      ),
                      newPageProgressIndicatorBuilder: (_) =>
                          const GlobalPaginationLoadingSection(),
                      newPageErrorIndicatorBuilder: (_) =>
                          GlobalPaginationErrorSection(
                            message: widget.pagingController.error
                                .toString()
                                .replaceFirst('Exception: ', ''),
                            onRetry:
                                widget.pagingController.retryLastFailedRequest,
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
