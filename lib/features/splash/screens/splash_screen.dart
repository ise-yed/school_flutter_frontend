import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:school_flutter_frontend/core/constants/app_constants.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/utils/app_error.dart';
import 'package:school_flutter_frontend/core/utils/navigator.dart';
import 'package:school_flutter_frontend/core/utils/network_connection.dart';
import 'package:school_flutter_frontend/core/utils/session_reset.dart';
import 'package:school_flutter_frontend/core/utils/snakbar.dart';
import 'package:school_flutter_frontend/core/widgets/global_error_section.dart';
import 'package:school_flutter_frontend/features/auth/screens/login.dart';
import 'package:school_flutter_frontend/features/onboarding/screens/onboarding_screen.dart';
import 'package:school_flutter_frontend/features/profile/bloc/profile_bloc.dart';
import 'package:school_flutter_frontend/features/root/root_screen.dart';
import 'package:school_flutter_frontend/features/update/services/update_service.dart';
import 'package:school_flutter_frontend/features/update/widgets/update_dialog.dart';
import 'package:toastification/toastification.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  StreamSubscription<bool>? _networkSub;
  bool _waitingForRetry = false;
  bool _isCheckingFlow = false;
  String? _retryErrorMessage;

  @override
  void initState() {
    super.initState();
    _listenToNetworkRestore();
    _startFlow(initialDelay: true);
  }

  @override
  void dispose() {
    _networkSub?.cancel();
    super.dispose();
  }

  void _listenToNetworkRestore() {
    _networkSub = NetworkManager.internetStatusStream.listen((hasNet) {
      if (hasNet && _waitingForRetry && !_isCheckingFlow && mounted) {
        _startFlow(initialDelay: false);
      }
    });
  }

  Future<void> _startFlow({required bool initialDelay}) async {
    if (_isCheckingFlow) return;
    _isCheckingFlow = true;

    if (mounted && (_waitingForRetry || _retryErrorMessage != null)) {
      setState(() {
        _waitingForRetry = false;
        _retryErrorMessage = null;
      });
    }

    if (initialDelay) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
    }

    // ۱. بررسی آپدیت اجباری (در صورت قطعی اینترنت بدون کرش رد می‌شود)
    try {
      final updateService = UpdateService();
      final versionInfo = await updateService.checkForUpdate();
      if (versionInfo != null && versionInfo.isForceUpdate) {
        _isCheckingFlow = false;
        if (!mounted) return;
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => UpdateDialog(versionInfo: versionInfo),
        );
        return;
      }
    } catch (_) {}

    if (!mounted) return;

    // ۲. بررسی Onboarding
    final bool onboardingSeen =
        prefs.getBool(AppConstants.isOnboardingSeen) ?? false;

    if (!onboardingSeen) {
      _isCheckingFlow = false;
      goScreen(
        context: context,
        screen: const OnboardingsScreen(),
        closeAllScreen: true,
      );
      return;
    }

    // ۳. اگر توکن ذخیره نشده، مستقیم به صفحه لاگین برو
    if (!isLogin.value) {
      _isCheckingFlow = false;
      goScreen(
        context: context,
        screen: const LoginScreen(),
        closeAllScreen: true,
      );
      return;
    }

    // ۴. اعتبارسنجی توکن و دریافت آخرین اطلاعات کاربر از /api/v1/accounts/me/
    context.read<ProfileBloc>().add(GetCurrentUserEvent());
  }

  Future<void> _handleAuthInvalid(String message) async {
    await clearUserSession();
    if (!mounted) return;
    resetAllSessionState(context);
    if (message.isNotEmpty) {
      showCustomSnackBar(
        context: context,
        title: 'نیاز به ورود مجدد',
        content: message,
        status: ToastificationType.warning,
      );
    }
    goScreen(
      context: context,
      screen: const LoginScreen(),
      closeAllScreen: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocListener<ProfileBloc, ProfileState>(
          listenWhen: (previous, current) =>
              current is GetCurrentUserSuccess ||
              current is GetCurrentUserError,
          listener: (context, state) async {
            _isCheckingFlow = false;

            if (state is GetCurrentUserSuccess) {
              final role = state.user.role ?? '';
              if (role.isNotEmpty) {
                goScreen(
                  context: context,
                  screen: const RootScreen(),
                  closeAllScreen: true,
                );
              } else {
                await _handleAuthInvalid('نقش کاربری شما معتبر نیست.');
              }
            } else if (state is GetCurrentUserError) {
              final code = state.errorCode;
              // ۴۰۱ (توکن منقضی/کاربر غیرفعال) یا ۴۰۳ (مدرسه غیرفعال) -> خروج و هدایت به لاگین
              if (code == AppErrorCode.unauthorized ||
                  code == AppErrorCode.forbidden) {
                await _handleAuthInvalid(state.message);
                return;
              }

              // قطعی اینترنت یا خطای موقت سرور -> ماندن در اسپلش و انتظار برای وصل شدن نت یا تلاش مجدد
              if (mounted) {
                setState(() {
                  _waitingForRetry = true;
                  _retryErrorMessage = state.message;
                });
              }
            }
          },
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    !isThemeLight.value
                        ? "assets/logo/logo_dark.svg"
                        : "assets/logo/logo_light.svg",
                    height: 110.h,
                    width: 110.w,
                  ),
                  SizedBox(height: 28.h),
                  if (_waitingForRetry)
                    GlobalErrorSection(
                      message: _retryErrorMessage ?? 'خطا در برقراری ارتباط با سرور. پس از اتصال اینترنت به‌صورت خودکار تلاش می‌شود.',
                      onRetry: () => _startFlow(initialDelay: false),
                    )
                  else
                    const CircularProgressIndicator(
                      color: AppColors.primary500,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
