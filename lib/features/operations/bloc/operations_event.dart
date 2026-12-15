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

class ExportDisciplineExcelEvent extends OperationsEvent {
  final int? classroomId;
  final int? studentId;
  final String? category;
  final String? dateFrom;
  final String? dateTo;

  ExportDisciplineExcelEvent({
    this.classroomId,
    this.studentId,
    this.category,
    this.dateFrom,
    this.dateTo,
  });
}

class GetRecordAuditHistoryEvent extends OperationsEvent {
  final int recordId;
  final bool isAttendance;
  final bool isAssessment;

  GetRecordAuditHistoryEvent({
    required this.recordId,
    required this.isAttendance,
    this.isAssessment = false,
  });
}

// ! ارزشیابی و نمرات
class GetAssessmentsListEvent extends OperationsEvent {
  final int page;
  final int? classroomId;
  final String? assessmentType;
  final bool? isPublishedToParents;

  GetAssessmentsListEvent({
    required this.page,
    this.classroomId,
    this.assessmentType,
    this.isPublishedToParents,
  });
}

class SaveAssessmentEvent extends OperationsEvent {
  final int? existingId;
  final int classroomId;
  final String subjectName;
  final String title;
  final String assessmentType;
  final String date;
  final String gradingType;
  final double maxScore;
  final String description;
  final bool isPublishedToParents;

  SaveAssessmentEvent({
    this.existingId,
    required this.classroomId,
    required this.subjectName,
    required this.title,
    required this.assessmentType,
    required this.date,
    required this.gradingType,
    this.maxScore = 20.0,
    this.description = '',
    this.isPublishedToParents = false,
  });
}

class DeleteAssessmentEvent extends OperationsEvent {
  final int assessmentId;

  DeleteAssessmentEvent({required this.assessmentId});
}

class GetAssessmentSheetEvent extends OperationsEvent {
  final int assessmentId;

  GetAssessmentSheetEvent({required this.assessmentId});
}

class BulkSubmitAssessmentScoresEvent extends OperationsEvent {
  final int assessmentId;
  final List<Map<String, dynamic>> scores;
  final bool? isPublishedToParents;
  final bool notifyParents;
  final List<String>? channels;

  BulkSubmitAssessmentScoresEvent({
    required this.assessmentId,
    required this.scores,
    this.isPublishedToParents,
    this.notifyParents = false,
    this.channels,
  });
}

class PublishAssessmentEvent extends OperationsEvent {
  final int assessmentId;
  final bool isPublishedToParents;
  final bool notifyParents;
  final List<String>? channels;

  PublishAssessmentEvent({
    required this.assessmentId,
    required this.isPublishedToParents,
    this.notifyParents = false,
    this.channels,
  });
}

class ExportAssessmentExcelEvent extends OperationsEvent {
  final int assessmentId;

  ExportAssessmentExcelEvent({required this.assessmentId});
}
