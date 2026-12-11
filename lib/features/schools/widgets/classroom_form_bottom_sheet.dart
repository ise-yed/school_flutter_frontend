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

class ClassroomFormBottomSheet extends StatefulWidget {
  final ClassroomModel? classroom;
  final List<AcademicYearModel> years;
  final List<GradeModel> grades;
  final bool isAdmin;

  const ClassroomFormBottomSheet({
    super.key,
    this.classroom,
    required this.years,
    required this.grades,
    required this.isAdmin,
  });

  static Future<void> show(
    BuildContext context, {
    ClassroomModel? classroom,
    required List<AcademicYearModel> years,
    required List<GradeModel> grades,
    required bool isAdmin,
  }) async {
    final bool isEdit = classroom != null;
    if (!isEdit && (years.isEmpty || grades.isEmpty)) {
      showCustomSnackBar(
        context: context,
        title: 'پیش‌نیاز ساختار آموزشی',
        content: 'لطفاً ابتدا حداقل یک سال تحصیلی و یک پایه تعریف کنید.',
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
      builder: (ctx) => ClassroomFormBottomSheet(
        classroom: classroom,
        years: years,
        grades: grades,
        isAdmin: isAdmin,
      ),
    );
  }

  @override
  State<ClassroomFormBottomSheet> createState() =>
      _ClassroomFormBottomSheetState();
}

class _ClassroomFormBottomSheetState extends State<ClassroomFormBottomSheet> {
  late final TextEditingController _nameCtrl;
  int? _selectedYearId;
  int? _selectedGradeId;

  bool get _isEdit => widget.classroom != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.classroom?.name ?? '');
    _selectedYearId = widget.classroom?.academicYear ??
        widget.years
            .firstWhere(
              (y) => y.isCurrent,
              orElse: () => widget.years.firstOrNull ?? widget.years.first,
            )
            .id;
    _selectedGradeId =
        widget.classroom?.grade ?? widget.grades.firstOrNull?.id;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<SchoolsBloc>(context);
    final yearFilterList = widget.years
        .map((y) => FilterModel(name: y.title, code: y.id))
        .toList();
    final gradeFilterList = widget.grades
        .map((g) => FilterModel(name: g.title, code: g.id))
        .toList();

    return BlocConsumer<SchoolsBloc, SchoolsState>(
      listener: (ctx, state) {
        if (state is SchoolsActionSuccessState) {
          Navigator.pop(ctx);
        }
      },
      builder: (ctx, state) {
        final saving = state is SchoolsActionLoadingState;

        return Padding(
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
                _isEdit
                    ? 'ویرایش کلاس «${widget.classroom!.name}»'
                    : 'تعریف کلاس جدید',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              SizedBox(height: 16.h),
              DropdownWidget(
                hintText: 'انتخاب سال تحصیلی',
                enableSearch: false,
                defaultTitle: widget.years
                    .where((y) => y.id == _selectedYearId)
                    .map((y) => y.title)
                    .firstOrNull,
                dataList: yearFilterList,
                onChanged: (item) =>
                    setState(() => _selectedYearId = item?.code),
              ),
              SizedBox(height: 12.h),
              DropdownWidget(
                hintText: 'انتخاب پایه تحصیلی',
                enableSearch: false,
                defaultTitle: widget.grades
                    .where((g) => g.id == _selectedGradeId)
                    .map((g) => g.title)
                    .firstOrNull,
                dataList: gradeFilterList,
                onChanged: (item) =>
                    setState(() => _selectedGradeId = item?.code),
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _nameCtrl,
                hint: 'نام کلاس (مثال: هفتم الف)',
              ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                loading: saving,
                text: _isEdit ? 'ذخیره تغییرات' : 'ثبت کلاس',
                onTap: () {
                  if (_nameCtrl.text.trim().isEmpty ||
                      _selectedYearId == null ||
                      _selectedGradeId == null) {
                    return;
                  }
                  if (_isEdit) {
                    bloc.add(
                      UpdateClassroomEvent(
                        classroomId: widget.classroom!.id,
                        academicYearId: _selectedYearId!,
                        gradeId: _selectedGradeId!,
                        name: _nameCtrl.text.trim(),
                        isAdmin: widget.isAdmin,
                      ),
                    );
                  } else {
                    bloc.add(
                      CreateClassroomEvent(
                        academicYearId: _selectedYearId!,
                        gradeId: _selectedGradeId!,
                        name: _nameCtrl.text.trim(),
                        isAdmin: widget.isAdmin,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
