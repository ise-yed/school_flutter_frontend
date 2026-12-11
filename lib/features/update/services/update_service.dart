import 'dart:io';

import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/utils/api_provider.dart';
import '../models/app_version_info.dart';

class UpdateService {
  static const String _versionEndpoint = 'app/version/latest/';

  /// بررسی وجود آپدیت جدید
  /// بازگشت: [AppVersionInfo] اگر نسخه جدیدتری موجود باشد، در غیر این صورت null
  Future<AppVersionInfo?> checkForUpdate() async {
    try {
      final response = await apiProvider.get(_versionEndpoint);
      if (response.statusCode != 200) return null;

      final serverVersion = AppVersionInfo.fromJson(
        response.data as Map<String, dynamic>,
      );
      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuildNumber = int.tryParse(packageInfo.buildNumber) ?? 1;

      if (serverVersion.versionCode > currentBuildNumber) {
        return serverVersion;
      }
      return null;
    } catch (e) {
      // در صورت خطا (شبکه، سرور) بدون crash ادامه می‌دهیم
      return null;
    }
  }

  /// دانلود APK و نصب آن
  /// [apkUrl] آدرس دانلود فایل APK
  /// [onProgress] callback پیشرفت دانلود (۰.۰ تا ۱.۰)
  Future<void> downloadAndInstall(
    String apkUrl,
    void Function(double progress) onProgress,
  ) async {
    // درخواست مجوز نصب از منابع ناشناس
    if (Platform.isAndroid) {
      final installStatus = await Permission.requestInstallPackages.status;
      if (!installStatus.isGranted) {
        final result = await Permission.requestInstallPackages.request();
        if (!result.isGranted) {
          throw Exception('مجوز نصب برنامه داده نشد');
        }
      }
    }

    final tempDir = await getTemporaryDirectory();
    final savePath = '${tempDir.path}/school_app_update.apk';
    final file = File(savePath);
    if (await file.exists()) {
      await file.delete();
    }

    // دانلود با پیشرفت
    await apiProvider.download(
      apkUrl,
      savePath,
      onReceiveProgress: (received, total) {
        if (total > 0) {
          onProgress(received / total);
        }
      },
      options: Options(
        // برای URL های خارجی از token نیاز نیست
        headers: apkUrl.contains('media') ? null : {},
        receiveTimeout: const Duration(minutes: 10),
      ),
    );

    // باز کردن فایل APK برای نصب
    await OpenFilex.open(savePath, type: 'application/vnd.android.package-archive');
  }
}
