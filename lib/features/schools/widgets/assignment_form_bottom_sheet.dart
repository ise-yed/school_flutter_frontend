import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:toastification/toastification.dart';

import '../bloc/schools_bloc.dart';
import '../models/school_models.dart';

class AssignmentFormBottomSheet extends StatefulWidget {
  final List<StaffMemberModel> staff;
  final List<ClassroomModel> classrooms;
  final bool isAdmin;

  const AssignmentFormBottomSheet({
    super.key,
    required this.staff,
    required this.classrooms,
    required this.isAdmin,
  });

  static Future<void> show(
    BuildContext context, {
    required List<StaffMemberModel> staff,
    required List<ClassroomModel> classrooms,
    required bool isAdmin,
  }) async {
    final teachers = staff.where((s) => s.role == 'TEACHER').toList();
    if (teachers.isEmpty || classrooms.isEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'پیش‌نیاز برنامه کلاسی',
        content: 'ابتدا حداقل یک معلم و یک کلاس فعال تعریف کنید.',
        status: ToastificationType.warning,
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => AssignmentFormBottomSheet(
        staff: staff,
        classrooms: classrooms,
        isAdmin: isAdmin,
      ),
    );
  }

  @override
  State<AssignmentFormBottomSheet> createState() =>
      _AssignmentFormBottomSheetState();
}

class _AssignmentFormBottomSheetState extends State<AssignmentFormBottomSheet> {
  late final TextEditingController _subjectCtrl;
  int? _selectedTeacherId;
  int? _selectedClassroomId;
  int? _selectedDayOfWeek;
  int _selectedSession = 1;

  @override
  void initState() {
    super.initState();
    _subjectCtrl = TextEditingController();
    final teachers =
        widget.staff.where((s) => s.role == 'TEACHER').toList();
    _selectedTeacherId = teachers.firstOrNull?.id;
    _selectedClassroomId = widget.classrooms.firstOrNull?.id;
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teachers =
        widget.staff.where((s) => s.role == 'TEACHER').toList();
    final bloc = BlocProvider.of<SchoolsBloc>(context);

    final teacherFilterList = teachers
        .map((t) => FilterModel(name: t.fullName, code: t.id))
        .toList();
    final classroomFilterList = widget.classrooms
        .map((c) => FilterModel(name: c.name, code: c.id))
        .toList();
    final dayFilterList = <FilterModel>[
      FilterModel(name: 'همه روزها', code: -1),
      ...TeacherAssignmentModel.persianWeekDays.entries.map(
        (e) => FilterModel(name: e.value, code: e.key),
      ),
    ];
    final sessionFilterList = List.generate(
      6,
      (i) => FilterModel(name: 'زنگ ${i + 1}', code: i + 1),
    );

    final currentDayTitle = _selectedDayOfWeek == null
        ? 'همه روزها'
        : (TeacherAssignmentModel.persianWeekDays[_selectedDayOfWeek] ??
            'همه روزها');
    final currentSessionTitle = 'زنگ $_selectedSession';

    return BlocConsumer<SchoolsBloc, SchoolsState>(
      listener: (ctx, state) {
        if (state is SchoolsActionSuccessState) {
          Navigator.pop(ctx);
        }
      },
      builder: (ctx, state) {
        final saving = state is SchoolsActionLoadingState;

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تخصیص معلم و زنگ به کلاس',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              SizedBox(height: 16.h),
              DropdownWidget(
                hintText: 'انتخاب معلم',
                defaultTitle: teachers
                    .where((t) => t.id == _selectedTeacherId)
                    .map((t) => t.fullName)
                    .firstOrNull,
                dataList: teacherFilterList,
                onChanged: (item) =>
                    setState(() => _selectedTeacherId = item?.code),
              ),
              SizedBox(height: 12.h),
              DropdownWidget(
                hintText: 'انتخاب کلاس',
                defaultTitle: widget.classrooms
                    .where((c) => c.id == _selectedClassroomId)
                    .map((c) => c.name)
                    .firstOrNull,
                dataList: classroomFilterList,
                onChanged: (item) =>
                    setState(() => _selectedClassroomId = item?.code),
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _subjectCtrl,
                hint: 'نام درس (مثال: ریاضی)',
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: DropdownWidget(
                      hintText: 'روز هفته',
                      enableSearch: false,
                      defaultTitle: currentDayTitle,
                      dataList: dayFilterList,
                      onChanged: (item) {
                        setState(() {
                          _selectedDayOfWeek =
                              (item == null || item.code == -1)
                                  ? null
                                  : item.code;
                        });
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: DropdownWidget(
                      hintText: 'شماره زنگ',
                      enableSearch: false,
                      defaultTitle: currentSessionTitle,
                      dataList: sessionFilterList,
                      onChanged: (item) {
                        if (item != null) {
                          setState(() => _selectedSession = item.code);
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                loading: saving,
                text: 'ثبت در برنامه کلاسی',
                onTap: () {
                  if (_subjectCtrl.text.trim().isEmpty ||
                      _selectedTeacherId == null ||
                      _selectedClassroomId == null) {
                    return;
                  }
                  bloc.add(
                    CreateTeacherAssignmentEvent(
                      teacherId: _selectedTeacherId!,
                      classroomId: _selectedClassroomId!,
                      subjectName: _subjectCtrl.text,
                      dayOfWeek: _selectedDayOfWeek,
                      sessionNumber: _selectedSession,
                      isAdmin: widget.isAdmin,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
