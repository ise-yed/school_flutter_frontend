import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/navigator.dart';
import 'package:school_flutter_frontend/features/auth/models/user_model.dart';
import 'package:school_flutter_frontend/features/auth/screens/login.dart';
import 'package:school_flutter_frontend/features/operations/screens/attendance_and_discipline_screen.dart';
import 'package:school_flutter_frontend/features/operations/screens/parent_dashboard_screen.dart';
import 'package:school_flutter_frontend/features/profile/screens/profile_screen.dart';
import 'package:school_flutter_frontend/features/schools/screens/school_structure_screen.dart';
import 'package:school_flutter_frontend/features/schools/screens/superuser_schools_screen.dart';
import 'package:school_flutter_frontend/features/students/screens/admin_students_hub_screen.dart';
import 'package:school_flutter_frontend/features/update/update_checker.dart';
import 'package:school_flutter_frontend/core/utils/session_reset.dart';

ValueNotifier<int> currentIndex = ValueNotifier<int>(0);

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  @override
  void initState() {
    super.initState();
    currentIndex.value = 0;
    isLogin.addListener(_onAuthStatusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        checkAndShowUpdateDialog(context);
      }
    });
  }

  @override
  void dispose() {
    isLogin.removeListener(_onAuthStatusChanged);
    super.dispose();
  }

  void _onAuthStatusChanged() {
    if (!isLogin.value && mounted) {
      resetAllSessionState(context);
      goScreen(
        context: context,
        screen: const LoginScreen(),
        closeAllScreen: true,
      );
    }
  }

  List<_RoleNavTab> _buildRoleTabs(BuildContext context) {
    final role = currentUserModel.role ?? '';
    final isEn = context.locale.languageCode == 'en';

    switch (role) {
      case UserRole.superuser:
        return [
          _RoleNavTab(
            label: isEn ? 'Schools' : 'مدارس',
            icon: Icons.domain_rounded,
            page: const SuperuserSchoolsScreen(
              key: ValueKey('superuser_schools_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Profile' : 'حساب کاربری',
            icon: Icons.person_rounded,
            page: const ProfileScreen(
              key: ValueKey('superuser_profile_screen'),
            ),
          ),
        ];

      case UserRole.schoolAdmin:
        return [
          _RoleNavTab(
            label: isEn ? 'Structure' : 'ساختار و کادر',
            icon: Icons.account_tree_rounded,
            page: const SchoolStructureScreen(
              key: ValueKey('admin_school_structure_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Students' : 'دانش‌آموزان و اکسل',
            icon: Icons.groups_rounded,
            page: const AdminStudentsHubScreen(
              key: ValueKey('admin_students_hub_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Operations' : 'حضور، انضباط و اعلان',
            icon: Icons.fact_check_rounded,
            page: const AttendanceAndDisciplineScreen(
              key: ValueKey('admin_attendance_discipline_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Profile' : 'حساب کاربری',
            icon: Icons.person_rounded,
            page: const ProfileScreen(key: ValueKey('admin_profile_screen')),
          ),
        ];

      case UserRole.teacher:
        return [
          _RoleNavTab(
            label: isEn ? 'My Classes' : 'کلاس‌های من',
            icon: Icons.class_rounded,
            page: const SchoolStructureScreen(
              key: ValueKey('teacher_school_structure_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Attendance' : 'حضور و انضباط',
            icon: Icons.how_to_reg_rounded,
            page: const AttendanceAndDisciplineScreen(
              key: ValueKey('teacher_attendance_discipline_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Students' : 'جستجوی دانش‌آموز',
            icon: Icons.person_search_rounded,
            page: const AdminStudentsHubScreen(
              key: ValueKey('teacher_students_hub_screen'),
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Profile' : 'حساب کاربری',
            icon: Icons.person_rounded,
            page: const ProfileScreen(key: ValueKey('teacher_profile_screen')),
          ),
        ];

      case UserRole.parent:
      default:
        return [
          _RoleNavTab(
            label: isEn ? 'Overview' : 'فرزندان',
            icon: Icons.child_care_rounded,
            page: const ParentDashboardScreen(
              key: ValueKey('parent_overview_screen'),
              initialSection: 0,
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Scores' : 'نمرات',
            icon: Icons.grading_rounded,
            page: const ParentDashboardScreen(
              key: ValueKey('parent_assessments_screen'),
              initialSection: 3,
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Attendance' : 'حضور',
            icon: Icons.event_available_rounded,
            page: const ParentDashboardScreen(
              key: ValueKey('parent_attendance_screen'),
              initialSection: 1,
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Discipline' : 'انضباط',
            icon: Icons.assignment_rounded,
            page: const ParentDashboardScreen(
              key: ValueKey('parent_discipline_screen'),
              initialSection: 2,
            ),
          ),
          _RoleNavTab(
            label: isEn ? 'Profile' : 'حساب',
            icon: Icons.person_rounded,
            page: const ProfileScreen(key: ValueKey('parent_profile_screen')),
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _buildRoleTabs(context);

    return ValueListenableBuilder<int>(
      valueListenable: currentIndex,
      builder: (context, idx, _) {
        final safeIndex = idx < tabs.length ? idx : 0;

        return Scaffold(
          body: IndexedStack(
            index: safeIndex,
            children: tabs.map((t) => t.page).toList(),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: safeIndex,
            onTap: (newIndex) => currentIndex.value = newIndex,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary500,
            unselectedItemColor: Theme.of(context).colorScheme.onSecondary,
            backgroundColor: Theme.of(context).colorScheme.surface,
            selectedLabelStyle: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w500,
            ),
            items: tabs
                .map(
                  (t) => BottomNavigationBarItem(
                    icon: Icon(t.icon),
                    label: t.label,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}

class _RoleNavTab {
  final String label;
  final IconData icon;
  final Widget page;

  const _RoleNavTab({
    required this.label,
    required this.icon,
    required this.page,
  });
}
