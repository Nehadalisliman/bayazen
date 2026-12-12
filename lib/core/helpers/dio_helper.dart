import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e_learning/core/helpers/helper_dio.dart';

/// Old helper kept for the controllers that still call it.
///
/// It no longer talks to a hardcoded host: everything goes through
/// [HelperDio], which reads from Firestore (or from the legacy server when
/// [Backend.useFirestore] is false).
class DioHelper {
  static void init() {
    // Nothing to initialise any more; kept so existing call sites compile.
  }

  static Future<dynamic> getData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
    Map<String, dynamic>? data,
  }) async {
    try {
      return await HelperDio.get(
        endpoint: url,
        data: query ?? data,
        token: token,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> uploadFileDio(String url, File? file) async {
    if (file == null) return;
    await HelperDio.post(
      endpoint: url,
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
      }),
    );
  }
}
