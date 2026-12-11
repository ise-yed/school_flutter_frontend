import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';
import 'assignment_card.dart';

class AssignmentsTab extends StatelessWidget {
  final List<TeacherAssignmentModel> assignments;
  final bool isAdmin;
  final VoidCallback onAddAssignment;
  final ValueChanged<TeacherAssignmentModel> onDeleteAssignment;

  const AssignmentsTab({
    super.key,
    required this.assignments,
    required this.isAdmin,
    required this.onAddAssignment,
    required this.onDeleteAssignment,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_assignments',
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              onPressed: onAddAssignment,
              icon: const Icon(Icons.schedule_rounded),
              label: const Text('تخصیص زنگ جدید'),
            )
          : null,
      body: assignments.isEmpty
          ? const Center(child: Text('هیچ برنامه کلاسی ثبت نشده است.'))
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 88.h),
              itemCount: assignments.length,
              separatorBuilder: (context, index) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                final a = assignments[index];
                return AssignmentCard(
                  assignment: a,
                  isAdmin: isAdmin,
                  onDelete: () => onDeleteAssignment(a),
                );
              },
            ),
    );
  }
}
