import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:e_learning/Widgets/custom_elevated_button.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:e_learning/constants.dart';

class StudentExamScreen extends StatefulWidget {
  final Map<String, dynamic> examData;
  const StudentExamScreen({Key? key, required this.examData}) : super(key: key);

  @override
  State<StudentExamScreen> createState() => _StudentExamScreenState();
}

class _StudentExamScreenState extends State<StudentExamScreen> {
  Uint8List? solutionBytes;
  bool isSubmitting = false;
  bool isSubmitted = false;
  String? submissionId;
  Map<String, dynamic>? mySubmission;
  final FirebaseService _fb = FirebaseService();

  String get myId =>
      _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'student';
  String get myName =>
      SharedPrefHelper.getPref('fullname') ?? 'طالب';

  Future<void> pickSolutionImage() async {
    try {
      final picked =
          await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() => solutionBytes = bytes);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل اختيار الصورة: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> _checkPreviousSubmission() async {
    try {
      final subs =
          await _fb.getCollection('exam_submissions');
      final mine = subs.where((s) =>
          s['studentId'] == myId &&
          s['examId'] == (widget.examData['id'] ?? widget.examData['title']));
      if (mine.isNotEmpty) {
        setState(() {
          mySubmission = mine.first;
          isSubmitted = true;
          submissionId = mine.first['id'];
        });
      }
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _checkPreviousSubmission();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.examData['title'] ?? 'اختبار / واجب';
    final description = widget.examData['description'] ?? '';
    final score = widget.examData['score'] ?? '100';
    final examImage = widget.examData['examImage'] ?? widget.examData['image'] ?? '';
    final teacherId =
        widget.examData['teacherId'] ?? widget.examData['teacherEmail'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Text(
          title,
          style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 15.sp,
              fontFamily: 'Janna LT Regular'),
        ),
        centerTitle: true,
        leading: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: CustomBackButton(),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03),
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
                      Expanded(
                        child: Text(title,
                            style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Janna LT Regular',
                                color: primaryColor)),
                      ),
                      Chip(
                        label: Text("الدرجة: $score",
                            style: TextStyle(
                                fontSize: 11.sp,
                                fontFamily: 'Janna LT Regular',
                                color: Colors.white)),
                        backgroundColor: primaryColor,
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(description,
                        style: TextStyle(
                            fontSize: 12.sp,
                            fontFamily: 'Janna LT Regular',
                            color: Colors.grey.shade700)),
                  ],
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // ─── Grade result (if already graded) ───────────────────────────
            if (isSubmitted && mySubmission != null) ...[
              if (mySubmission!['status'] == 'graded') ...[
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: Colors.green, size: 20.sp),
                          SizedBox(width: 8.w),
                          Text("نتيجة التصحيح",
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.green.shade800)),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        "الدرجة: ${mySubmission!['grade'] ?? '-'}",
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Janna LT Regular',
                            color: Colors.green.shade700),
                      ),
                      if (mySubmission!['teacherComment'] != null &&
                          mySubmission!['teacherComment'].toString().isNotEmpty) ...[
                        SizedBox(height: 8.h),
                        Text(
                          "ملاحظة المعلم: ${mySubmission!['teacherComment']}",
                          style: TextStyle(
                              fontSize: 12.sp,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.grey.shade700),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
              ] else ...[
                Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.access_time_rounded,
                          color: Colors.orange.shade700, size: 20.sp),
                      SizedBox(width: 8.w),
                      Text("تم الإرسال - في انتظار تصحيح المعلم",
                          style: TextStyle(
                              fontSize: 12.sp,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ],

            // ─── Exam image ──────────────────────────────────────────────────
            Text(
              "ورقة الأسئلة:",
              style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna LT Regular',
                  color: Colors.black87),
            ),
            SizedBox(height: 10.h),
            if (examImage.toString().isNotEmpty)
              Container(
                height: 220.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: AppImage(
                    imageUrl: examImage.toString(),
                    height: 220.h,
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
              )
            else
              Container(
                height: 100.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text("لا توجد صورة مرفقة لهذا الاختبار",
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey)),
              ),

            SizedBox(height: 24.h),

            // ─── Upload answer ───────────────────────────────────────────────
            if (!isSubmitted) ...[
              Text(
                "إرفاق ورقة الإجابة:",
                style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.black87),
              ),
              SizedBox(height: 10.h),
              InkWell(
                onTap: pickSolutionImage,
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  height: 150.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                        color: solutionBytes != null
                            ? primaryColor
                            : Colors.grey.shade300,
                        width: solutionBytes != null ? 1.5 : 1),
                  ),
                  child: solutionBytes == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file_rounded,
                                size: 36.sp, color: primaryColor),
                            SizedBox(height: 8.h),
                            Text(
                              "اضغط لاختيار صورة ورقة إجابتك",
                              style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey.shade600,
                                  fontFamily: 'Janna LT Regular'),
                            ),
                          ],
                        )
                      : Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16.r),
                              child: Image.memory(solutionBytes!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: GestureDetector(
                                onTap: pickSolutionImage,
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black26,
                                          blurRadius: 6)
                                    ],
                                  ),
                                  child: Icon(Icons.edit_rounded,
                                      size: 16.sp, color: primaryColor),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              SizedBox(height: 30.h),
            ],
          ],
        ),
      ),
      bottomNavigationBar: isSubmitted
          ? null
          : SafeArea(
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -3))
                  ],
                ),
                child: isSubmitting
                    ? const Center(child: CircularProgressIndicator())
                    : customElevatedButton(
                        onPressed: () async {
                          if (solutionBytes == null) {
                            Get.snackbar("تنبيه",
                                "يرجى اختيار صورة إجابتك أولاً",
                                backgroundColor: Colors.orange,
                                colorText: Colors.white);
                            return;
                          }
                          setState(() => isSubmitting = true);
                          try {
                            final b64 =
                                "data:image/png;base64,${base64Encode(solutionBytes!)}";
                            final title =
                                widget.examData['title'] ?? 'اختبار';
                            final id = await _fb.submitExam(
                              studentId: myId,
                              studentName: myName,
                              teacherId: teacherId.toString(),
                              examId: widget.examData['id']?.toString() ??
                                  title,
                              examTitle: title,
                              courseId: widget.examData['courseId']
                                      ?.toString() ??
                                  '',
                              solutionImage: b64,
                            );
                            setState(() {
                              isSubmitted = true;
                              submissionId = id;
                              mySubmission = {
                                'status': 'pending_review',
                                'studentId': myId,
                              };
                            });
                            Get.snackbar(
                              "تم الإرسال ✅",
                              "تم إرسال إجابتك للمعلم للتصحيح",
                              backgroundColor: Colors.green,
                              colorText: Colors.white,
                            );
                          } catch (e) {
                            Get.snackbar("خطأ", e.toString(),
                                backgroundColor: Colors.red,
                                colorText: Colors.white);
                          } finally {
                            setState(() => isSubmitting = false);
                          }
                        },
                        text: 'إرسال الإجابة للمعلم',
                      ),
              ),
            ),
    );
  }
}
