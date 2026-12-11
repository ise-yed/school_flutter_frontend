import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../models/app_version_info.dart';
import '../services/update_service.dart';

/// دیالوگ اعلان بروزرسانی برنامه
/// اگر [versionInfo.isForceUpdate] برابر true باشد، دیالوگ قابل بستن نیست
class UpdateDialog extends StatefulWidget {
  final AppVersionInfo versionInfo;

  const UpdateDialog({super.key, required this.versionInfo});

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  final UpdateService _updateService = UpdateService();

  _DownloadState _state = _DownloadState.idle;
  double _progress = 0.0;
  String? _errorMessage;

  Future<void> _startDownload() async {
    final apkUrl = widget.versionInfo.apkDownloadUrl;
    if (apkUrl == null || apkUrl.isEmpty) {
      setState(() {
        _errorMessage = 'لینک دانلود موجود نیست. لطفاً با پشتیبانی تماس بگیرید.';
      });
      return;
    }

    setState(() {
      _state = _DownloadState.downloading;
      _progress = 0.0;
      _errorMessage = null;
    });

    try {
      await _updateService.downloadAndInstall(apkUrl, (progress) {
        if (mounted) {
          setState(() => _progress = progress);
        }
      });
      if (mounted) {
        setState(() => _state = _DownloadState.done);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _DownloadState.error;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isForce = widget.versionInfo.isForceUpdate;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return PopScope(
      canPop: !isForce && _state != _DownloadState.downloading,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        backgroundColor: Theme.of(context).cardColor,
        contentPadding: EdgeInsets.all(24.w),
        titlePadding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 0),
        title: Row(
          children: [
            Icon(Icons.system_update_rounded, color: primaryColor, size: 28.sp),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                'بروزرسانی جدید موجود است',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12.h),
            // نسخه جدید
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'نسخه جدید:',
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey),
                  ),
                  Text(
                    'v${widget.versionInfo.versionName}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            // یادداشت‌های انتشار
            if (widget.versionInfo.releaseNotes.isNotEmpty) ...[
              SizedBox(height: 14.h),
              Text(
                'تغییرات این نسخه:',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                widget.versionInfo.releaseNotes,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[700], height: 1.6),
              ),
            ],

            SizedBox(height: 20.h),

            // نوار پیشرفت دانلود
            if (_state == _DownloadState.downloading) ...[
              Text(
                'در حال دانلود... ${(_progress * 100).toStringAsFixed(0)}٪',
                style: TextStyle(fontSize: 12.sp, color: primaryColor),
              ),
              SizedBox(height: 8.h),
              LinearProgressIndicator(
                value: _progress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                borderRadius: BorderRadius.circular(4.r),
                minHeight: 8.h,
              ),
              SizedBox(height: 8.h),
            ],

            // پیام خطا
            if (_errorMessage != null) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(fontSize: 12.sp, color: Colors.red),
                ),
              ),
            ],

            // پیام موفقیت
            if (_state == _DownloadState.done) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'دانلود کامل شد. صفحه نصب باید باز شود.',
                        style: TextStyle(fontSize: 12.sp, color: Colors.green[700]),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(height: 20.h),

            // دکمه‌ها
            Row(
              children: [
                // دکمه «بعداً» — فقط اگر force update نباشد و در حال دانلود نباشیم
                if (!isForce && _state != _DownloadState.downloading)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        'بعداً',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ),
                if (!isForce && _state != _DownloadState.downloading)
                  SizedBox(width: 10.w),

                // دکمه اصلی دانلود/نصب
                Expanded(
                  flex: isForce ? 1 : 1,
                  child: ElevatedButton(
                    onPressed: _state == _DownloadState.downloading
                        ? null
                        : _state == _DownloadState.done
                            ? () => Navigator.of(context).pop()
                            : _startDownload,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _state == _DownloadState.done
                          ? 'بستن'
                          : _state == _DownloadState.error
                              ? 'تلاش دوباره'
                              : 'دانلود و نصب',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // پیام بروزرسانی اجباری
            if (isForce) ...[
              SizedBox(height: 10.h),
              Center(
                child: Text(
                  'این بروزرسانی اجباری است و برای استفاده از برنامه ضروری است',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.orange[700],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _DownloadState { idle, downloading, done, error }
