part of 'operations_bloc.dart';

@immutable
sealed class OperationsState {}

final class OperationsInitial extends OperationsState {}

// ! داده‌های پایه (کلاس‌ها، پایه‌ها و دانش‌آموزان)
class OperationsMetaDataLoadingState extends OperationsState {}

class OperationsMetaDataSuccessState extends OperationsState {
  final List<ClassroomModel> classrooms;
  final List<GradeModel> grades;
  final List<StudentModel> students;

  OperationsMetaDataSuccessState({
    required this.classrooms,
    required this.grades,
    required this.students,
  });
}

class OperationsMetaDataFailedState extends OperationsState {
  final String message;

  OperationsMetaDataFailedState({required this.message});
}

// ! برگه حضور و غیاب کلاسی
class AttendanceSheetLoadingState extends OperationsState {}

class AttendanceSheetSuccessState extends OperationsState {
  final AttendanceSheetModel sheet;

  AttendanceSheetSuccessState({required this.sheet});
}

class AttendanceSheetFailedState extends OperationsState {
  final String message;

  AttendanceSheetFailedState({required this.message});
}

// ! ثبت یک‌جای حضور و غیاب
class BulkSubmitAttendanceLoadingState extends OperationsState {}

class BulkSubmitAttendanceSuccessState extends OperationsState {
  final int createdCount;
  final int updatedCount;

  BulkSubmitAttendanceSuccessState({
    required this.createdCount,
    required this.updatedCount,
  });
}

class BulkSubmitAttendanceFailedState extends OperationsState {
  final String message;

  BulkSubmitAttendanceFailedState({required this.message});
}

// ! لیست سوابق حضور و غیاب
class AttendanceRecordsLoadingState extends OperationsState {}

class AttendanceRecordsSuccessState extends OperationsState {
  final PaginatedResponse<AttendanceRecordModel> recordsResponse;
  final int page;
  final int? classroomId;

  AttendanceRecordsSuccessState({
    required this.recordsResponse,
    required this.page,
    this.classroomId,
  });

  int? get nextPage => recordsResponse.next != null ? page + 1 : null;
  bool get hasPrevPage => recordsResponse.previous != null || page > 1;
}

class AttendanceRecordsFailedState extends OperationsState {
  final String message;

  AttendanceRecordsFailedState({required this.message});
}

// ! لیست پرونده انضباطی و تشویقی
class DisciplinaryRecordsLoadingState extends OperationsState {}

class DisciplinaryRecordsSuccessState extends OperationsState {
  final PaginatedResponse<DisciplinaryRecordModel> recordsResponse;
  final int page;
  final String? category;

  DisciplinaryRecordsSuccessState({
    required this.recordsResponse,
    required this.page,
    this.category,
  });

  int? get nextPage => recordsResponse.next != null ? page + 1 : null;
  bool get hasPrevPage => recordsResponse.previous != null || page > 1;
}

class DisciplinaryRecordsFailedState extends OperationsState {
  final String message;

  DisciplinaryRecordsFailedState({required this.message});
}

// ! ثبت یا ویرایش مورد انضباطی
class SaveDisciplinaryRecordLoadingState extends OperationsState {}

class SaveDisciplinaryRecordSuccessState extends OperationsState {
  final DisciplinaryRecordModel record;

  SaveDisciplinaryRecordSuccessState({required this.record});
}

class SaveDisciplinaryRecordFailedState extends OperationsState {
  final String message;

  SaveDisciplinaryRecordFailedState({required this.message});
}

// ! تاریخچه تغییرات (AuditLog)
class RecordAuditHistoryLoadingState extends OperationsState {}

class RecordAuditHistorySuccessState extends OperationsState {
  final List<AuditLogModel> logs;

  RecordAuditHistorySuccessState({required this.logs});
}

class RecordAuditHistoryFailedState extends OperationsState {
  final String message;

  RecordAuditHistoryFailedState({required this.message});
}

// ! اعلان‌ها و لاگ ارسال
class AnnouncementsLoadingState extends OperationsState {}

class AnnouncementsSuccessState extends OperationsState {
  final List<AnnouncementModel> announcements;
  final List<NotificationDeliveryModel> deliveries;

  AnnouncementsSuccessState({
    required this.announcements,
    required this.deliveries,
  });
}

class AnnouncementsFailedState extends OperationsState {
  final String message;

  AnnouncementsFailedState({required this.message});
}

class CreateAnnouncementLoadingState extends OperationsState {}

