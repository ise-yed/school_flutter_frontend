part of 'students_bloc.dart';

@immutable
sealed class StudentsEvent {}

/// دریافت داده‌های پایه صفحه (کلاس‌های فعال و تاریخچه ایمپورت اکسل)
class GetStudentsMetaDataEvent extends StudentsEvent {
  final bool isAdmin;

  GetStudentsMetaDataEvent({required this.isAdmin});
}

/// دریافت لیست صفحه‌بندی‌شده یا جستجوی فازی دانش‌آموزان
class GetStudentsListEvent extends StudentsEvent {
  final int page;
  final int? classroomId;
  final bool? isActive;
  final String? query;

  GetStudentsListEvent({
    required this.page,
    this.classroomId,
    this.isActive,
    this.query,
  });
}

/// ایجاد یا ویرایش دانش‌آموز به همراه ثبت‌نام در کلاس انتخاب‌شده
class SaveStudentEvent extends StudentsEvent {
  final int? existingId;
  final String firstName;
  final String lastName;
  final String? fatherName;
  final String nationalCode;
  final String? studentCode;
  final int? selectedClassroomId;
  final int? previousClassroomId;

  SaveStudentEvent({
    this.existingId,
    required this.firstName,
    required this.lastName,
    this.fatherName,
    required this.nationalCode,
    this.studentCode,
    this.selectedClassroomId,
    this.previousClassroomId,
  });
}

/// دریافت لیست صفحه‌بندی‌شده اتصالات اولیا به دانش‌آموزان
class GetParentLinksListEvent extends StudentsEvent {
  final int page;
  final int? studentId;
  final int? classroomId;
  final bool? isVerified;
  final String? nationalCode;
  final String? phoneNumber;

  GetParentLinksListEvent({
    required this.page,
    this.studentId,
    this.classroomId,
    this.isVerified,
    this.nationalCode,
    this.phoneNumber,
  });
}

/// ثبت و اتصال دستی ولی به دانش‌آموز
class AssignParentEvent extends StudentsEvent {
  final int? studentId;
  final String? studentNationalCode;
  final String phoneNumber;
  final String relation;
  final String? firstName;
  final String? lastName;

  AssignParentEvent({
    this.studentId,
    this.studentNationalCode,
    required this.phoneNumber,
    this.relation = 'GUARDIAN',
    this.firstName,
    this.lastName,
  });
}

/// تأیید اتصال ولی
class VerifyParentLinkEvent extends StudentsEvent {
  final int linkId;

  VerifyParentLinkEvent({required this.linkId});
}

/// لغو تأیید اتصال ولی
class UnverifyParentLinkEvent extends StudentsEvent {
  final int linkId;

  UnverifyParentLinkEvent({required this.linkId});
}

/// تغییر شماره موبایل ولی
class ChangeParentPhoneEvent extends StudentsEvent {
  final int linkId;
  final String phoneNumber;
  final String? relation;

  ChangeParentPhoneEvent({
    required this.linkId,
    required this.phoneNumber,
    this.relation,
  });
}

/// مرحله ۱ ایمپورت اکسل: تحلیل فایل و تشخیص ستون‌ها
class AnalyzeExcelEvent extends StudentsEvent {
  final Uint8List fileBytes;
  final String fileName;
  final String? sheetName;

  AnalyzeExcelEvent({
    required this.fileBytes,
    required this.fileName,
    this.sheetName,
  });
}

/// مرحله ۲ ایمپورت اکسل: پیش‌نمایش و اعتبارسنجی
class PreviewExcelEvent extends StudentsEvent {
  final int importLogId;
  final int classroomId;
  final Map<String, dynamic> mapping;
  final String? sheetName;
  final int? headerRow;
  final Map<String, Map<String, String>>? rowOverrides;

  PreviewExcelEvent({
    required this.importLogId,
    required this.classroomId,
    required this.mapping,
    this.sheetName,
    this.headerRow,
    this.rowOverrides,
  });
}

/// مرحله ۳ ایمپورت اکسل: ثبت نهایی در دیتابیس
class CommitExcelEvent extends StudentsEvent {
  final int importLogId;
  final int classroomId;
  final Map<String, dynamic> mapping;
  final bool allowClassroomTransfer;
  final bool saveMapping;
  final String mappingName;
  final String? sheetName;
  final int? headerRow;
  final Map<String, Map<String, String>>? rowOverrides;

  CommitExcelEvent({
    required this.importLogId,
    required this.classroomId,
    required this.mapping,
    this.allowClassroomTransfer = false,
    this.saveMapping = true,
    this.mappingName = 'پیش‌فرض',
    this.sheetName,
    this.headerRow,
    this.rowOverrides,
  });
}

/// ایمپورت اکسل دوم (کد ملی دانش‌آموز + موبایل ولی)
class ImportParentsExcelEvent extends StudentsEvent {
  final Uint8List fileBytes;
  final String fileName;

  ImportParentsExcelEvent({required this.fileBytes, required this.fileName});
}

/// دریافت تاریخچه لاگ‌های ایمپورت اکسل
class GetImportLogsEvent extends StudentsEvent {
  final int page;

  GetImportLogsEvent({this.page = 1});
}

/// ریست کامل وضعیت BLoC هنگام خروج کاربر
class ResetStudentsBlocEvent extends StudentsEvent {}

/// دانلود اکسل کارنامه جامع یک دانش‌آموز (حضور و غیاب + انضباطی)
class ExportStudentActivityExcelEvent extends StudentsEvent {
  final int studentId;
  final String? nationalCode;
  final String? dateFrom;
  final String? dateTo;

  ExportStudentActivityExcelEvent({
    required this.studentId,
    this.nationalCode,
    this.dateFrom,
    this.dateTo,
  });
}

/// دانلود اکسل گزارش جامع فعالیت‌های یک کلاس یا کل مدرسه
class ExportClassActivityExcelEvent extends StudentsEvent {
  final int? classroomId;
  final String? dateFrom;
  final String? dateTo;
  final bool includePresent;

  ExportClassActivityExcelEvent({
    this.classroomId,
    this.dateFrom,
    this.dateTo,
    this.includePresent = false,
  });
}
