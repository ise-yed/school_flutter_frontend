import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:school_flutter_frontend/core/constants/app_setting.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';
import 'package:school_flutter_frontend/core/widgets/main_button.dart';
import 'package:school_flutter_frontend/core/widgets/reminders_appbar_widget.dart';
import 'package:flutter/widgets.dart' as ui;

import '../../update/models/app_version_info.dart';
import '../../update/services/update_service.dart';

class UpdateScreen extends StatefulWidget {
  const UpdateScreen({
    super.key,
    this.hasUpdate = false,
    this.showBack = true,
  });

  final bool hasUpdate;
  final bool showBack;

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final UpdateService _updateService = UpdateService();

  bool _isLoading = true;
  AppVersionInfo? _availableUpdate;
  String _currentVersion = appVersion;
  String _currentBuildNumber = appBuildVersion;

  // Download state
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _errorMessage;
  bool _isDownloaded = false;

  @override
  void initState() {
    super.initState();
    _initAndCheckUpdate();
  }

  Future<void> _initAndCheckUpdate() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final info = await PackageInfo.fromPlatform();
      _currentVersion = info.version;
      _currentBuildNumber = info.buildNumber;
    } catch (_) {
      _currentVersion = appVersion;
      _currentBuildNumber = appBuildVersion;
    }

    try {
      final update = await _updateService.checkForUpdate();
      if (mounted) {
        setState(() {
          _availableUpdate = update;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _availableUpdate = null;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _downloadAndInstall() async {
    final apkUrl = _availableUpdate?.apkDownloadUrl;
    if (apkUrl == null || apkUrl.isEmpty) {
      setState(() {
        _errorMessage = 'لینک مستقیم دانلود برای این نسخه ثبت نشده است.';
      });
      return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
      _errorMessage = null;
    });

    try {
      await _updateService.downloadAndInstall(apkUrl, (progress) {
        if (mounted) {
          setState(() {
            _downloadProgress = progress;
          });
        }
      });

      if (mounted) {
        setState(() {
          _isDownloading = false;
          _isDownloaded = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isRTL = Directionality.of(context) == ui.TextDirection.rtl;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            RemindersAppbarWidget(
              title: "update_title",
              leadingIcon: widget.showBack
                  ? GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: RotatedBox(
                        quarterTurns: isRTL ? 0 : 2,
                        child: SvgPicture.asset(
                          "assets/icons/arrow-right.svg",
                          width: 24.w,
                          height: 24.h,
                          colorFilter: ColorFilter.mode(
                            Theme.of(context).colorScheme.onSurface,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox(width: 24),
            ),
            if (_isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary500),
                ),
              )
            else if (_availableUpdate != null)
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 40.h),
                      SvgPicture.asset(
                        "assets/icons/reload.svg",
                        height: 80.h,
                        width: 80.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.yellowText,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        "${"current_version".tr()} (Build $_currentBuildNumber) $_currentVersion",
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                              fontSize: 13.sp,
                            ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        "new_version_available".tr(),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary500.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          "نسخه جدید: v${_availableUpdate!.versionName} (Build ${_availableUpdate!.versionCode})",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary500,
                          ),
                        ),
                      ),
                      if (_availableUpdate!.releaseNotes.isNotEmpty) ...[
                        SizedBox(height: 20.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "تغییرات این نسخه:",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                _availableUpdate!.releaseNotes,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey[700],
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 25.h),
                      if (_isDownloading) ...[
                        Text(
                          'در حال دریافت فایل APK... ${(_downloadProgress * 100).toStringAsFixed(0)}٪',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary500,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        LinearProgressIndicator(
                          value: _downloadProgress,
                          backgroundColor: Colors.grey[200],
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary500,
                          ),
                          borderRadius: BorderRadius.circular(6.r),
                          minHeight: 8.h,
                        ),
                        SizedBox(height: 15.h),
                      ],
                      if (_errorMessage != null) ...[
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.red,
                            ),
                          ),
                        ),
                        SizedBox(height: 15.h),
                      ],
                      if (_isDownloaded) ...[
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20.sp,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  'دانلود با موفقیت پایان یافت. پنجره نصب باز شد.',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.green[800],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 15.h),
                      ],
                      CustomElevatedButton(
                        onTap: _isDownloading
                            ? () {}
                            : () => _downloadAndInstall(),
                        text: _isDownloading
                            ? "در حال دریافت..."
                            : _isDownloaded
                                ? "نصب مجدد فایل دانلودشده"
                                : "update".tr(),
                      ),
                      SizedBox(height: 30.h),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 93.h),
                      SvgPicture.asset(
                        "assets/icons/check-circle.svg",
                        height: 82.h,
                        width: 82.w,
                        colorFilter: const ColorFilter.mode(
                          AppColors.greenUpdate,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(height: 25.h),
                      Text(
                        "${"current_version".tr()} (Build $_currentBuildNumber) $_currentVersion",
                        style: Theme.of(context).textTheme.titleSmall!.copyWith(
                              fontSize: 12.75.sp,
                            ),
                      ),
                      SizedBox(height: 12.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18.w),
                        child: Text(
                          "your_app_is_uptodate".tr(),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium!,
                        ),
                      ),
                      const Spacer(),
                      CustomElevatedButton(
                        borderColor: Theme.of(context).colorScheme.primary,
                        buttonColor: Theme.of(context).scaffoldBackgroundColor,
                        textStyle: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                        onTap: _initAndCheckUpdate,
                        text: "بررسی مجدد",
                      ),
                      SizedBox(height: 12.h),
                      if (widget.showBack)
                        CustomElevatedButton(
                          borderColor: Colors.grey.shade300,
                          buttonColor:
                              Theme.of(context).scaffoldBackgroundColor,
                          textStyle: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                color: Colors.grey[600],
                              ),
                          onTap: () {
                            Navigator.pop(context);
                          },
                          text: "back".tr(),
                        ),
                      SizedBox(height: 31.h),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
