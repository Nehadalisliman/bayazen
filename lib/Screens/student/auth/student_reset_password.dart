import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:e_learning/Controllers/auth/student_auth_controller.dart';
import 'package:e_learning/core/global/globalloading.dart';
import 'package:e_learning/constants.dart';

class StudentResetPassword extends StatefulWidget {
  final dynamic id;

  const StudentResetPassword({
    Key? key,
    this.id,
  }) : super(key: key);

  @override
  State<StudentResetPassword> createState() => _StudentResetPasswordState();
}

class _StudentResetPasswordState extends State<StudentResetPassword> {
  final TextEditingController codeController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController conPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late StudentAuthController controller;
  bool _obscurePassword = true;
  bool _obscureConPassword = true;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<StudentAuthController>()
        ? Get.find<StudentAuthController>()
        : Get.put(StudentAuthController());
  }

  @override
  void dispose() {
    codeController.dispose();
    passwordController.dispose();
    conPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isWeb = screenWidth > 768;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: EdgeInsets.all(8.w),
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(Icons.arrow_back_ios_rounded, size: 16.sp, color: Colors.black87),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            child: Container(
              constraints: BoxConstraints(maxWidth: isWeb ? 480.w : double.infinity),
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset('assets/biz.png', height: 110.h),
                    SizedBox(height: 16.h),
                    Text(
                      'إعادة تعيين كلمة المرور',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'أدخل كود التحقق وكلمة المرور الجديدة وتأكيدها لاسترجاع حسابك',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontFamily: 'Janna LT Regular',
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Code Input
                    TextFormField(
                      controller: codeController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13.sp),
                      decoration: InputDecoration(
                        labelText: 'كود التحقق',
                        hintText: 'أدخل كود التحقق المرسل لك',
                        hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                        labelStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: primaryColor),
                        prefixIcon: const Icon(Icons.verified_user_rounded, color: primaryColor),
                        filled: true,
                        fillColor: const Color(0xFFFAFDFF),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.shade200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: primaryColor, width: 1.5)),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Password Input
                    TextFormField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13.sp),
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور الجديدة',
                        hintText: 'أدخل كلمة المرور الجديدة',
                        hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                        labelStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: primaryColor),
                        prefixIcon: const Icon(Icons.lock_rounded, color: primaryColor),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.grey),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFFAFDFF),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.shade200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: primaryColor, width: 1.5)),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Confirm Password Input
                    TextFormField(
                      controller: conPasswordController,
                      obscureText: _obscureConPassword,
                      style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13.sp),
                      decoration: InputDecoration(
                        labelText: 'تأكيد كلمة المرور',
                        hintText: 'أعد إدخال كلمة المرور للتأكيد',
                        hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                        labelStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: primaryColor),
                        prefixIcon: const Icon(Icons.lock_outline_rounded, color: primaryColor),
                        suffixIcon: IconButton(
                          icon: Icon(_obscureConPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.grey),
                          onPressed: () => setState(() => _obscureConPassword = !_obscureConPassword),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFFAFDFF),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.shade300)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.shade200)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: const BorderSide(color: primaryColor, width: 1.5)),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    GetBuilder<StudentAuthController>(
                      builder: (authController) {
                        if (authController.isResetPassStudentLoading) {
                          return const Center(child: GlobalLoading());
                        }

                        return SizedBox(
                          width: double.infinity,
                          height: 50.h,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                            ),
                            onPressed: () async {
                              final uid = widget.id ?? 1;
                              authController.resetPasswordStudent(
                                userId: uid,
                                otp: codeController.text,
                                password: passwordController.text,
                                password_confirmation: conPasswordController.text,
                              );
                            },
                            child: Text(
                              'تأكيد',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'Janna LT Regular',
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                              ),
                            ),
                          ),
                        );
                      },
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
