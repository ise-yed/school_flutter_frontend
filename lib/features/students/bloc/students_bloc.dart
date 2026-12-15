import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:school_flutter_frontend/core/utils/app_error.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/schools/service/school_service.dart';
import 'package:school_flutter_frontend/features/students/models/student_models.dart';
import 'package:school_flutter_frontend/features/students/service/student_service.dart';

part 'students_event.dart';
part 'students_state.dart';

class StudentsBloc extends Bloc<StudentsEvent, StudentsState> {
  final StudentService studentService;
  final SchoolService schoolService;

  StudentsBloc(this.studentService, this.schoolService)
    : super(StudentsInitial()) {
    on<GetStudentsMetaDataEvent>(_onGetMetaData);
    on<GetStudentsListEvent>(_onGetStudentsList);
    on<SaveStudentEvent>(_onSaveStudent);
    on<GetParentLinksListEvent>(_onGetParentLinksList);
    on<AssignParentEvent>(_onAssignParent);
    on<VerifyParentLinkEvent>(_onVerifyParentLink);
    on<UnverifyParentLinkEvent>(_onUnverifyParentLink);
    on<ChangeParentPhoneEvent>(_onChangeParentPhone);
    on<AnalyzeExcelEvent>(_onAnalyzeExcel);
    on<PreviewExcelEvent>(_onPreviewExcel);
    on<CommitExcelEvent>(_onCommitExcel);
    on<ImportParentsExcelEvent>(_onImportParentsExcel);
    on<GetImportLogsEvent>(_onGetImportLogs);
    on<ResetStudentsBlocEvent>(_onReset);
    // داخل constructor:
    on<ExportStudentActivityExcelEvent>(_onExportStudentActivityExcel);
    on<ExportClassActivityExcelEvent>(_onExportClassActivityExcel);
  }

  Future<List<ClassroomModel>> _fetchAllActiveClassrooms() async {
    final List<ClassroomModel> all = [];
    int page = 1;
    while (true) {
      final res = await schoolService.getClassrooms(page: page, isActive: true);
      all.addAll(res.results);
      if (res.next == null || res.results.isEmpty) break;
      page++;
    }
    return all;
  }

