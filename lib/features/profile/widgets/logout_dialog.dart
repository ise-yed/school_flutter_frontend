import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:school_flutter_frontend/core/utils/navigator.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/reminders_appbar_widget.dart';
import 'package:school_flutter_frontend/features/auth/bloc/auth_bloc.dart';
import 'package:school_flutter_frontend/features/auth/screens/login.dart';
import 'package:school_flutter_frontend/core/utils/session_reset.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = BlocProvider.of<AuthBloc>(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current is LogoutSuccess || current is LogoutError,
      listener: (context, state) {
        if (state is LogoutSuccess || state is LogoutError) {
          resetAllSessionState(context);
          goScreen(
            context: context,
            screen: const LoginScreen(),
            closeAllScreen: true,
          );
        }
      },
      buildWhen: (previous, current) =>
          current is LogoutLoading ||
          current is LogoutSuccess ||
          current is LogoutError,
      builder: (context, state) {
        final isLoading = state is LogoutLoading;

        return Container(
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
          ),
          height: 269.h,
          padding: EdgeInsets.only(bottom: 23.h, right: 24.w, left: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              RemindersAppbarWidget(
                horizontalPadding: 0,
                title: "logout".tr(),
                trailingIcon: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: SvgPicture.asset(
                    "assets/icons/remove.svg",
                    width: 24.w,
                    height: 24.h,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 26.h),
              Text(
                "log_out_des".tr(),
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
              SizedBox(height: 54.h),
              Row(
                children: [
                  Expanded(
                    child: CustomElevatedButton(
                      textStyle: Theme.of(context).textTheme.headlineMedium!
                          .copyWith(
                            fontSize: 12.75.sp,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                      onTap: () {
                        Navigator.pop(context);
                      },
                      text: "cancel".tr(),
                      buttonColor: Theme.of(context).colorScheme.surfaceTint,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomElevatedButton(
                      loading: isLoading,
                      textStyle: Theme.of(context).textTheme.headlineMedium!
                          .copyWith(
                            fontSize: 12.75.sp,
                            color: Theme.of(context)
                                .colorScheme
                                .onInverseSurface,
                          ),
                      buttonColor: Theme.of(context)
                          .colorScheme
                          .tertiaryFixedDim,
                      onTap: () {
                        authBloc.add(LogoutEvent());
                      },
                      text: "logout".tr(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
