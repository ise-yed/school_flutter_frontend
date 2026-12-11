part of 'schools_bloc.dart';

@immutable
sealed class SchoolsState {}

final class SchoolsInitial extends SchoolsState {}

// -------------------- Superuser Schools States --------------------
class SuperuserSchoolsLoadingState extends SchoolsState {}

class SuperuserSchoolsSuccessState extends SchoolsState {
  final List<SchoolModel> schools;

  SuperuserSchoolsSuccessState({required this.schools});
}

class SuperuserSchoolsFailedState extends SchoolsState {
  final String message;

  SuperuserSchoolsFailedState({required this.message});
}

// -------------------- School Structure States --------------------
class SchoolStructureLoadingState extends SchoolsState {}

class SchoolStructureSuccessState extends SchoolsState {
  final List<AcademicYearModel> years;
  final List<GradeModel> grades;
  final List<ClassroomModel> classrooms;
  final List<TeacherAssignmentModel> assignments;
  final List<StaffMemberModel> staff;

  SchoolStructureSuccessState({
    required this.years,
    required this.grades,
    required this.classrooms,
    required this.assignments,
    required this.staff,
  });
}

class SchoolStructureFailedState extends SchoolsState {
  final String message;

  SchoolStructureFailedState({required this.message});
}

// -------------------- Mutation / Action States --------------------
class SchoolsActionLoadingState extends SchoolsState {}

class SchoolsActionSuccessState extends SchoolsState {
  final String message;

  SchoolsActionSuccessState({required this.message});
}

class SchoolsActionFailedState extends SchoolsState {
  final String message;

  SchoolsActionFailedState({required this.message});
}