  Future<void> _onGetMetaData(
    GetStudentsMetaDataEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(StudentsMetaDataLoadingState());
    try {
      final classroomsFuture = _fetchAllActiveClassrooms();
      final logsFuture = event.isAdmin
          ? studentService.getImportLogs(page: 1)
          : Future.value(
              const PaginatedResponse<ImportLogModel>(count: 0, results: []),
            );

      final results = await Future.wait([classroomsFuture, logsFuture]);
      final classrooms = results[0] as List<ClassroomModel>;
      final importLogs =
          (results[1] as PaginatedResponse<ImportLogModel>).results;

      emit(
        StudentsMetaDataSuccessState(
          classrooms: classrooms,
          importLogs: importLogs,
        ),
      );
    } catch (e) {
      emit(StudentsMetaDataFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onGetStudentsList(
    GetStudentsListEvent event,
    Emitter<StudentsState> emit,
  ) async {
    if (event.page == 1) {
      emit(StudentsListLoadingState());
    }
    try {
      final res = await studentService.getStudents(
        page: event.page,
        classroomId: event.classroomId,
        isActive: event.isActive,
        query: event.query,
      );
      emit(
        StudentsListSuccessState(
          response: res,
          page: event.page,
          classroomId: event.classroomId,
          query: event.query,
        ),
      );
    } catch (e) {
      emit(StudentsListFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onSaveStudent(
    SaveStudentEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(SaveStudentLoadingState());
    try {
      final bool isEdit = event.existingId != null;
      final StudentModel saved = isEdit
          ? await studentService.updateStudent(
              id: event.existingId!,
              firstName: event.firstName,
              lastName: event.lastName,
              fatherName: event.fatherName,
              nationalCode: event.nationalCode,
              studentCode: event.studentCode,
            )
          : await studentService.createStudent(
              firstName: event.firstName,
              lastName: event.lastName,
              fatherName: event.fatherName,
              nationalCode: event.nationalCode,
              studentCode: event.studentCode,
            );

      if (event.selectedClassroomId != null &&
          event.selectedClassroomId != event.previousClassroomId) {
        await studentService.enrollStudent(
          studentId: saved.id,
          classroomId: event.selectedClassroomId!,
          previousClassroomId: event.previousClassroomId,
        );
      }

      emit(SaveStudentSuccessState(student: saved, isEdit: isEdit));
    } catch (e) {
      emit(SaveStudentFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onGetParentLinksList(
    GetParentLinksListEvent event,
    Emitter<StudentsState> emit,
  ) async {
    if (event.page == 1) {
      emit(ParentLinksListLoadingState());
    }
    try {
      final res = await studentService.getParentLinks(
        page: event.page,
        studentId: event.studentId,
        classroomId: event.classroomId,
        isVerified: event.isVerified,
        nationalCode: event.nationalCode,
        phoneNumber: event.phoneNumber,
      );
      emit(
        ParentLinksListSuccessState(
          response: res,
          page: event.page,
          classroomId: event.classroomId,
          isVerified: event.isVerified,
          nationalCode: event.nationalCode,
          phoneNumber: event.phoneNumber,
        ),
      );
    } catch (e) {
      emit(ParentLinksListFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onAssignParent(
    AssignParentEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(AssignParentLoadingState());
    try {
      final link = await studentService.assignParentToStudent(
        studentId: event.studentId,
        studentNationalCode: event.studentNationalCode,
        phoneNumber: event.phoneNumber,
        relation: event.relation,
        firstName: event.firstName,
        lastName: event.lastName,
      );
      emit(AssignParentSuccessState(link: link));
    } catch (e) {
      emit(AssignParentFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onVerifyParentLink(
    VerifyParentLinkEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ToggleParentLinkVerifyLoadingState(linkId: event.linkId));
    try {
      final updated = await studentService.verifyParentLink(event.linkId);
      emit(
        ToggleParentLinkVerifySuccessState(
          link: updated,
          message: 'اتصال ولی با موفقیت تأیید شد.',
        ),
      );
    } catch (e) {
      emit(ToggleParentLinkVerifyFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onUnverifyParentLink(
    UnverifyParentLinkEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ToggleParentLinkVerifyLoadingState(linkId: event.linkId));
    try {
      final updated = await studentService.unverifyParentLink(event.linkId);
      emit(
        ToggleParentLinkVerifySuccessState(
          link: updated,
          message: 'تأیید اتصال ولی لغو شد.',
        ),
      );
    } catch (e) {
      emit(ToggleParentLinkVerifyFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onChangeParentPhone(
    ChangeParentPhoneEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ChangeParentPhoneLoadingState());
    try {
      final updated = await studentService.changeParentPhone(
        linkId: event.linkId,
        phoneNumber: event.phoneNumber,
        relation: event.relation,
      );
      emit(ChangeParentPhoneSuccessState(link: updated));
    } catch (e) {
      emit(ChangeParentPhoneFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onAnalyzeExcel(
    AnalyzeExcelEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ExcelAnalyzeLoadingState());
    try {
      final result = await studentService.analyzeExcel(
        fileBytes: event.fileBytes,
        fileName: event.fileName,
        sheetName: event.sheetName,
      );
      emit(ExcelAnalyzeSuccessState(result: result));
    } catch (e) {
      emit(ExcelAnalyzeFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onPreviewExcel(
    PreviewExcelEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ExcelPreviewLoadingState());
    try {
      final result = await studentService.previewExcel(
        importLogId: event.importLogId,
        classroomId: event.classroomId,
        mapping: event.mapping,
        sheetName: event.sheetName,
        headerRow: event.headerRow,
        rowOverrides: event.rowOverrides,
      );
      emit(ExcelPreviewSuccessState(result: result));
    } catch (e) {
      emit(ExcelPreviewFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCommitExcel(
    CommitExcelEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ExcelCommitLoadingState());
    try {
      final result = await studentService.commitExcel(
        importLogId: event.importLogId,
        classroomId: event.classroomId,
        mapping: event.mapping,
        allowClassroomTransfer: event.allowClassroomTransfer,
        saveMapping: event.saveMapping,
        mappingName: event.mappingName,
        sheetName: event.sheetName,
        headerRow: event.headerRow,
        rowOverrides: event.rowOverrides,
      );
      emit(ExcelCommitSuccessState(result: result));
    } catch (e) {
      emit(ExcelCommitFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onImportParentsExcel(
    ImportParentsExcelEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ImportParentsExcelLoadingState());
    try {
      final res = await studentService.importParentsExcel(
        fileBytes: event.fileBytes,
        fileName: event.fileName,
      );
      emit(
        ImportParentsExcelSuccessState(
          linkedCount: (res['linked_count'] as num?)?.toInt() ?? 0,
          errorCount: (res['error_count'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (e) {
      emit(ImportParentsExcelFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onGetImportLogs(
    GetImportLogsEvent event,
    Emitter<StudentsState> emit,
  ) async {
    try {
      final res = await studentService.getImportLogs(page: event.page);
      emit(ImportLogsSuccessState(importLogs: res.results));
    } catch (e) {
      emit(ImportLogsFailedState(message: _errMsg(e)));
    }
  }

  void _onReset(ResetStudentsBlocEvent event, Emitter<StudentsState> emit) {
    emit(StudentsInitial());
  }

  Future<void> _onExportStudentActivityExcel(
    ExportStudentActivityExcelEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ExportExcelReportLoadingState());
    try {
      final path = await studentService.exportStudentActivityExcel(
        studentId: event.studentId,
        nationalCode: event.nationalCode,
        dateFrom: event.dateFrom,
        dateTo: event.dateTo,
      );
      emit(
        ExportExcelReportSuccessState(
          filePath: path,
          message: 'فایل اکسل کارنامه فعالیت دانش‌آموز آماده و باز شد.',
        ),
      );
    } catch (e) {
      emit(ExportExcelReportFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onExportClassActivityExcel(
    ExportClassActivityExcelEvent event,
    Emitter<StudentsState> emit,
  ) async {
    emit(ExportExcelReportLoadingState());
    try {
      final path = await studentService.exportClassActivityExcel(
        classroomId: event.classroomId,
        dateFrom: event.dateFrom,
        dateTo: event.dateTo,
        includePresent: event.includePresent,
      );
      emit(
        ExportExcelReportSuccessState(
          filePath: path,
          message: 'فایل اکسل گزارش جامع فعالیت‌ها آماده و باز شد.',
        ),
      );
    } catch (e) {
      emit(ExportExcelReportFailedState(message: _errMsg(e)));
    }
  }

  String _errMsg(Object e) => getAppErrorMessage(e);
}
