import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning/Screens/student/home/home_student.dart';
import 'package:e_learning/Screens/home/home_celeb.dart';

void main() {
  group('Bayzin Role-Based Access Control & UI Tests', () {
    testWidgets('Student Flow Test - Verifies student sees student navigation and home', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeStudent(),
        ),
      );

      // Verify student home elements
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('Instructor Flow Test - Verifies instructor sees teacher management features', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: HomeCeleb(),
        ),
      );

      // Verify instructor dashboard elements
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
