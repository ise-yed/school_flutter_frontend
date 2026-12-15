import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:school_flutter_frontend/core/utils/app_error.dart';
import 'package:school_flutter_frontend/features/operations/models/assessment_models.dart';
import 'package:school_flutter_frontend/features/operations/models/operations_models.dart';
import 'package:school_flutter_frontend/features/operations/service/operations_service.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/students/models/student_models.dart';
import 'package:school_flutter_frontend/features/operations/models/assessment_models.dart';
part 'operations_event.dart';
part 'operations_state.dart';

class OperationsBloc extends Bloc<OperationsEvent, OperationsState> {
  final OperationsService operationsService;

  ParentDashboardSuccessState? _cachedParentDashboard;
  bool _isLoadingParentDashboard = false;

  ParentDashboardSuccessState? get cachedParentDashboard =>
      _cachedParentDashboard;
  bool get isParentDashboardLoading => _isLoadingParentDashboard;

  OperationsBloc(this.operationsService) : super(OperationsInitial()) {
    on<GetOperationsMetaDataEvent>(_onGetOperationsMetaData);
    on<GetAttendanceSheetEvent>(_onGetAttendanceSheet);
    on<BulkSubmitAttendanceEvent>(_onBulkSubmitAttendance);
    on<GetAttendanceRecordsListEvent>(_onGetAttendanceRecordsList);
    on<GetDisciplinaryRecordsListEvent>(_onGetDisciplinaryRecordsList);
    on<SaveDisciplinaryRecordEvent>(_onSaveDisciplinaryRecord);
    on<GetRecordAuditHistoryEvent>(_onGetRecordAuditHistory);
    on<GetAnnouncementsAndDeliveriesEvent>(_onGetAnnouncementsAndDeliveries);
    on<CreateAnnouncementEvent>(_onCreateAnnouncement);
    on<GetParentDashboardDataEvent>(_onGetParentDashboardData);
    on<ResetOperationsBlocEvent>(_onReset);
    // داخل constructor:
    on<ExportDisciplineExcelEvent>(_onExportDisciplineExcel);
    on<GetAssessmentsListEvent>(_onGetAssessmentsList);
    on<SaveAssessmentEvent>(_onSaveAssessment);
    on<DeleteAssessmentEvent>(_onDeleteAssessment);
    on<GetAssessmentSheetEvent>(_onGetAssessmentSheet);
    on<BulkSubmitAssessmentScoresEvent>(_onBulkSubmitAssessmentScores);
    on<PublishAssessmentEvent>(_onPublishAssessment);
    on<ExportAssessmentExcelEvent>(_onExportAssessmentExcel);
  }

  /// واکشی کامل تمام صفحات یک منبع برای Dropdownها (حذف سقف ۲۵ تایی DRF)
  Future<List<T>> _fetchAllPages<T>(
    Future<PaginatedResponse<T>> Function(int page) fetcher, {
    int maxPages = 50,
  }) async {
    final List<T> items = [];
    int page = 1;
    while (page <= maxPages) {
      final res = await fetcher(page);
      items.addAll(res.results);
      if (res.next == null || res.results.isEmpty) break;
      page++;
    }
    return items;
  }

  /// -------------------- ۱. دریافت داده‌های پایه (کلاس‌ها، پایه‌ها، دانش‌آموزان) --------------------
  Future<void> _onGetOperationsMetaData(
    GetOperationsMetaDataEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(OperationsMetaDataLoadingState());
    try {
      final results = await Future.wait([
        _fetchAllPages(
          (page) => operationsService.getClassrooms(page: page, isActive: true),
        ),
        _fetchAllPages((page) => operationsService.getGrades(page: page)),
        _fetchAllPages(
          (page) => operationsService.getStudents(page: page, isActive: true),
        ),
      ]);

      final classrooms = results[0] as List<ClassroomModel>;
      final grades = results[1] as List<GradeModel>;
      final students = results[2] as List<StudentModel>;

      emit(
        OperationsMetaDataSuccessState(
          classrooms: classrooms,
          grades: grades,
          students: students,
        ),
      );
    } catch (e) {
      emit(OperationsMetaDataFailedState(message: _errMsg(e)));
    }
  }

