import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class StudentCertificateScreen extends StatelessWidget {
  final String studentName;
  final String courseName;
  final String teacherName;
  final String issueDate;

  const StudentCertificateScreen({
    Key? key,
    this.studentName = "أحمد محمد",
    this.courseName = "دورة تطوير تطبيقات الموبايل بـ Flutter",
    this.teacherName = "د. أحمد الشريف",
    this.issueDate = "2025-05-10",
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "شهادة إتمام الدورة 🎓",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Official Certificate Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: Colors.amber.shade400, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(Icons.workspace_premium_rounded, size: 64.sp, color: Colors.amber.shade600),
                  SizedBox(height: 12.h),
                  Text(
                    "شهادة إكمال ودراسة معتمدة",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "منصة بايزين للتعلم الرقمي والتطوير المستمر",
                    style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 20.h),
                  const Divider(),
                  SizedBox(height: 16.h),
                  Text(
                    "تشهد المنصة بأن الطالب:",
                    style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    studentName,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    "قد أتم بنجاح كافة متطلبات واختبارات الدورة التدريبية:",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      courseName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: primaryColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("المدرس / المحاضر", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)),
                          SizedBox(height: 4.h),
                          Text(teacherName, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("تاريخ الإصدار", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)),
                          SizedBox(height: 4.h),
                          Text(issueDate, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Share / Download Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                ),
                onPressed: () {
                  Share.share("لقد حصلت للتو على شهادة إتمام دورة $courseName من منصة بايزين للتعلم! 🎉🎓");
                },
                icon: const Icon(Icons.share_rounded, color: Colors.white),
                label: Text(
                  "مشاركة الشهادة وإبراز الإنجاز 🎓",
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
