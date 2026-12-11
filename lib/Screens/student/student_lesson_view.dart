import 'dart:typed_data';
import 'package:e_learning/Screens/celebrity/store/video_story.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:e_learning/Screens/student/student_quiz_screen.dart';
import '../../Widgets/custom_back_button.dart';
import 'student_chat_screen.dart';

class StudentLessonView extends StatefulWidget {
  final String lessonTitle;
  final String videoUrl;
  final String? pdfFileName;
  final bool hasQuiz;
  final int quizQuestionsCount;
  final String teacherId;

  const StudentLessonView({
    Key? key,
    required this.lessonTitle,
    required this.videoUrl,
    this.pdfFileName,
    this.hasQuiz = true,
    this.quizQuestionsCount = 5,
    this.teacherId = "teacher_01",
  }) : super(key: key);

  @override
  State<StudentLessonView> createState() => _StudentLessonViewState();
}

class _StudentLessonViewState extends State<StudentLessonView> {
  int selectedTab = 0; // 0: Video, 1: PDF, 2: Quiz
  bool isCompleted = false;
  double progress = 0.65; // 65%

  Uint8List? studentAnswerBytes;
  String? studentAnswerFileName;

  Future<void> pickStudentAnswerImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          studentAnswerBytes = bytes;
          studentAnswerFileName = picked.name;
        });
        Get.snackbar("نجاح", "تم رفع ورقة الإجابة بنجاح وإرسالها للمعلم لتقييمها", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل رفع ورقة الإجابة: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          widget.lessonTitle,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.to(() => StudentChatScreen(teacherId: widget.teacherId, teacherName: "د. أحمد الشريف"));
            },
            icon: const Icon(Icons.chat_bubble_rounded, color: primaryColor),
            tooltip: "مراسلة المعلم",
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Video Player Container at top
            Container(
              height: 220.h,
              width: double.infinity,
              color: Colors.black,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.black87, Colors.black54], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          if (widget.videoUrl.isNotEmpty) {
                            Get.to(() => VideoStory(videoUrl: widget.videoUrl));
                          } else {
                            Get.snackbar("تنبيه", "رابط الفيديو غير صالح", backgroundColor: Colors.orange, colorText: Colors.white);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: primaryColor.withOpacity(0.4), blurRadius: 15)],
                          ),
                          child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36.sp),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        "انقر لمشاهدة الدرس بشاشة كاملة",
                        style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontFamily: 'Janna LT Regular'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Progress bar
            LinearProgressIndicator(
              value: progress,
              color: primaryColor,
              backgroundColor: Colors.grey.shade200,
              minHeight: 5.h,
            ),

            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Message Teacher Action Button
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primaryColor, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      minimumSize: Size(double.infinity, 44.h),
                    ),
                    onPressed: () {
                      Get.to(() => StudentChatScreen(teacherId: widget.teacherId, teacherName: "د. أحمد الشريف"));
                    },
                    icon: const Icon(Icons.chat_bubble_outline_rounded, color: primaryColor, size: 18),
                    label: Text("مراسلة المعلم (اسأل دكتور المادة)", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: primaryColor, fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(height: 16.h),

                  // 2. Tab Switcher
                  Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(0, "📺 الفيديو"),
                        _buildTabButton(1, "📄 ملف PDF"),
                        _buildTabButton(2, "📝 اختبار (Quiz)"),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // 3. Tab Content
                  if (selectedTab == 0) ...[
                    Text("تفاصيل الدرس التعليمي", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                    SizedBox(height: 8.h),
                    Text(
                      "هذا الدرس يغطي المفاهيم الأساسية والتطبيق العملي خطوة بخطوة. تأكد من مشاهدة الفيديو كاملاً وقراءة المرفقات قبل بدء الاختبار التفاعلي.",
                      style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700, height: 1.5),
                    ),
                  ] else if (selectedTab == 1) ...[
                    Text("ملفات مرفقة للدرس:", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                    SizedBox(height: 10.h),
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Colors.red.shade100),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 28.sp),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.pdfFileName ?? 'Lesson_Notes.pdf', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                                Text("حجم الملف: 2.4 MB • مُحاضر معتمد", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade500)),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                            ),
                            onPressed: () {
                              Get.snackbar("تحميل الملف", "جاري تحميل الملف على جهازك...", backgroundColor: Colors.green, colorText: Colors.white);
                            },
                            icon: const Icon(Icons.download_rounded, size: 16, color: Colors.white),
                            label: Text("تحميل", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Text("اختبار تقييمي للدرس:", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                    SizedBox(height: 10.h),
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Colors.orange.shade200),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.quiz_rounded, color: Colors.orange.shade800, size: 28.sp),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text("اختبار فهم الدرس الأول (MCQs)", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              minimumSize: Size(double.infinity, 44.h),
                            ),
                            onPressed: () {
                              Get.to(() => StudentQuizScreen(quizTitle: "اختبار ${widget.lessonTitle}", courseId: "1"));
                            },
                            icon: const Icon(Icons.play_circle_outline_rounded, color: Colors.white, size: 20),
                            label: Text("بدء الاختبار التفاعلي (MCQ) الآن 🚀", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(height: 10.h),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.orange.shade700, width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              minimumSize: Size(double.infinity, 42.h),
                            ),
                            onPressed: () {
                              Get.snackbar("تحميل الاختبار", "جاري تحميل ورقة الاختبار (صورة) على جهازك...", backgroundColor: Colors.orange, colorText: Colors.white);
                            },
                            icon: const Icon(Icons.download_rounded, color: Colors.orange, size: 18),
                            label: Text("تحميل ورقة الاختبار (صورة)", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.5.sp, color: Colors.orange.shade800, fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(height: 10.h),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              minimumSize: Size(double.infinity, 42.h),
                            ),
                            onPressed: pickStudentAnswerImage,
                            icon: const Icon(Icons.upload_file_rounded, color: Colors.white, size: 18),
                            label: Text(
                              studentAnswerFileName != null ? "تم رفع ورقة الإجابة: $studentAnswerFileName ✓" : "📤 رفع ورقة الإجابة (صورة الحل)",
                              style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.5.sp, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(int index, String title) {
    bool isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))] : [],
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
              color: isSelected ? primaryColor : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }
}
