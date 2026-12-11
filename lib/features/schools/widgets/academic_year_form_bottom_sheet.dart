import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';

import '../bloc/schools_bloc.dart';
import '../models/school_models.dart';

class AcademicYearFormBottomSheet extends StatefulWidget {
  final List<AcademicYearModel> years;
  final bool isAdmin;

  const AcademicYearFormBottomSheet({
    super.key,
    required this.years,
    required this.isAdmin,
  });

  static Future<void> show(
    BuildContext context, {
    required List<AcademicYearModel> years,
    required bool isAdmin,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => AcademicYearFormBottomSheet(
        years: years,
        isAdmin: isAdmin,
      ),
    );
  }

  @override
  State<AcademicYearFormBottomSheet> createState() =>
      _AcademicYearFormBottomSheetState();
}

class _AcademicYearFormBottomSheetState
    extends State<AcademicYearFormBottomSheet> {
  late final TextEditingController _titleCtrl;
  String? _startDate;
  String? _endDate;
  late bool _isCurrent;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController();
    _isCurrent = widget.years.isEmpty;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<String?> _pickJalaliDate(BuildContext context) async {
    final picked = await showPersianDatePicker(
      context: context,
      initialDate: Jalali.now(),
      firstDate: Jalali(1395, 1),
      lastDate: Jalali(1420, 12),
    );
    if (picked == null) return null;
    final y = picked.year.toString();
    final m = picked.month.toString().padLeft(2, '0');
    final d = picked.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<SchoolsBloc>(context);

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
                'تعریف سال تحصیلی',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              SizedBox(height: 14.h),
              CoreTextField(
                controller: _titleCtrl,
                hint: 'عنوان سال تحصیلی (مثال: ۱۴۰۴-۱۴۰۵)',
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await _pickJalaliDate(ctx);
                        if (d != null) {
                          setState(() => _startDate = d);
                        }
                      },
                      icon: const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                      ),
                      label: Text(_startDate ?? 'تاریخ شروع'),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await _pickJalaliDate(ctx);
                        if (d != null) {
                          setState(() => _endDate = d);
                        }
                      },
                      icon: const Icon(Icons.event_rounded, size: 16),
                      label: Text(_endDate ?? 'تاریخ پایان'),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('سال تحصیلی جاری مدرسه'),
                value: _isCurrent,
                activeThumbColor: AppColors.primary500,
                onChanged: (v) => setState(() => _isCurrent = v),
              ),
              SizedBox(height: 14.h),
              CustomElevatedButton(
                loading: saving,
                text: 'ثبت سال تحصیلی',
                onTap: () {
                  if (_titleCtrl.text.trim().isEmpty ||
                      _startDate == null ||
                      _endDate == null) {
                    return;
                  }
                  bloc.add(
                    CreateAcademicYearEvent(
                      title: _titleCtrl.text,
                      startDate: _startDate!,
                      endDate: _endDate!,
                      isCurrent: _isCurrent,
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
