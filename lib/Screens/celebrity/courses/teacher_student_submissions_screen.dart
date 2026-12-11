import 'dart:convert';
import 'dart:typed_data';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:e_learning/Widgets/custom_back_button.dart';

class TeacherStudentSubmissionsScreen extends StatefulWidget {
  final String courseTitle;
  final String? courseId;

  const TeacherStudentSubmissionsScreen({
    Key? key,
    required this.courseTitle,
    this.courseId,
  }) : super(key: key);

  @override
  State<TeacherStudentSubmissionsScreen> createState() =>
      _TeacherStudentSubmissionsScreenState();
}

class _TeacherStudentSubmissionsScreenState
    extends State<TeacherStudentSubmissionsScreen> {
  final FirebaseService _fb = FirebaseService();

  String get teacherId =>
      _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';

  void _showGradeDialog(BuildContext ctx, Map<String, dynamic> sub) {
    final gradeCtrl = TextEditingController(text: '90');
    final commentCtrl =
        TextEditingController(text: 'أداء ممتاز، استمر!');

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          "تصحيح إجابة: ${sub['studentName'] ?? 'الطالب'}",
          style: TextStyle(
              fontFamily: 'Janna LT Regular',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Show answer image if available
              if (sub['solutionImage'] != null &&
                  sub['solutionImage'].toString().isNotEmpty) ...[
                Text("ورقة الإجابة:",
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontFamily: 'Janna LT Regular')),
                SizedBox(height: 8.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: sub['solutionImage'].toString().startsWith('data:')
                      ? Image.memory(
                          base64Decode(sub['solutionImage']
                              .toString()
                              .split(',')
                              .last),
                          height: 160.h,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        )
                      : AppImage(
                          imageUrl: sub['solutionImage'].toString(),
                          height: 160.h,
                          width: double.infinity,
                        ),
                ),
                SizedBox(height: 14.h),
              ],
              Text("الدرجة (من 100):",
                  style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: 'Janna LT Regular')),
              SizedBox(height: 6.h),
              TextField(
                controller: gradeCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
              SizedBox(height: 12.h),
              Text("ملاحظات للطالب:",
                  style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: 'Janna LT Regular')),
              SizedBox(height: 6.h),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "اكتب ملاحظاتك...",
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r)),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  onPressed: () async {
                    Get.back();
                    await _fb.gradeExamSubmission(
                      submissionId: sub['id'],
                      studentId: sub['studentId'] ?? '',
                      grade: '${gradeCtrl.text}/100',
                      comment: commentCtrl.text,
                      examTitle: sub['examTitle'] ?? '',
                    );
                    Get.snackbar(
                      "نجاح ✅",
                      "تم حفظ الدرجة وإرسال إشعار للطالب",
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );
                  },
                  child: Text("حفظ وإرسال الدرجة للطالب",
                      style: TextStyle(
                          fontFamily: 'Janna LT Regular',
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    if (status == 'graded') return Colors.green;
    if (status == 'pending_review') return Colors.orange;
    return Colors.grey;
  }

  String _statusLabel(String status) {
    if (status == 'graded') return 'تم التصحيح';
    if (status == 'pending_review') return 'قيد المراجعة';
    return status;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "إجابات طلاب: ${widget.courseTitle}",
          style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
              color: Colors.black87),
          overflow: TextOverflow.ellipsis,
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _fb.streamTeacherSubmissions(teacherId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          List<Map<String, dynamic>> subs = snapshot.data ?? [];
          // Filter by course if provided
          if (widget.courseId != null) {
            subs = subs
                .where((s) => s['courseId'] == widget.courseId)
                .toList();
          }

          if (subs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined,
                      size: 56.sp, color: Colors.grey.shade300),
                  SizedBox(height: 14.h),
                  Text(
                    "لا توجد إجابات مرفوعة بعد",
                    style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade500),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "ستظهر هنا إجابات الطلاب فور رفعها",
                    style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade400),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            itemCount: subs.length,
            itemBuilder: (ctx, i) {
              final sub = subs[i];
              final status = sub['status'] ?? 'pending_review';
              final grade = sub['grade'];

              return Container(
                margin: EdgeInsets.only(bottom: 14.h),
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 18.r,
                              backgroundColor:
                                  primaryColor.withOpacity(0.12),
                              child: Icon(Icons.person_rounded,
                                  color: primaryColor, size: 18.sp),
                            ),
                            SizedBox(width: 10.w),
                            Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sub['studentName'] ?? 'طالب',
                                  style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna LT Regular',
                                      color: Colors.black87),
                                ),
                                Text(
                                  sub['examTitle'] ?? 'امتحان',
                                  style: TextStyle(
                                      fontSize: 11.sp,
                                      fontFamily: 'Janna LT Regular',
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: _statusColor(status)
                                .withOpacity(0.12),
                            borderRadius:
                                BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            grade != null ? grade : _statusLabel(status),
                            style: TextStyle(
                                fontSize: 10.sp,
                                fontFamily: 'Janna LT Regular',
                                color: _statusColor(status),
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    if (sub['teacherComment'] != null &&
                        sub['teacherComment'].toString().isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          "ملاحظة: ${sub['teacherComment']}",
                          style: TextStyle(
                              fontSize: 11.sp,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                    SizedBox(height: 10.h),
                    if (status != 'graded')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _showGradeDialog(context, sub),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(10.r)),
                            padding:
                                EdgeInsets.symmetric(vertical: 10.h),
                          ),
                          icon: Icon(Icons.grading_rounded,
                              size: 16.sp, color: Colors.white),
                          label: Text("تصحيح ومنح الدرجة",
                              style: TextStyle(
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.white,
                                  fontSize: 12.sp)),
                        ),
                      )
                    else
                      Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: Colors.green, size: 16.sp),
                          SizedBox(width: 6.w),
                          Text("تم التصحيح وإرسال الدرجة للطالب",
                              style: TextStyle(
                                  fontSize: 11.sp,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.green)),
                        ],
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