  /// -------------------- ۲. برگه حضور و غیاب کلاسی و ثبت گروهی --------------------
  Future<void> _onGetAttendanceSheet(
    GetAttendanceSheetEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(AttendanceSheetLoadingState());
    try {
      final sheet = await operationsService.getAttendanceSheet(
        classroomId: event.classroomId,
        date: event.date,
        sessionNumber: event.sessionNumber,
      );
      emit(AttendanceSheetSuccessState(sheet: sheet));
    } catch (e) {
      emit(AttendanceSheetFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onBulkSubmitAttendance(
    BulkSubmitAttendanceEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(BulkSubmitAttendanceLoadingState());
    try {
      final res = await operationsService.bulkSubmitAttendance(
        classroomId: event.classroomId,
        date: event.date,
        sessionNumber: event.sessionNumber,
        defaultPresentForOthers: event.defaultPresentForOthers,
        records: event.records,
      );
      emit(
        BulkSubmitAttendanceSuccessState(
          createdCount: (res['created_count'] as num?)?.toInt() ?? 0,
          updatedCount: (res['updated_count'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (e) {
      emit(BulkSubmitAttendanceFailedState(message: _errMsg(e)));
    }
  }

  /// -------------------- ۳. لیست صفحه‌بندی‌شده سوابق حضور و غیاب --------------------
  Future<void> _onGetAttendanceRecordsList(
    GetAttendanceRecordsListEvent event,
    Emitter<OperationsState> emit,
  ) async {
    if (event.page == 1) {
      emit(AttendanceRecordsLoadingState());
    }
    try {
      final data = await operationsService.getAttendanceRecords(
        page: event.page,
        classroomId: event.classroomId,
        studentId: event.studentId,
        sessionNumber: event.sessionNumber,
        status: event.status,
        date: event.date,
      );
      emit(
        AttendanceRecordsSuccessState(
          recordsResponse: data,
          page: event.page,
          classroomId: event.classroomId,
        ),
      );
    } catch (e) {
      emit(AttendanceRecordsFailedState(message: _errMsg(e)));
    }
  }

  /// -------------------- ۴. لیست صفحه‌بندی‌شده و ثبت/ویرایش پرونده انضباطی --------------------
  Future<void> _onGetDisciplinaryRecordsList(
    GetDisciplinaryRecordsListEvent event,
    Emitter<OperationsState> emit,
  ) async {
    if (event.page == 1) {
      emit(DisciplinaryRecordsLoadingState());
    }
    try {
      final data = await operationsService.getDisciplinaryRecords(
        page: event.page,
        classroomId: event.classroomId,
        studentId: event.studentId,
        category: event.category,
        date: event.date,
      );
      emit(
        DisciplinaryRecordsSuccessState(
          recordsResponse: data,
          page: event.page,
          category: event.category,
        ),
      );
    } catch (e) {
      emit(DisciplinaryRecordsFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onSaveDisciplinaryRecord(
    SaveDisciplinaryRecordEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(SaveDisciplinaryRecordLoadingState());
    try {
      DisciplinaryRecordModel saved;
      if (event.existingId == null) {
        saved = await operationsService.createDisciplinaryRecord(
          studentId: event.studentId,
          classroomId: event.classroomId,
          date: event.date,
          category: event.category,
          description: event.description,
          scoreImpact: event.scoreImpact,
        );
      } else {
        saved = await operationsService.updateDisciplinaryRecord(
          id: event.existingId!,
          date: event.date,
          category: event.category,
          description: event.description,
          scoreImpact: event.scoreImpact,
        );
      }
      emit(SaveDisciplinaryRecordSuccessState(record: saved));
    } catch (e) {
      emit(SaveDisciplinaryRecordFailedState(message: _errMsg(e)));
    }
  }

  /// -------------------- ۵. تاریخچه تغییرات ممیزی (AuditLog) --------------------
  Future<void> _onGetRecordAuditHistory(
    GetRecordAuditHistoryEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(RecordAuditHistoryLoadingState());
    try {
      final logs = event.isAssessment
          ? await operationsService.getAssessmentHistory(event.recordId)
          : event.isAttendance
          ? await operationsService.getAttendanceRecordHistory(event.recordId)
          : await operationsService.getDisciplineRecordHistory(event.recordId);
      emit(RecordAuditHistorySuccessState(logs: logs));
    } catch (e) {
      emit(RecordAuditHistoryFailedState(message: _errMsg(e)));
    }
  }

  /// -------------------- ۶. اعلان‌های مدرسه و لاگ ارسال --------------------
  Future<void> _onGetAnnouncementsAndDeliveries(
    GetAnnouncementsAndDeliveriesEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(AnnouncementsLoadingState());
    try {
      final results = await Future.wait([
        operationsService.getAnnouncements(page: event.page),
        operationsService.getDeliveries(page: 1),
      ]);

      final anns = (results[0] as PaginatedResponse<AnnouncementModel>).results;
      final dels =
          (results[1] as PaginatedResponse<NotificationDeliveryModel>).results;

      emit(AnnouncementsSuccessState(announcements: anns, deliveries: dels));
    } catch (e) {
      emit(AnnouncementsFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCreateAnnouncement(
    CreateAnnouncementEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(CreateAnnouncementLoadingState());
    try {
      final announcement = await operationsService.createAnnouncement(
        title: event.title,
        body: event.body,
        targetType: event.targetType,
        targetGradeId: event.targetGradeId,
        targetClassroomId: event.targetClassroomId,
        channels: event.channels,
      );
      emit(CreateAnnouncementSuccessState(announcement: announcement));
    } catch (e) {
      emit(CreateAnnouncementFailedState(message: _errMsg(e)));
    }
  }

  /// -------------------- ۷. داشبورد اولیا (Parent Dashboard) --------------------
  Future<void> _onGetParentDashboardData(
    GetParentDashboardDataEvent event,
    Emitter<OperationsState> emit,
  ) async {
    if (!event.forceRefresh && event.childId == null) {
      if (_cachedParentDashboard != null) {
        emit(_cachedParentDashboard!);
        return;
      }
      if (_isLoadingParentDashboard) {
        return;
      }
    }

    _isLoadingParentDashboard = true;
    emit(ParentDashboardLoadingState());
    try {
      final children = await _fetchAllPages(
        (page) => operationsService.getStudents(page: page),
      );
      final int? activeChildId =
          event.childId ?? (children.isNotEmpty ? children.first.id : null);

      List<AttendanceRecordModel> attendances = [];
      List<DisciplinaryRecordModel> disciplines = [];
      List<AssessmentScoreModel> assessmentScores = [];

      if (activeChildId != null) {
        final results = await Future.wait([
          operationsService.getAttendanceRecords(studentId: activeChildId),
          operationsService.getDisciplinaryRecords(studentId: activeChildId),
          operationsService.getAssessmentScores(studentId: activeChildId),
        ]);
        attendances =
            (results[0] as PaginatedResponse<AttendanceRecordModel>).results;
        disciplines =
            (results[1] as PaginatedResponse<DisciplinaryRecordModel>).results;
        assessmentScores =
            (results[2] as PaginatedResponse<AssessmentScoreModel>).results;
      }

      final successState = ParentDashboardSuccessState(
        children: children,
        selectedChildId: activeChildId,
        attendances: attendances,
        disciplines: disciplines,
        assessmentScores: assessmentScores,
      );
      _cachedParentDashboard = successState;
      emit(successState);
    } catch (e) {
      emit(ParentDashboardFailedState(message: _errMsg(e)));
    } finally {
      _isLoadingParentDashboard = false;
    }
  }

  /// -------------------- ۸. ارزشیابی و نمرات (Assessments) --------------------
  Future<void> _onGetAssessmentsList(
    GetAssessmentsListEvent event,
    Emitter<OperationsState> emit,
  ) async {
    if (event.page == 1) {
      emit(AssessmentsListLoadingState());
    }
    try {
      final data = await operationsService.getAssessments(
        page: event.page,
        classroomId: event.classroomId,
        assessmentType: event.assessmentType,
        isPublishedToParents: event.isPublishedToParents,
      );
      emit(
        AssessmentsListSuccessState(
          response: data,
          page: event.page,
          classroomId: event.classroomId,
        ),
      );
    } catch (e) {
      emit(AssessmentsListFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onSaveAssessment(
    SaveAssessmentEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(SaveAssessmentLoadingState());
    try {
      final isEdit = event.existingId != null;
      final saved = isEdit
          ? await operationsService.updateAssessment(
              id: event.existingId!,
              classroomId: event.classroomId,
              subjectName: event.subjectName,
              title: event.title,
              assessmentType: event.assessmentType,
              date: event.date,
              gradingType: event.gradingType,
              maxScore: event.maxScore,
              description: event.description,
              isPublishedToParents: event.isPublishedToParents,
            )
          : await operationsService.createAssessment(
              classroomId: event.classroomId,
              subjectName: event.subjectName,
              title: event.title,
              assessmentType: event.assessmentType,
              date: event.date,
              gradingType: event.gradingType,
              maxScore: event.maxScore,
              description: event.description,
              isPublishedToParents: event.isPublishedToParents,
            );
      emit(SaveAssessmentSuccessState(assessment: saved, isEdit: isEdit));
    } catch (e) {
      emit(SaveAssessmentFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onDeleteAssessment(
    DeleteAssessmentEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(DeleteAssessmentLoadingState());
    try {
      await operationsService.deleteAssessment(event.assessmentId);
      emit(DeleteAssessmentSuccessState(assessmentId: event.assessmentId));
    } catch (e) {
      emit(DeleteAssessmentFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onGetAssessmentSheet(
    GetAssessmentSheetEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(AssessmentSheetLoadingState());
    try {
      final sheet = await operationsService.getAssessmentSheet(
        event.assessmentId,
      );
      emit(AssessmentSheetSuccessState(sheet: sheet));
    } catch (e) {
      emit(AssessmentSheetFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onBulkSubmitAssessmentScores(
    BulkSubmitAssessmentScoresEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(BulkSubmitAssessmentScoresLoadingState());
    try {
      final res = await operationsService.bulkSubmitAssessmentScores(
        assessmentId: event.assessmentId,
        scores: event.scores,
        isPublishedToParents: event.isPublishedToParents,
        notifyParents: event.notifyParents,
        channels: event.channels,
      );
      emit(
        BulkSubmitAssessmentScoresSuccessState(
          createdCount: (res['created_count'] as num?)?.toInt() ?? 0,
          updatedCount: (res['updated_count'] as num?)?.toInt() ?? 0,
          deletedCount: (res['deleted_count'] as num?)?.toInt() ?? 0,
          isPublishedToParents:
              res['is_published_to_parents'] as bool? ?? false,
          notifiedParentsCount:
              (res['notified_parents_count'] as num?)?.toInt() ?? 0,
        ),
      );
    } catch (e) {
      emit(BulkSubmitAssessmentScoresFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onPublishAssessment(
    PublishAssessmentEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(PublishAssessmentLoadingState());
    try {
      final res = await operationsService.publishAssessment(
        assessmentId: event.assessmentId,
        isPublishedToParents: event.isPublishedToParents,
        notifyParents: event.notifyParents,
        channels: event.channels,
      );
      emit(
        PublishAssessmentSuccessState(
          assessment: res.assessment,
          notifiedParentsCount: res.notifiedParentsCount,
        ),
      );
    } catch (e) {
      emit(PublishAssessmentFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onExportAssessmentExcel(
    ExportAssessmentExcelEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(ExportAssessmentExcelLoadingState());
    try {
      final path = await operationsService.exportAssessmentExcel(
        event.assessmentId,
      );
      emit(ExportAssessmentExcelSuccessState(filePath: path));
    } catch (e) {
      emit(ExportAssessmentExcelFailedState(message: _errMsg(e)));
    }
  }

  void _onReset(ResetOperationsBlocEvent event, Emitter<OperationsState> emit) {
    _cachedParentDashboard = null;
    _isLoadingParentDashboard = false;
    emit(OperationsInitial());
  }

  Future<void> _onExportDisciplineExcel(
    ExportDisciplineExcelEvent event,
    Emitter<OperationsState> emit,
  ) async {
    emit(ExportDisciplineExcelLoadingState());
    try {
      final path = await operationsService.exportDisciplineExcel(
        classroomId: event.classroomId,
        studentId: event.studentId,
        category: event.category,
        dateFrom: event.dateFrom,
        dateTo: event.dateTo,
      );
      emit(ExportDisciplineExcelSuccessState(filePath: path));
    } catch (e) {
      emit(ExportDisciplineExcelFailedState(message: _errMsg(e)));
    }
  }

  String _errMsg(Object e) => getAppErrorMessage(e);
}
