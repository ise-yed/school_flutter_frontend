import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:school_flutter_frontend/core/utils/api_provider.dart';
import 'package:school_flutter_frontend/core/utils/app_error.dart';

class ExcelDownloader {
  ExcelDownloader._();

  static Future<String> downloadAndOpen({
    required String endpoint,
    required String fileName,
    Map<String, dynamic>? queryParameters,
  }) async {
    if (kIsWeb) {
      throw AppException(
        AppErrorCode.unknown,
        serverMessage:
            'دانلود مستقیم فایل اکسل در نسخه موبایل پشتیبانی می‌شود.',
      );
    }

    try {
      final response = await apiProvider.get<List<int>>(
        endpoint,
        queryParameters: queryParameters,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(minutes: 2),
        ),
      );

      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'فایل اکسل خالی دریافت شد.',
        );
      }

      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final cleanName = fileName.endsWith('.xlsx')
          ? fileName.replaceAll('.xlsx', '_$timestamp.xlsx')
          : '${fileName}_$timestamp.xlsx';
      final savePath = '${dir.path}/$cleanName';

      final file = File(savePath);
      await file.writeAsBytes(bytes, flush: true);

      final openRes = await OpenFilex.open(
        savePath,
        type:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (openRes.type == ResultType.noAppToOpen) {
        throw AppException(
          AppErrorCode.unknown,
          serverMessage: 'فایل در مسیر موقت ذخیره شد اما اپلیکیشن بازکننده اکسل روی دستگاه یافت نشد.',
        );
      }

      return savePath;
    } on DioException catch (e) {
      throw _extractBytesError(e);
    }
  }

  static AppException _extractBytesError(DioException e) {
    final rawData = e.response?.data;
    if (rawData is List<int> && rawData.isNotEmpty) {
      try {
        final decoded = jsonDecode(utf8.decode(rawData));
        if (decoded is Map<String, dynamic>) {
          final msg = decoded['message']?.toString();
          final errs = decoded['errors'] is Map
              ? Map<String, dynamic>.from(decoded['errors'] as Map)
              : null;
          final baseCode = e.error is AppException
              ? (e.error as AppException).code
              : AppErrorCode.badRequest;
          return AppException(
            baseCode,
            serverMessage: msg,
            serverErrorCode: decoded['error_code']?.toString(),
            errors: errs,
          );
        }
      } catch (_) {}
    }
    if (e.error is AppException) return e.error as AppException;
    return AppException(AppErrorCode.unknown, serverMessage: e.message);
  }
}
