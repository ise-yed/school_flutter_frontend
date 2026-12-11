import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:school_flutter_frontend/core/utils/app_error.dart';
import 'package:school_flutter_frontend/features/schools/models/school_models.dart';
import 'package:school_flutter_frontend/features/schools/service/school_service.dart';

part 'schools_event.dart';
part 'schools_state.dart';

class SchoolsBloc extends Bloc<SchoolsEvent, SchoolsState> {
  final SchoolService schoolService;

  SchoolsBloc(this.schoolService) : super(SchoolsInitial()) {
    on<GetSuperuserSchoolsEvent>(_onGetSuperuserSchools);
    on<CreateSchoolEvent>(_onCreateSchool);
    on<ToggleSchoolActiveEvent>(_onToggleSchoolActive);
    on<CreateSchoolAdminEvent>(_onCreateSchoolAdmin);
    on<ResetSchoolsBlocEvent>(_onReset);
    on<GetSchoolStructureDataEvent>(_onGetSchoolStructureData);
    on<CreateClassroomEvent>(_onCreateClassroom);
    on<UpdateClassroomEvent>(_onUpdateClassroom);
    on<DeactivateClassroomEvent>(_onDeactivateClassroom);
    on<CreateTeacherAssignmentEvent>(_onCreateTeacherAssignment);
    on<DeleteTeacherAssignmentEvent>(_onDeleteTeacherAssignment);
    on<CreateAcademicYearEvent>(_onCreateAcademicYear);
    on<SetCurrentAcademicYearEvent>(_onSetCurrentAcademicYear);
    on<DeleteAcademicYearEvent>(_onDeleteAcademicYear);
    on<CreateGradeEvent>(_onCreateGrade);
    on<DeleteGradeEvent>(_onDeleteGrade);
    on<SaveStaffMemberEvent>(_onSaveStaffMember);
    on<DeleteStaffMemberEvent>(_onDeleteStaffMember);
  }

