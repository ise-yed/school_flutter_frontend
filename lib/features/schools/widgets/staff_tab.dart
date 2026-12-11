import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import '../models/school_models.dart';
import 'staff_card.dart';

class StaffTab extends StatelessWidget {
  final List<StaffMemberModel> staff;
  final String? currentUserId;
  final VoidCallback onAddStaff;
  final ValueChanged<StaffMemberModel> onEditStaff;
  final ValueChanged<StaffMemberModel> onDeleteStaff;

  const StaffTab({
    super.key,
    required this.staff,
    required this.currentUserId,
    required this.onAddStaff,
    required this.onEditStaff,
    required this.onDeleteStaff,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_staff',
        backgroundColor: AppColors.primary500,
        foregroundColor: Colors.white,
        onPressed: onAddStaff,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('کاربر جدید'),
      ),
      body: staff.isEmpty
          ? const Center(child: Text('هیچ کادری ثبت نشده است.'))
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 88.h),
              itemCount: staff.length,
              separatorBuilder: (context, index) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                final s = staff[index];
                final isSelf = currentUserId == s.id.toString();

                return StaffCard(
                  staff: s,
                  isSelf: isSelf,
                  onEdit: () => onEditStaff(s),
                  onDelete: isSelf ? null : () => onDeleteStaff(s),
                );
              },
            ),
    );
  }
}
