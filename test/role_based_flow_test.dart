import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning/Screens/celebrity/bottom_nav_bar_screen.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';

import 'test_utils.dart';

void main() {
  group('role based entry points', () {
    testWidgets('student entry builds the student shell', (tester) async {
      await pumpAppScreen(tester, const StudentBottomNavBar());

      expect(find.byType(StudentBottomNavBar), findsOneWidget);
      expect(find.byType(CelebBottomNavBar), findsNothing);
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('teacher entry builds the teacher shell', (tester) async {
      await pumpAppScreen(tester, const CelebBottomNavBar());

      expect(find.byType(CelebBottomNavBar), findsOneWidget);
      expect(find.byType(StudentBottomNavBar), findsNothing);
      expect(find.byType(Scaffold), findsWidgets);
      // The old hardcoded demo teacher name must never be shown to a real user.
      expect(find.textContaining('أحمد الشريف'), findsNothing);
    });
  });
}
