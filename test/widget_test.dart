import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';

import 'test_utils.dart';

void main() {
  testWidgets('the app shell opens on the student experience', (tester) async {
    await pumpAppScreen(tester, const StudentBottomNavBar());

    expect(find.byType(Scaffold), findsWidgets);
    expect(find.byType(StudentBottomNavBar), findsOneWidget);
  });
}
