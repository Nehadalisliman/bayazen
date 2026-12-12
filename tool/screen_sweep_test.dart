// Manual sweep, not part of `flutter test` (it lives outside test/).
// Run with: flutter test tool/screen_sweep_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';
import 'package:e_learning/Screens/celebrity/bottom_nav_bar_screen.dart';
import 'package:e_learning/Screens/student/student_courses_screen.dart';
import 'package:e_learning/Screens/student/student_lectures_screen.dart';
import 'package:e_learning/Screens/student/student_notifications_screen.dart';
import 'package:e_learning/Screens/celebrity/celeb_analytics_screen.dart';
import 'package:e_learning/Screens/celebrity/celeb_students_screen.dart';
import 'package:e_learning/Screens/celebrity/celeb_notifications_screen.dart';
import 'package:e_learning/Screens/celebrity/celebrity_profile.dart';
import 'package:e_learning/Screens/auth/universal_login_screen.dart';
import 'package:e_learning/Screens/celebrity/auth/login_celebrity_screen.dart';
import 'package:e_learning/Screens/student/auth/student_login_screen.dart';
import 'package:e_learning/core/shared_pref.dart';

Future<void> _loadFonts() async {
  final janna = FontLoader('Janna LT Regular')
    ..addFont(rootBundle.load('fonts/JannaLT-Regular.ttf'));
  await janna.load();
  final cairo = FontLoader('Cairo')
    ..addFont(rootBundle.load('assets/fonts/Cairo-VariableFont_slnt,wght.ttf'));
  await cairo.load();
}

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.createTempSync('bayazen').path,
    );
    await _loadFonts();
  });

  final screens = <String, Widget Function()>{
    'student shell': () => const StudentBottomNavBar(),
    'teacher shell': () => const CelebBottomNavBar(),
    'student courses': () => const StudentCoursesScreen(),
    'student lectures': () => const StudentLecturesScreen(),
    'student notifications': () => const StudentNotificationsScreen(),
    'teacher analytics': () => const CelebAnalyticsScreen(),
    'teacher students': () => const CelebStudentsScreen(),
    'teacher notifications': () => const CelebNotificationsScreen(),
    'teacher profile': () => CelebrityProfile(),
    'universal login': () => const UniversalLoginScreen(),
    'teacher login': () => LoginCelebrityScreen(),
    'student login': () => LoginStudent(),
  };

  screens.forEach((name, build) {
    testWidgets('sweep: $name', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await SharedPrefHelper.init();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => GetMaterialApp(
            locale: const Locale('ar'),
            debugShowCheckedModeBanner: false,
            theme: ThemeData(useMaterial3: true, fontFamily: 'Janna LT Regular'),
            home: build(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final error = tester.takeException();
      // ignore: avoid_print
      print('SWEEP_RESULT|$name|${error == null ? "OK" : "FAIL: ${error.toString().split("\n").first}"}');
    });
  });
}
