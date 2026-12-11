part of 'schools_bloc.dart';

@immutable
sealed class SchoolsEvent {}

// -------------------- مدیریت مدارس (SUPERUSER) --------------------
class GetSuperuserSchoolsEvent extends SchoolsEvent {
  final int page;

  GetSuperuserSchoolsEvent({this.page = 1});
}

class CreateSchoolEvent extends SchoolsEvent {
  final String name;
  final String code;

  CreateSchoolEvent({required this.name, required this.code});
}

class ToggleSchoolActiveEvent extends SchoolsEvent {
  final SchoolModel school;

  ToggleSchoolActiveEvent({required this.school});
}

class CreateSchoolAdminEvent extends SchoolsEvent {
  final int schoolId;
  final String username;
  final String password;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;

  CreateSchoolAdminEvent({
    required this.schoolId,
    required this.username,
    required this.password,
    this.firstName,
    this.lastName,
    this.phoneNumber,
  });
}

// -------------------- ساختار آموزشی و کادر مدرسه (SCHOOL_ADMIN / TEACHER) --------------------
class GetSchoolStructureDataEvent extends SchoolsEvent {
  final bool isAdmin;

  GetSchoolStructureDataEvent({required this.isAdmin});
}

class CreateClassroomEvent extends SchoolsEvent {
  final int academicYearId;
  final int gradeId;
  final String name;
  final bool isAdmin;

  CreateClassroomEvent({
    required this.academicYearId,
    required this.gradeId,
    required this.name,
    required this.isAdmin,
  });
}

class UpdateClassroomEvent extends SchoolsEvent {
  final int classroomId;
  final int academicYearId;
  final int gradeId;
  final String name;
  final bool isAdmin;

  UpdateClassroomEvent({
    required this.classroomId,
    required this.academicYearId,
    required this.gradeId,
    required this.name,
    required this.isAdmin,
  });
}

class DeactivateClassroomEvent extends SchoolsEvent {
  final int classroomId;
  final String classroomName;
  final bool isAdmin;

  DeactivateClassroomEvent({
    required this.classroomId,
    required this.classroomName,
    required this.isAdmin,
  });
}

class CreateTeacherAssignmentEvent extends SchoolsEvent {
  final int teacherId;
  final int classroomId;
  final String subjectName;
  final int? dayOfWeek;
  final int sessionNumber;
  final bool isAdmin;

  CreateTeacherAssignmentEvent({
    required this.teacherId,
    required this.classroomId,
    required this.subjectName,
    this.dayOfWeek,
    required this.sessionNumber,
    required this.isAdmin,
  });
}

class DeleteTeacherAssignmentEvent extends SchoolsEvent {
  final int assignmentId;
  final bool isAdmin;

  DeleteTeacherAssignmentEvent({
    required this.assignmentId,
    required this.isAdmin,
  });
}

class CreateAcademicYearEvent extends SchoolsEvent {
  final String title;
  final String startDate;
  final String endDate;
  final bool isCurrent;
  final bool isAdmin;

  CreateAcademicYearEvent({
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.isCurrent,
    required this.isAdmin,
  });
}

class SetCurrentAcademicYearEvent extends SchoolsEvent {
  final int yearId;
  final bool isAdmin;

  SetCurrentAcademicYearEvent({required this.yearId, required this.isAdmin});
}

class DeleteAcademicYearEvent extends SchoolsEvent {
  final int yearId;
  final bool isAdmin;

  DeleteAcademicYearEvent({required this.yearId, required this.isAdmin});
}

class CreateGradeEvent extends SchoolsEvent {
  final String title;
  final int levelOrder;
  final bool isAdmin;

  CreateGradeEvent({
    required this.title,
    required this.levelOrder,
    required this.isAdmin,
  });
}

class DeleteGradeEvent extends SchoolsEvent {
  final int gradeId;
  final bool isAdmin;

  DeleteGradeEvent({required this.gradeId, required this.isAdmin});
}

class SaveStaffMemberEvent extends SchoolsEvent {
  final int? existingId;
  final String username;
  final String? password;
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final String role;
  final bool isActive;
  final bool isAdmin;

  SaveStaffMemberEvent({
    this.existingId,
    required this.username,
    this.password,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    required this.role,
    this.isActive = true,
    required this.isAdmin,
  });
}

class DeleteStaffMemberEvent extends SchoolsEvent {
  final int staffId;
  final String fullName;
  final bool isAdmin;

  DeleteStaffMemberEvent({
    required this.staffId,
    required this.fullName,
    required this.isAdmin,
  });
}

class ResetSchoolsBlocEvent extends SchoolsEvent {}
