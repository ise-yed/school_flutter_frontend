part of 'operations_bloc.dart';

@immutable
sealed class OperationsEvent {}

// ! داده‌های اولیه (کلاس‌ها، پایه‌ها و دانش‌آموزان)
class GetOperationsMetaDataEvent extends OperationsEvent {
  GetOperationsMetaDataEvent();
}

// ! برگه حضور و غیاب کلاسی و ثبت یک‌جا
class GetAttendanceSheetEvent extends OperationsEvent {
  final int classroomId;
  final String date;
  final int sessionNumber;

  GetAttendanceSheetEvent({
    required this.classroomId,
    required this.date,
    required this.sessionNumber,
  });
}

class BulkSubmitAttendanceEvent extends OperationsEvent {
  final int classroomId;
  final String date;
  final int sessionNumber;
  final bool defaultPresentForOthers;
  final List<Map<String, dynamic>> records;

  BulkSubmitAttendanceEvent({
    required this.classroomId,
    required this.date,
    required this.sessionNumber,
    this.defaultPresentForOthers = true,
    required this.records,
  });
}

// ! سوابق حضور و غیاب
class GetAttendanceRecordsListEvent extends OperationsEvent {
  final int page;
  final int? classroomId;
  final int? studentId;
  final int? sessionNumber;
  final String? status;
  final String? date;

  GetAttendanceRecordsListEvent({
    required this.page,
    this.classroomId,
    this.studentId,
    this.sessionNumber,
    this.status,
    this.date,
  });
}

// ! پرونده انضباطی و تشویقی
class GetDisciplinaryRecordsListEvent extends OperationsEvent {
  final int page;
  final int? classroomId;
  final int? studentId;
  final String? category;
  final String? date;

  GetDisciplinaryRecordsListEvent({
    required this.page,
    this.classroomId,
    this.studentId,
    this.category,
    this.date,
  });
}

class SaveDisciplinaryRecordEvent extends OperationsEvent {
  final int? existingId;
  final int studentId;
  final int? classroomId;
  final String date;
  final String category;
  final String description;
  final int scoreImpact;

  SaveDisciplinaryRecordEvent({
    this.existingId,
    required this.studentId,
    this.classroomId,
    required this.date,
    required this.category,
    required this.description,
    this.scoreImpact = 0,
  });
}

// ! تاریخچه تغییرات رکورد (AuditLog)
class GetRecordAuditHistoryEvent extends OperationsEvent {
  final int recordId;
  final bool isAttendance;

  GetRecordAuditHistoryEvent({
    required this.recordId,
    required this.isAttendance,
  });
}

// ! اعلان‌ها و گزارش تحویل
class GetAnnouncementsAndDeliveriesEvent extends OperationsEvent {
  final int page;

  GetAnnouncementsAndDeliveriesEvent({this.page = 1});
}

class CreateAnnouncementEvent extends OperationsEvent {
  final String title;
  final String body;
  final String targetType;
  final int? targetGradeId;
  final int? targetClassroomId;
  final List<String> channels;

  CreateAnnouncementEvent({
    required this.title,
    required this.body,
    required this.targetType,
    this.targetGradeId,
    this.targetClassroomId,
    required this.channels,
  });
}

// ! پنل اولیا
class GetParentDashboardDataEvent extends OperationsEvent {
  final int? childId;
  final bool forceRefresh;

  GetParentDashboardDataEvent({this.childId, this.forceRefresh = false});
}

class ResetOperationsBlocEvent extends OperationsEvent {}
