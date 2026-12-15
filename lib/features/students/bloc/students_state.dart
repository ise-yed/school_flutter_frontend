part of 'students_bloc.dart';

@immutable
sealed class StudentsState {}

final class StudentsInitial extends StudentsState {}

// -------------------- داده‌های پایه (کلاس‌ها و لاگ‌های ایمپورت) --------------------
class StudentsMetaDataLoadingState extends StudentsState {}

class StudentsMetaDataSuccessState extends StudentsState {
  final List<ClassroomModel> classrooms;
  final List<ImportLogModel> importLogs;

  StudentsMetaDataSuccessState({
    required this.classrooms,
    required this.importLogs,
  });
}

class StudentsMetaDataFailedState extends StudentsState {
  final String message;

  StudentsMetaDataFailedState({required this.message});
}

// -------------------- لیست صفحه‌بندی‌شده دانش‌آموزان --------------------
class StudentsListLoadingState extends StudentsState {}

class StudentsListSuccessState extends StudentsState {
  final PaginatedResponse<StudentModel> response;
  final int page;
  final int? classroomId;
  final String? query;

  StudentsListSuccessState({
    required this.response,
    required this.page,
    this.classroomId,
    this.query,
  });

  int? get nextPage => response.next != null ? page + 1 : null;
  bool get hasPrevPage => response.previous != null || page > 1;
}

class StudentsListFailedState extends StudentsState {
  final String message;

  StudentsListFailedState({required this.message});
}

// -------------------- ایجاد / ویرایش دانش‌آموز --------------------
class SaveStudentLoadingState extends StudentsState {}

class SaveStudentSuccessState extends StudentsState {
  final StudentModel student;
  final bool isEdit;

  SaveStudentSuccessState({required this.student, required this.isEdit});
}

class SaveStudentFailedState extends StudentsState {
  final String message;

  SaveStudentFailedState({required this.message});
}

// -------------------- لیست صفحه‌بندی‌شده اتصالات اولیا --------------------
class ParentLinksListLoadingState extends StudentsState {}

class ParentLinksListSuccessState extends StudentsState {
  final PaginatedResponse<ParentStudentLinkModel> response;
  final int page;
  final int? classroomId;
  final bool? isVerified;
  final String? nationalCode;
  final String? phoneNumber;

  ParentLinksListSuccessState({
    required this.response,
    required this.page,
    this.classroomId,
    this.isVerified,
    this.nationalCode,
    this.phoneNumber,
  });

  int? get nextPage => response.next != null ? page + 1 : null;
  bool get hasPrevPage => response.previous != null || page > 1;
}

class ParentLinksListFailedState extends StudentsState {
  final String message;

  ParentLinksListFailedState({required this.message});
}

// -------------------- عملیات روی اتصال اولیا --------------------
class AssignParentLoadingState extends StudentsState {}

class AssignParentSuccessState extends StudentsState {
  final ParentStudentLinkModel link;

  AssignParentSuccessState({required this.link});
}

class AssignParentFailedState extends StudentsState {
  final String message;

  AssignParentFailedState({required this.message});
}

class ToggleParentLinkVerifyLoadingState extends StudentsState {
  final int linkId;

  ToggleParentLinkVerifyLoadingState({required this.linkId});
}

class ToggleParentLinkVerifySuccessState extends StudentsState {
  final ParentStudentLinkModel link;
  final String message;

  ToggleParentLinkVerifySuccessState({
    required this.link,
    required this.message,
  });
}

class ToggleParentLinkVerifyFailedState extends StudentsState {
  final String message;

  ToggleParentLinkVerifyFailedState({required this.message});
}

class ChangeParentPhoneLoadingState extends StudentsState {}

class ChangeParentPhoneSuccessState extends StudentsState {
  final ParentStudentLinkModel link;

  ChangeParentPhoneSuccessState({required this.link});
}

class ChangeParentPhoneFailedState extends StudentsState {
  final String message;

  ChangeParentPhoneFailedState({required this.message});
}

// -------------------- ایمپورت ۳ مرحله‌ای اکسل و لاگ‌ها --------------------
class ExcelAnalyzeLoadingState extends StudentsState {}

class ExcelAnalyzeSuccessState extends StudentsState {
  final ImportAnalyzeResult result;

  ExcelAnalyzeSuccessState({required this.result});
}

class ExcelAnalyzeFailedState extends StudentsState {
  final String message;

  ExcelAnalyzeFailedState({required this.message});
}

class ExcelPreviewLoadingState extends StudentsState {}

class ExcelPreviewSuccessState extends StudentsState {
  final ImportPreviewResult result;

  ExcelPreviewSuccessState({required this.result});
}

class ExcelPreviewFailedState extends StudentsState {
  final String message;

  ExcelPreviewFailedState({required this.message});
}

class ExcelCommitLoadingState extends StudentsState {}

class ExcelCommitSuccessState extends StudentsState {
  final ImportCommitResult result;

  ExcelCommitSuccessState({required this.result});
}

class ExcelCommitFailedState extends StudentsState {
  final String message;

  ExcelCommitFailedState({required this.message});
}

class ImportParentsExcelLoadingState extends StudentsState {}

class ImportParentsExcelSuccessState extends StudentsState {
  final int linkedCount;
  final int errorCount;

  ImportParentsExcelSuccessState({
    required this.linkedCount,
    required this.errorCount,
  });
}

class ImportParentsExcelFailedState extends StudentsState {
  final String message;

  ImportParentsExcelFailedState({required this.message});
}

class ImportLogsSuccessState extends StudentsState {
  final List<ImportLogModel> importLogs;

  ImportLogsSuccessState({required this.importLogs});
}

class ImportLogsFailedState extends StudentsState {
  final String message;

  ImportLogsFailedState({required this.message});
}

// -------------------- خروجی اکسل گزارش فعالیت‌ها --------------------
class ExportExcelReportLoadingState extends StudentsState {}

class ExportExcelReportSuccessState extends StudentsState {
  final String filePath;
  final String message;

  ExportExcelReportSuccessState({
    required this.filePath,
    required this.message,
  });
}

class ExportExcelReportFailedState extends StudentsState {
  final String message;

  ExportExcelReportFailedState({required this.message});
}
