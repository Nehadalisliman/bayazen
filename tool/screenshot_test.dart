// Manual tool, not part of `flutter test` (it lives outside test/).
// Regenerate the report screenshots with:
//   flutter test tool/screenshot_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:e_learning/Screens/celebrity/bottom_nav_bar_screen.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';
import 'package:e_learning/Screens/student/auth/student_login_screen.dart';
import 'package:e_learning/core/shared_pref.dart';

Future<void> _loadFonts() async {
  final janna = FontLoader('Janna LT Regular')
    ..addFont(rootBundle.load('fonts/JannaLT-Regular.ttf'));
  await janna.load();
  final cairo = FontLoader('Cairo')
    ..addFont(rootBundle.load('assets/fonts/Cairo-VariableFont_slnt,wght.ttf'));
  await cairo.load();

  // Material icons come from the Flutter SDK cache so the shots show real
  // icons instead of empty boxes.
  const iconFont =
      '/tmp/sdk344/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  const cupertinoFont =
      '/home/sandbox/.pub-cache/hosted/pub.dev/cupertino_icons-1.0.9/assets/CupertinoIcons.ttf';
  if (File(cupertinoFont).existsSync()) {
    final bytes = File(cupertinoFont).readAsBytesSync();
    final cupertino = FontLoader('packages/cupertino_icons/CupertinoIcons')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await cupertino.load();
  }
  if (File(iconFont).existsSync()) {
    final bytes = File(iconFont).readAsBytesSync();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await icons.load();
  }
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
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
        home: screen,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(() async {
    HttpOverrides.global = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.createTempSync('bayazen').path,
    );
    await _loadFonts();
  });

  testWidgets('screenshot: student shell', (tester) async {
    await _pump(tester, const StudentBottomNavBar());
    await expectLater(
      find.byType(GetMaterialApp),
      matchesGoldenFile('goldens/01_student_shell.png'),
    );
  });

  testWidgets('screenshot: teacher shell', (tester) async {
    await _pump(tester, const CelebBottomNavBar());
    await expectLater(
      find.byType(GetMaterialApp),
      matchesGoldenFile('goldens/02_teacher_shell.png'),
    );
  });

  testWidgets('screenshot: student login', (tester) async {
    await _pump(tester, LoginStudent());
    await expectLater(
      find.byType(GetMaterialApp),
      matchesGoldenFile('goldens/03_student_login.png'),
    );
  });
}
