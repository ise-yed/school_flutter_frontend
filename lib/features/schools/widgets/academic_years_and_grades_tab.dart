import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/school_models.dart';
import 'academic_year_card.dart';

class AcademicYearsAndGradesTab extends StatelessWidget {
  final List<AcademicYearModel> years;
  final List<GradeModel> grades;
  final VoidCallback onAddAcademicYear;
  final ValueChanged<AcademicYearModel> onSetCurrentAcademicYear;
  final ValueChanged<AcademicYearModel> onDeleteAcademicYear;
  final VoidCallback onAddGrade;
  final ValueChanged<GradeModel> onDeleteGrade;

  const AcademicYearsAndGradesTab({
    super.key,
    required this.years,
    required this.grades,
    required this.onAddAcademicYear,
    required this.onSetCurrentAcademicYear,
    required this.onDeleteAcademicYear,
    required this.onAddGrade,
    required this.onDeleteGrade,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: EdgeInsets.all(20.r),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('سال‌های تحصیلی', style: theme.textTheme.headlineMedium),
            TextButton.icon(
              onPressed: onAddAcademicYear,
              icon: const Icon(Icons.add_rounded),
              label: const Text('سال جدید'),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        ...years.map(
          (y) => AcademicYearCard(
            academicYear: y,
            onSetCurrent: () => onSetCurrentAcademicYear(y),
            onDelete: () => onDeleteAcademicYear(y),
          ),
        ),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('پایه‌های تحصیلی', style: theme.textTheme.headlineMedium),
            TextButton.icon(
              onPressed: onAddGrade,
              icon: const Icon(Icons.add_rounded),
              label: const Text('پایه جدید'),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: grades
              .map(
                (g) => Chip(
                  label: Text('${g.title} (ترتیب ${g.levelOrder})'),
                  backgroundColor: theme.colorScheme.surfaceBright,
                  onDeleted: () => onDeleteGrade(g),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
