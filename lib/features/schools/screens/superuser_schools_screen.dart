import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/core/widgets/global_loading_section.dart';
import 'package:school_flutter_frontend/features/schools/bloc/schools_bloc.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:toastification/toastification.dart';

import '../widgets/widgets.dart';

class SuperuserSchoolsScreen extends StatefulWidget {
  const SuperuserSchoolsScreen({super.key});

  @override
  State<SuperuserSchoolsScreen> createState() => _SuperuserSchoolsScreenState();
}

class _SuperuserSchoolsScreenState extends State<SuperuserSchoolsScreen> {
  List<SchoolModel> _schools = [];

  @override
  void initState() {
    super.initState();
    _loadSchools();
  }

  void _loadSchools() {
    BlocProvider.of<SchoolsBloc>(context).add(GetSuperuserSchoolsEvent());
  }

  void _showCreateSchoolDialog() {
    CreateSchoolBottomSheet.show(context);
  }

  void _showCreateAdminDialog(SchoolModel school) {
    CreateSchoolAdminBottomSheet.show(context, school: school);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = BlocProvider.of<SchoolsBloc>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_superuser_schools',
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        onPressed: _showCreateSchoolDialog,
        icon: const Icon(Icons.add_business_rounded),
        label: const Text('مدرسه جدید'),
      ),
      body: SafeArea(
        child: BlocConsumer<SchoolsBloc, SchoolsState>(
          buildWhen: (previous, current) =>
              current is SuperuserSchoolsLoadingState ||
              current is SuperuserSchoolsSuccessState ||
              current is SuperuserSchoolsFailedState,
          listener: (context, state) {
            if (state is SuperuserSchoolsSuccessState) {
              _schools = state.schools;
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مدیریت مدارس سامانه',
                            style: theme.textTheme.headlineMedium,
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'تعریف مدارس و ساخت کادر مدیریت هر مدرسه',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: _loadSchools,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: state is SuperuserSchoolsLoadingState
                      ? GlobalLoadingSection()
                      : state is SuperuserSchoolsFailedState
                          ? GlobalErrorSection(
                              message: state.message,
                              onRetry: _loadSchools,
                            )
                          : _schools.isEmpty
                              ? Center(
                                  child: Text(
                                    'هنوز مدرسه‌ای ثبت نشده است.',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: () async => _loadSchools(),
                                  child: ListView.separated(
                                    padding: EdgeInsets.fromLTRB(
                                      20.w,
                                      8.h,
                                      20.w,
                                      90.h,
                                    ),
                                    itemCount: _schools.length,
                                    separatorBuilder: (context, index) =>
                                        SizedBox(height: 12.h),
                                    itemBuilder: (context, index) {
                                      final school = _schools[index];
                                      return SuperuserSchoolCard(
                                        school: school,
                                        onToggleActive: (_) => bloc.add(
                                          ToggleSchoolActiveEvent(
                                            school: school,
                                          ),
                                        ),
                                        onAddAdmin: () =>
                                            _showCreateAdminDialog(school),
                                      );
                                    },
                                  ),
                                ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
