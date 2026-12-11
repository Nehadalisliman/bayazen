import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning/main.dart';

void main() {
  testWidgets('Bayzin App Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that app starts up correctly.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
