import 'package:dio/dio.dart';
import 'package:e_learning/core/Services/backend_config.dart';
import 'package:e_learning/core/Services/firestore_api.dart';

/// The single place the app talks to a backend.
///
/// With [Backend.useFirestore] on (the default) everything is served from
/// Firestore through [FirestoreApi]; with it off the same calls go to the old
/// server at [Backend.legacyBaseUrl].
///
/// Failures are never swallowed here: an unreachable server or a failed query
/// throws, so the caller can fall back or show a readable error instead of
/// rendering an empty list that looks like "no content".
class HelperDio {
  const HelperDio._();

  static Map<String, dynamic> _params(dynamic data) {
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    return <String, dynamic>{};
  }

  static Future<Response> post({
    required String endpoint,
    dynamic data,
    String? token,
  }) async {
    if (Backend.useFirestore) {
      return FirestoreApi.post(endpoint, data);
    }
    return Dio().post(
      '${Backend.legacyBaseUrl}$endpoint',
      data: data,
      options: Options(headers: {
        'authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      }),
    );
  }

  static Future<Response> get({
    required String endpoint,
    dynamic data,
    String? token,
  }) async {
    final params = _params(data);
    if (Backend.useFirestore) {
      return FirestoreApi.get(endpoint, params);
    }
    // Query parameters, not a GET body: the server ignored the body, which is
    // why paging parameters never reached it.
    return Dio().get(
      '${Backend.legacyBaseUrl}$endpoint',
      queryParameters: params,
      options: Options(headers: {
        'authorization': 'Bearer ${token ?? ''}',
        'Accept': 'application/json',
      }),
    );
  }
}
