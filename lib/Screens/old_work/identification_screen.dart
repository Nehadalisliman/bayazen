import 'package:e_learning/Screens/auth/universal_login_screen.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class IdentificationScreen extends StatelessWidget {
  const IdentificationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE1F5FE), Color(0xFFFFF3E0), Color(0xFFF4F6F9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Container(
                constraints: BoxConstraints(maxWidth: 420.w),
                padding: EdgeInsets.all(32.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 25,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.school_rounded, color: primaryColor, size: 50.sp),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'منصة بيازين التعليمية',
                      style: TextStyle(
                        fontFamily: 'Janna LT Regular',
                        fontSize: 20.sp,
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'منصة ذكية متكاملة لإدارة الدورات، الطلاب، والمعلمين باحترافية عالية',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Janna LT Regular',
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                        ),
                        onPressed: () {
                          Get.to(() => const UniversalLoginScreen());
                        },
                        child: Text(
                          'تسجيل الدخول (طالب • معلم • أدمن)',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Janna LT Regular',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'أهلاً بك في مستقبل التعلم الإلكتروني الذكي ✨',
                      style: TextStyle(
                        fontFamily: 'Janna LT Regular',
                        fontSize: 10.5.sp,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
