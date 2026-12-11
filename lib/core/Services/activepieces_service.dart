import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';

class ActivepiecesService {
  static const String baseWebhookUrl = 'https://cloud.activepieces.com/api/v1/webhooks';

  // 1) Register New Student
  static Future<Map<String, dynamic>?> registerStudent({
    required String name,
    required String email,
    required String course,
    String? phone,
    String? teacher,
  }) async {
    try {
      final queryParams = {
        'name': name,
        'email': email,
        'course': course,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (teacher != null && teacher.isNotEmpty) 'teacher': teacher,
      };
      
      final uri = Uri.parse('$baseWebhookUrl/WjpsoglqcabQ2HWE6555J/sync').replace(queryParameters: queryParams);
      final response = await http.get(uri);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        if (kDebugMode) print('✅ Activepieces Register Success: $data');
        return data;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Activepieces Register Error: $e');
    }
    return null;
  }

  // 2) Update Student Status
  static Future<Map<String, dynamic>?> updateStudentStatus({
    required String email,
    required String status, // new | notified | enrolled | archived
    String? syncState, // synced | pending
  }) async {
    try {
      final queryParams = {
        'email': email,
        'status': status,
        if (syncState != null) 'sync_state': syncState,
      };

      final uri = Uri.parse('$baseWebhookUrl/E8e0k1f8ihcHSVK3Mj2PI/sync').replace(queryParameters: queryParams);
      final response = await http.get(uri);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        if (kDebugMode) print('✅ Activepieces Update Status Success: $data');
        return data;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Activepieces Update Status Error: $e');
    }
    return null;
  }

  // 3) Pull Enrolled Students
  static Future<Map<String, dynamic>?> pullEnrolledStudents() async {
    try {
      final uri = Uri.parse('$baseWebhookUrl/7GKfEfcXgGA7DsfFHxuVP/sync');
      final response = await http.get(uri);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        if (kDebugMode) print('✅ Activepieces Pull Enrolled Success: $data');
        return data;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Activepieces Pull Enrolled Error: $e');
    }
    return null;
  }

  // Legacy helper for backward compatibility
  static Future<void> sendStudentToAutomation({
    required String name,
    required String email,
    required String course,
  }) async {
    await registerStudent(name: name, email: email, course: course);
  }
}
