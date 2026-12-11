import 'package:flutter/material.dart';
import 'package:school_flutter_frontend/core/themes/app_colors.dart';

Future<bool> showConfirmDeleteDialog({
  required BuildContext context,
  required String title,
  required String content,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (dlgCtx) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dlgCtx, false),
          child: const Text('انصراف'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dlgCtx, true),
          child: const Text('حذف', style: TextStyle(color: AppColors.error)),
        ),
      ],
    ),
  );
  return res == true;
}