class CreateAnnouncementSuccessState extends OperationsState {
  final AnnouncementModel announcement;

  CreateAnnouncementSuccessState({required this.announcement});
}

class CreateAnnouncementFailedState extends OperationsState {
  final String message;

  CreateAnnouncementFailedState({required this.message});
}

// ! پنل اولیا
class ParentDashboardLoadingState extends OperationsState {}

class ParentDashboardSuccessState extends OperationsState {
  final List<StudentModel> children;
  final int? selectedChildId;
  final List<AttendanceRecordModel> attendances;
  final List<DisciplinaryRecordModel> disciplines;
  final List<AssessmentScoreModel> assessmentScores;

  ParentDashboardSuccessState({
    required this.children,
    required this.selectedChildId,
    required this.attendances,
    required this.disciplines,
    required this.assessmentScores,
  });
}

class ParentDashboardFailedState extends OperationsState {
  final String message;

  ParentDashboardFailedState({required this.message});
}

// ! خروجی اکسل انضباطی
class ExportDisciplineExcelLoadingState extends OperationsState {}

class ExportDisciplineExcelSuccessState extends OperationsState {
  final String filePath;

  ExportDisciplineExcelSuccessState({required this.filePath});
}

class ExportDisciplineExcelFailedState extends OperationsState {
  final String message;

  ExportDisciplineExcelFailedState({required this.message});
}

// ! ارزشیابی و نمرات
class AssessmentsListLoadingState extends OperationsState {}

class AssessmentsListSuccessState extends OperationsState {
  final PaginatedResponse<AssessmentModel> response;
  final int page;
  final int? classroomId;

  AssessmentsListSuccessState({
    required this.response,
    required this.page,
    this.classroomId,
  });

  int? get nextPage => response.next != null ? page + 1 : null;
  bool get hasPrevPage => response.previous != null || page > 1;
}

class AssessmentsListFailedState extends OperationsState {
  final String message;

  AssessmentsListFailedState({required this.message});
}

class SaveAssessmentLoadingState extends OperationsState {}

class SaveAssessmentSuccessState extends OperationsState {
  final AssessmentModel assessment;
  final bool isEdit;

  SaveAssessmentSuccessState({required this.assessment, required this.isEdit});
}

class SaveAssessmentFailedState extends OperationsState {
  final String message;

  SaveAssessmentFailedState({required this.message});
}

class DeleteAssessmentLoadingState extends OperationsState {}

class DeleteAssessmentSuccessState extends OperationsState {
  final int assessmentId;

  DeleteAssessmentSuccessState({required this.assessmentId});
}

class DeleteAssessmentFailedState extends OperationsState {
  final String message;

  DeleteAssessmentFailedState({required this.message});
}

class AssessmentSheetLoadingState extends OperationsState {}

class AssessmentSheetSuccessState extends OperationsState {
  final AssessmentSheetModel sheet;

  AssessmentSheetSuccessState({required this.sheet});
}

class AssessmentSheetFailedState extends OperationsState {
  final String message;

  AssessmentSheetFailedState({required this.message});
}

class BulkSubmitAssessmentScoresLoadingState extends OperationsState {}

class BulkSubmitAssessmentScoresSuccessState extends OperationsState {
  final int createdCount;
  final int updatedCount;
  final int deletedCount;
  final bool isPublishedToParents;
  final int notifiedParentsCount;

  BulkSubmitAssessmentScoresSuccessState({
    required this.createdCount,
    required this.updatedCount,
    required this.deletedCount,
    required this.isPublishedToParents,
    required this.notifiedParentsCount,
  });
}

class BulkSubmitAssessmentScoresFailedState extends OperationsState {
  final String message;

  BulkSubmitAssessmentScoresFailedState({required this.message});
}

class PublishAssessmentLoadingState extends OperationsState {}

class PublishAssessmentSuccessState extends OperationsState {
  final AssessmentModel assessment;
  final int notifiedParentsCount;

  PublishAssessmentSuccessState({
    required this.assessment,
    required this.notifiedParentsCount,
  });
}

class PublishAssessmentFailedState extends OperationsState {
  final String message;

  PublishAssessmentFailedState({required this.message});
}

class ExportAssessmentExcelLoadingState extends OperationsState {}

class ExportAssessmentExcelSuccessState extends OperationsState {
  final String filePath;

  ExportAssessmentExcelSuccessState({required this.filePath});
}

class ExportAssessmentExcelFailedState extends OperationsState {
  final String message;

  ExportAssessmentExcelFailedState({required this.message});
}
