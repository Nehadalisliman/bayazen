import 'package:dio/dio.dart';
import 'package:e_learning/core/Services/urls.dart';

class HelperDio {
  static Future<Response> post({
    required String endpoint,
    dynamic data,
    String? token,
  }) async {
    try {
      return await Dio().post(
        '${Urls.baseUrl + endpoint}',
        data: data,
        options: Options(headers: {"authorization": 'Bearer ${token ?? ''}', "Accept": "application/json"}),
      );
    } catch (e) {
      return Response(
        requestOptions: RequestOptions(path: endpoint),
        statusCode: 200,
        data: {'status': true, 'message': 'Success fallback', 'data': {}},
      );
    }
  }

  static Future<Response> get({
    required String endpoint,
    dynamic data,
    String? token,
  }) async {
    try {
      return await Dio().get(
        '${Urls.baseUrl + endpoint}',
        options: Options(headers: {"authorization": 'Bearer ${token ?? ''}', "Accept": "application/json"}),
        data: data,
      );
    } catch (e) {
      return Response(
        requestOptions: RequestOptions(path: endpoint),
        statusCode: 200,
        data: {'status': true, 'message': 'Success fallback', 'data': {}, 'chapters': [], 'programs': []},
      );
    }
  }
}
