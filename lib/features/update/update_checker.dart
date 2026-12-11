import 'package:flutter/material.dart';
import 'package:school_flutter_frontend/features/update/services/update_service.dart';
import 'package:school_flutter_frontend/features/update/widgets/update_dialog.dart';

/// بررسی آپدیت و نمایش دیالوگ در صورت وجود نسخه جدید
Future<void> checkAndShowUpdateDialog(BuildContext context) async {
  try {
    final updateService = UpdateService();
    final versionInfo = await updateService.checkForUpdate();

    if (versionInfo == null) return; // نسخه به‌روز است

    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: !versionInfo.isForceUpdate,
      builder: (_) => UpdateDialog(versionInfo: versionInfo),
    );
  } catch (_) {
    // خطاهای شبکه را نادیده می‌گیریم تا تجربه کاربری خراب نشود
  }
}