  Future<void> _onCreateSchoolAdmin(
    CreateSchoolAdminEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.createSchoolAdmin(
        schoolId: event.schoolId,
        username: event.username,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
        phoneNumber: event.phoneNumber,
      );
      emit(
        SchoolsActionSuccessState(
          message:
              'ادمین مدرسه با نام کاربری ${event.username.trim()} ساخته شد.',
        ),
      );
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onGetSchoolStructureData(
    GetSchoolStructureDataEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolStructureLoadingState());
    try {
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolStructureFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCreateClassroom(
    CreateClassroomEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.createClassroom(
        academicYearId: event.academicYearId,
        gradeId: event.gradeId,
        name: event.name,
      );
      emit(SchoolsActionSuccessState(message: 'کلاس جدید با موفقیت ثبت شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onUpdateClassroom(
    UpdateClassroomEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.updateClassroom(
        id: event.classroomId,
        academicYearId: event.academicYearId,
        gradeId: event.gradeId,
        name: event.name,
      );
      emit(SchoolsActionSuccessState(message: 'کلاس با موفقیت ویرایش شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onDeactivateClassroom(
    DeactivateClassroomEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      await schoolService.updateClassroom(
        id: event.classroomId,
        isActive: false,
      );
      emit(
        SchoolsActionSuccessState(
          message: 'کلاس «${event.classroomName}» با موفقیت حذف شد.',
        ),
      );
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCreateTeacherAssignment(
    CreateTeacherAssignmentEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.createTeacherAssignment(
        teacherId: event.teacherId,
        classroomId: event.classroomId,
        subjectName: event.subjectName,
        dayOfWeek: event.dayOfWeek,
        sessionNumber: event.sessionNumber,
      );
      emit(
        SchoolsActionSuccessState(message: 'برنامه کلاسی با موفقیت ثبت شد.'),
      );
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onDeleteTeacherAssignment(
    DeleteTeacherAssignmentEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      await schoolService.deleteTeacherAssignment(event.assignmentId);
      emit(SchoolsActionSuccessState(message: 'تخصیص زنگ کلاسی حذف شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCreateAcademicYear(
    CreateAcademicYearEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.createAcademicYear(
        title: event.title,
        startDate: event.startDate,
        endDate: event.endDate,
        isCurrent: event.isCurrent,
      );
      emit(SchoolsActionSuccessState(message: 'سال تحصیلی جدید ثبت شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onSetCurrentAcademicYear(
    SetCurrentAcademicYearEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      await schoolService.updateAcademicYear(id: event.yearId, isCurrent: true);
      emit(SchoolsActionSuccessState(message: 'سال تحصیلی جاری تغییر یافت.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onDeleteAcademicYear(
    DeleteAcademicYearEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      await schoolService.deleteAcademicYear(event.yearId);
      emit(SchoolsActionSuccessState(message: 'سال تحصیلی حذف شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCreateGrade(
    CreateGradeEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.createGrade(
        title: event.title,
        levelOrder: event.levelOrder,
      );
      emit(SchoolsActionSuccessState(message: 'پایه تحصیلی ثبت شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onDeleteGrade(
    DeleteGradeEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      await schoolService.deleteGrade(event.gradeId);
      emit(SchoolsActionSuccessState(message: 'پایه تحصیلی حذف شد.'));
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onSaveStaffMember(
    SaveStaffMemberEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      if (event.existingId == null) {
        await schoolService.createStaff(
          username: event.username,
          password: event.password ?? '',
          firstName: event.firstName,
          lastName: event.lastName,
          phoneNumber: event.phoneNumber,
          role: event.role,
        );
        emit(SchoolsActionSuccessState(message: 'کاربر جدید ایجاد شد.'));
      } else {
        await schoolService.updateStaff(
          id: event.existingId!,
          username: event.username,
          password: (event.password != null && event.password!.isNotEmpty)
              ? event.password
              : null,
          firstName: event.firstName,
          lastName: event.lastName,
          phoneNumber: event.phoneNumber,
          role: event.role,
          isActive: event.isActive,
        );
        emit(SchoolsActionSuccessState(message: 'مشخصات کاربر ویرایش شد.'));
      }
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onDeleteStaffMember(
    DeleteStaffMemberEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      await schoolService.deleteStaff(event.staffId);
      emit(
        SchoolsActionSuccessState(
          message: 'کاربر «${event.fullName}» با موفقیت حذف شد.',
        ),
      );
      await _loadAndEmitStructure(event.isAdmin, emit);
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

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

  Future<void> _onGetSuperuserSchools(
    GetSuperuserSchoolsEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SuperuserSchoolsLoadingState());
    try {
      final schools = await _fetchAllPages(
        (page) => schoolService.getSchools(page: page),
      );
      emit(SuperuserSchoolsSuccessState(schools: schools));
    } catch (e) {
      emit(SuperuserSchoolsFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onCreateSchool(
    CreateSchoolEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    emit(SchoolsActionLoadingState());
    try {
      await schoolService.createSchool(name: event.name, code: event.code);
      emit(
        SchoolsActionSuccessState(message: 'مدرسه جدید با موفقیت ایجاد شد.'),
      );
      final schools = await _fetchAllPages(
        (page) => schoolService.getSchools(page: page),
      );
      emit(SuperuserSchoolsSuccessState(schools: schools));
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _onToggleSchoolActive(
    ToggleSchoolActiveEvent event,
    Emitter<SchoolsState> emit,
  ) async {
    try {
      final updated = await schoolService.updateSchool(
        id: event.school.id,
        isActive: !event.school.isActive,
      );
      emit(
        SchoolsActionSuccessState(
          message: updated.isActive ? 'مدرسه فعال شد.' : 'مدرسه غیرفعال شد.',
        ),
      );
      final schools = await _fetchAllPages(
        (page) => schoolService.getSchools(page: page),
      );
      emit(SuperuserSchoolsSuccessState(schools: schools));
    } catch (e) {
      emit(SchoolsActionFailedState(message: _errMsg(e)));
    }
  }

  Future<void> _loadAndEmitStructure(
    bool isAdmin,
    Emitter<SchoolsState> emit,
  ) async {
    final results = await Future.wait([
      _fetchAllPages((page) => schoolService.getAcademicYears(page: page)),
      _fetchAllPages((page) => schoolService.getGrades(page: page)),
      _fetchAllPages(
        (page) => schoolService.getClassrooms(page: page, isActive: true),
      ),
      _fetchAllPages((page) => schoolService.getTeacherAssignments(page: page)),
      if (isAdmin) _fetchAllPages((page) => schoolService.getStaff(page: page)),
    ]);

    emit(
      SchoolStructureSuccessState(
        years: results[0] as List<AcademicYearModel>,
        grades: results[1] as List<GradeModel>,
        classrooms: results[2] as List<ClassroomModel>,
        assignments: results[3] as List<TeacherAssignmentModel>,
        staff: (isAdmin && results.length > 4)
            ? results[4] as List<StaffMemberModel>
            : const [],
      ),
    );
  }

  void _onReset(ResetSchoolsBlocEvent event, Emitter<SchoolsState> emit) {
    emit(SchoolsInitial());
  }

  String _errMsg(Object e) => getAppErrorMessage(e);
}
