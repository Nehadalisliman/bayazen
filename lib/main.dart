import 'package:e_learning/Screens/celebrity/bottom_nav_bar_screen.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';
import 'package:e_learning/core/helpers/binding.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'core/shared_pref.dart';
import 'core/Services/seed_service.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Never leave a blank screen behind a build error: show what went wrong
  // instead of an empty area, in debug and in release builds alike.
  ErrorWidget.builder = (FlutterErrorDetails details) => _BuildErrorScreen(
        message: details.exceptionAsString(),
      );
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCFAph5kAV6ALIDO1PLWQajtp9YO1ua-Dg",
        appId: "1:317038133167:web:7c4518285c25d9b158795a",
        messagingSenderId: "317038133167",
        projectId: "shoespage-295e7",
        storageBucket: "shoespage-295e7.firebasestorage.app",
      ),
    );
  } catch (e) {
    print("Firebase Init Error: $e");
  }
  try {
    FirebaseService().initializeCollections();
  } catch (_) {}
  // Fills an empty database once so the app never opens on empty screens.
  // Runs after the first frame: seeding must never delay startup, and it
  // writes nothing if the collections already have content.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    SeedService.seedIfEmpty();
  });
  try {
    Binding().dependencies();
  } catch (_) {}
  try {
    await SharedPrefHelper.init();
  } catch (_) {}
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return GetMaterialApp(
            locale: const Locale('ar'),
            useInheritedMediaQuery: true,
            debugShowCheckedModeBanner: false,
            initialBinding: Binding(),
            title: 'بيازين التعلم',
            defaultTransition: Transition.cupertino,
            transitionDuration: const Duration(milliseconds: 350),
            getPages: [
              GetPage(name: '/StudentBottomNavBar', page: () => const StudentBottomNavBar()),
              GetPage(name: '/CelebBottomNavBar', page: () => const CelebBottomNavBar()),
            ],
            theme: ThemeData(
              useMaterial3: true,
              primarySwatch: Colors.blue,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                primary: Colors.blue,
              ),
              scaffoldBackgroundColor: const Color(0xFFF8F9FA),
              fontFamily: 'Janna LT Regular',
            ),
            home: const StudentBottomNavBar(),
        );
      },
    );
  }
}


/// Shown in place of a widget that failed to build. It keeps the rest of the
/// screen usable and tells the user something went wrong, instead of leaving
/// an empty white area with no explanation.
class _BuildErrorScreen extends StatelessWidget {
  const _BuildErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: const Color(0xFFF8F9FA),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        child: Text(
          'تعذر عرض هذا الجزء من الشاشة.\n$message',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFB3261E),
            fontSize: 12,
            fontFamily: 'Janna LT Regular',
          ),
        ),
      ),
    );
  }
}
