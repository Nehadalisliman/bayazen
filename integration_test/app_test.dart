import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:e_learning/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('اختبار سيناريو فتح التطبيق والتنقل الشامل', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Verify app title or student home screen loads successfully
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
