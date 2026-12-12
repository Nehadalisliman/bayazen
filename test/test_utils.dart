import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e_learning/core/shared_pref.dart';

/// Prepares the app-wide state every screen expects: an empty preference
/// store, a phone-sized surface and the screen-util scaling wrapper that
/// main.dart installs around the whole app.
Future<void> pumpAppScreen(WidgetTester tester, Widget screen) async {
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
  // Let the first frame settle without waiting for network calls.
  await tester.pump(const Duration(milliseconds: 100));
}
