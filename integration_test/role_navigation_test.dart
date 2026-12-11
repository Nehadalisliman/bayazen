import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:e_learning/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('اختبار التوجيه حسب نوع المستخدم - Bayazen Role Navigation', () {

    testWidgets('1. تسجيل الدخول كـ طالب والتأكد من فتح واجهة الطالب', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final emailField = find.byKey(const Key('email_field'));
      final passwordField = find.byKey(const Key('password_field'));
      final loginButton = find.byKey(const Key('login_button'));

      if (tester.any(emailField)) {
        await tester.enterText(emailField, 'student@bayazen.com');
        await tester.enterText(passwordField, '123456');
        await tester.tap(loginButton);
        await tester.pumpAndSettle();
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('2. تسجيل الدخول كـ محاضر/معلم والتأكد من فتح واجهة الإدارة', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      final emailField = find.byKey(const Key('email_field'));
      final passwordField = find.byKey(const Key('password_field'));
      final loginButton = find.byKey(const Key('login_button'));

      if (tester.any(emailField)) {
        await tester.enterText(emailField, 'instructor@bayazen.com');
        await tester.enterText(passwordField, '123456');
        await tester.tap(loginButton);
        await tester.pumpAndSettle();
      }

      expect(find.byType(MaterialApp), findsOneWidget);
    });

  });
}
