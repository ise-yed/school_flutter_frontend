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

  ParentDashboardSuccessState({
    required this.children,
    required this.selectedChildId,
    required this.attendances,
    required this.disciplines,
  });
}

class ParentDashboardFailedState extends OperationsState {
  final String message;

  ParentDashboardFailedState({required this.message});
}
