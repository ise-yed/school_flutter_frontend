import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';
import 'classroom_card.dart';

class ClassroomsTab extends StatelessWidget {
  final List<ClassroomModel> classrooms;
  final bool isAdmin;
  final VoidCallback onAddClassroom;
  final ValueChanged<ClassroomModel> onEditClassroom;
  final ValueChanged<ClassroomModel> onDeleteClassroom;

  const ClassroomsTab({
    super.key,
    required this.classrooms,
    required this.isAdmin,
    required this.onAddClassroom,
    required this.onEditClassroom,
    required this.onDeleteClassroom,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_classrooms',
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              onPressed: onAddClassroom,
              icon: const Icon(Icons.add_rounded),
              label: const Text('کلاس جدید'),
            )
          : null,
      body: classrooms.isEmpty
          ? const Center(child: Text('هیچ کلاس فعالی یافت نشد.'))
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 88.h),
              itemCount: classrooms.length,
              separatorBuilder: (context, index) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                final c = classrooms[index];
                return ClassroomCard(
                  classroom: c,
                  isAdmin: isAdmin,
                  onEdit: () => onEditClassroom(c),
                  onDelete: () => onDeleteClassroom(c),
                );
              },
            ),
    );
  }
}
