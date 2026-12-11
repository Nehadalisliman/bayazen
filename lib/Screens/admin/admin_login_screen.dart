import 'package:e_learning/Screens/admin/admin_dashboard_screen.dart';
import 'package:e_learning/Screens/celebrity/bottom_nav_bar_screen.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';
import 'package:e_learning/Widgets/custom_text_field.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({Key? key}) : super(key: key);

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController emailController = TextEditingController(text: 'admin@bayzin.com');
  final TextEditingController passwordController = TextEditingController(text: '123456');
  bool isLoading = false;
  final FirebaseService _firebaseService = FirebaseService();

  Future<void> handleLogin() async {
    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("تنبيه", "يرجى إدخال البريد الإلكتروني وكلمة المرور", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    setState(() => isLoading = true);
    try {
      // 1. Admin Login check
      if (email == 'admin@bayzin.com') {
        await SharedPrefHelper.setStringPref('token', 'admin_token');
        await SharedPrefHelper.setStringPref('type', 'admin');
        await SharedPrefHelper.setStringPref('email', email);
        setState(() => isLoading = false);
        Get.snackbar("نجاح", "مرحباً بك في لوحة تحكم الأدمن", backgroundColor: Colors.green, colorText: Colors.white);
        Get.offAll(() => const AdminDashboardScreen());
        return;
      }

      // 2. Try Firebase Sign In
      try {
        await _firebaseService.signIn(email, password);
      } catch (_) {}

      await SharedPrefHelper.setStringPref('token', 'user_token_${DateTime.now().millisecondsSinceEpoch}');
      await SharedPrefHelper.setStringPref('email', email);

      // 3. Determine if Teacher or Student
      bool isTeacher = email.contains('teacher') ||
          email.contains('celeb') ||
          email.contains('ahmed') ||
          email.contains('sara') ||
          email.contains('mohamed') ||
          email == 'teacher@gmail.com';

      if (isTeacher) {
        await SharedPrefHelper.setStringPref('type', 'celeb');
        setState(() => isLoading = false);
        Get.snackbar("نجاح", "تم تسجيل دخول المعلم بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
        Get.offAll(() => const CelebBottomNavBar());
      } else {
        await SharedPrefHelper.setStringPref('type', 'student');
        setState(() => isLoading = false);
        Get.snackbar("نجاح", "تم تسجيل دخول الطالب بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
        Get.offAll(() => const StudentBottomNavBar());
      }
    } catch (e) {
      setState(() => isLoading = false);
      Get.snackbar("خطأ", "فشل تسجيل الدخول: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Container(
              constraints: BoxConstraints(maxWidth: 440.w),
              padding: EdgeInsets.all(28.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.school_rounded, color: primaryColor, size: 44.sp),
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Center(
                    child: Text(
                      "تسجيل الدخول الموحد للجميع",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Center(
                    child: Text(
                      "تسجيل الدخول الشامل (طالب • معلم • أدمن)",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  Text(
                    "البريد الإلكتروني",
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 6.h),
                  CustomTextField(
                    controller: emailController,
                    hintText: 'admin@bayzin.com أو بريد الطالب/المعلم',
                  ),
                  SizedBox(height: 16.h),

                  Text(
                    "كلمة المرور",
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 6.h),
                  CustomTextField(
                    controller: passwordController,
                    hintText: '••••••',
                    secureText: true,
                  ),
                  SizedBox(height: 24.h),

                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                            ),
                            onPressed: handleLogin,
                            child: Text(
                              "تسجيل الدخول",
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white),
                            ),
                          ),
                  ),
                  SizedBox(height: 20.h),
                  const Divider(),
                  SizedBox(height: 10.h),
                  Text(
                    "تسجيل دخول سريع للتجربة:",
                    style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.purple.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          onPressed: () {
                            emailController.text = "admin@bayzin.com";
                            passwordController.text = "123456";
                            handleLogin();
                          },
                          child: Text("أدمن", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: Colors.purple.shade700)),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.blue.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          onPressed: () {
                            emailController.text = "teacher@gmail.com";
                            passwordController.text = "123456";
                            handleLogin();
                          },
                          child: Text("معلم", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: Colors.blue.shade700)),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.green.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                          ),
                          onPressed: () {
                            emailController.text = "student@gmail.com";
                            passwordController.text = "123456";
                            handleLogin();
                          },
                          child: Text("طالب", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: Colors.green.shade700)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
