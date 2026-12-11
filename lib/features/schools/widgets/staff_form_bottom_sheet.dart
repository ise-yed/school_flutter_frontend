import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/dropdown.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/main_textfield.dart';
import 'package:toastification/toastification.dart';

import '../bloc/schools_bloc.dart';
import '../models/school_models.dart';

class StaffFormBottomSheet extends StatefulWidget {
  final StaffMemberModel? existing;
  final bool isAdmin;

  const StaffFormBottomSheet({
    super.key,
    this.existing,
    required this.isAdmin,
  });

  static Future<void> show(
    BuildContext context, {
    StaffMemberModel? existing,
    required bool isAdmin,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) => StaffFormBottomSheet(
        existing: existing,
        isAdmin: isAdmin,
      ),
    );
  }

  @override
  State<StaffFormBottomSheet> createState() => _StaffFormBottomSheetState();
}

class _StaffFormBottomSheetState extends State<StaffFormBottomSheet> {
  late final TextEditingController _userCtrl;
  late final TextEditingController _passCtrl;
  late final TextEditingController _fNameCtrl;
  late final TextEditingController _lNameCtrl;
  late final TextEditingController _phoneCtrl;
  late String _selectedRole;
  late bool _isActive;

  final List<FilterModel> _roleFilterList = [
    FilterModel(name: 'معلم', code: 1),
    FilterModel(name: 'کادر آموزشی / ادمین', code: 2),
  ];

  @override
  void initState() {
    super.initState();
    _userCtrl = TextEditingController(text: widget.existing?.username ?? '');
    _passCtrl = TextEditingController();
    _fNameCtrl = TextEditingController(text: widget.existing?.firstName ?? '');
    _lNameCtrl = TextEditingController(text: widget.existing?.lastName ?? '');
    _phoneCtrl =
        TextEditingController(text: widget.existing?.phoneNumber ?? '');
    _selectedRole = widget.existing?.role ?? 'TEACHER';
    _isActive = widget.existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _fNameCtrl.dispose();
    _lNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<SchoolsBloc>(context);
    final currentRoleTitle =
        _selectedRole == 'SCHOOL_ADMIN' ? 'کادر آموزشی / ادمین' : 'معلم';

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
                widget.existing == null
                    ? 'افزودن معلم یا کادر آموزشی'
                    : 'ویرایش مشخصات کادر / معلم',
                style: Theme.of(ctx).textTheme.headlineMedium,
              ),
              SizedBox(height: 16.h),
              DropdownWidget(
                hintText: 'نقش کاربر',
                enableSearch: false,
                defaultTitle: currentRoleTitle,
                dataList: _roleFilterList,
                onChanged: (item) {
                  setState(() {
                    _selectedRole =
                        item?.code == 2 ? 'SCHOOL_ADMIN' : 'TEACHER';
                  });
                },
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: CoreTextField(
                      controller: _fNameCtrl,
                      hint: 'نام',
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CoreTextField(
                      controller: _lNameCtrl,
                      hint: 'نام خانوادگی',
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _userCtrl,
                hint: 'نام کاربری (انگلیسی)',
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _passCtrl,
                obscure: true,
                hint: widget.existing == null
                    ? 'رمز عبور (حداقل ۶ کاراکتر)'
                    : 'رمز عبور جدید (در صورت عدم تغییر خالی بگذارید)',
              ),
              SizedBox(height: 12.h),
              CoreTextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                hint: 'شماره موبایل (اختیاری)',
              ),
              if (widget.existing != null)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('حساب کاربری فعال باشد'),
                  value: _isActive,
                  activeThumbColor: AppColors.primary500,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              SizedBox(height: 20.h),
              CustomElevatedButton(
                loading: saving,
                text: widget.existing == null
                    ? 'ایجاد کاربر'
                    : 'ذخیره تغییرات',
                onTap: () {
                  if (_userCtrl.text.trim().isEmpty) return;
                  if (widget.existing == null && _passCtrl.text.length < 6) {
                    showCustomSnackBar(
                      context: ctx,
                      title: 'خطا',
                      content:
                          'رمز عبور برای کاربر جدید الزامی است (حداقل ۶ کاراکتر).',
                      status: ToastificationType.warning,
                    );
                    return;
                  }
                  bloc.add(
                    SaveStaffMemberEvent(
                      existingId: widget.existing?.id,
                      username: _userCtrl.text,
                      password: _passCtrl.text,
                      firstName: _fNameCtrl.text,
                      lastName: _lNameCtrl.text,
                      phoneNumber: _phoneCtrl.text,
                      role: _selectedRole,
                      isActive: _isActive,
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
