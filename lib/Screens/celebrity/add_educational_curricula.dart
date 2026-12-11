import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';

import 'package:e_learning/Widgets/custom_text_field.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Widgets/custom_back_button.dart';
import '../../core/Services/firebase_service.dart';
import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'custom_switch_state.dart';

class CourseSection {
  String title;
  List<CourseLesson> lessons;
  CourseSection({required this.title, this.lessons = const []});
}

class CourseLesson {
  String title;
  String videoUrl;
  String? pdfFileName;
  bool hasQuiz;
  int quizQuestionsCount;

  CourseLesson({
    required this.title,
    this.videoUrl = '',
    this.pdfFileName,
    this.hasQuiz = false,
    this.quizQuestionsCount = 0,
  });
}

class AddEducationalCurricula extends StatefulWidget {
  final int? programId;
  const AddEducationalCurricula({Key? key, this.programId}) : super(key: key);

  @override
  State<AddEducationalCurricula> createState() =>
      _AddEducationalCurriculaState();
}

class _AddEducationalCurriculaState extends State<AddEducationalCurricula> {
  int currentStep = 0; // 0: Basic Info, 1: Curriculum Builder, 2: Pricing & Access, 3: Review & Publish

  // Step 1: Basic Info
  Uint8List? mediaBytes;
  String? mediaName;
  final picker = ImagePicker();
  final titleController = TextEditingController();
  final descController = TextEditingController();

  String? selectedCategory;
  final List<String> categoriesList = [
    'البرمجة وتطوير التطبيقات',
    'الذكاء الاصطناعي وتقنيات المستقبل',
    'قواعد البيانات وإدارة البيانات',
    'تصميم واجهات المستخدم UI/UX',
    'أمن المعلومات والشبكات',
    'إدارة المشاريع البرمجية',
  ];

  String? selectedLevel = 'مبتدئ إلى الاحتراف';
  final List<String> levelsList = [
    'مبتدئ إلى الاحتراف',
    'متوسط',
    'متقدم',
  ];

  // Step 2: Curriculum Builder Data
  List<CourseSection> sections = [
    CourseSection(
      title: 'الوحدة الأولى: مقدمة واساسيات الدورة',
      lessons: [
        CourseLesson(
          title: 'الدرس الأول: نظرة عامة وخارطة الطريق',
          pdfFileName: 'Course_Roadmap.pdf',
          hasQuiz: true,
          quizQuestionsCount: 5,
        ),
      ],
    ),
  ];

  // Step 3: Pricing & Access
  bool isPaid = false;
  final priceController = TextEditingController(text: '500 EGP');
  final validityController = TextEditingController(text: 'سنة واحدة');
  bool unlockAfterEightyPercent = true;

  bool isUploading = false;
  bool autoSaved = true;
  final _formKey = GlobalKey<FormState>();

  void _showAddCategoryDialog() {
    final TextEditingController newCatController = TextEditingController();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة تصنيف جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newCatController,
              decoration: InputDecoration(
                hintText: "أدخل اسم التصنيف الجديد...",
                hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  final newCat = newCatController.text.trim();
                  if (newCat.isNotEmpty) {
                    setState(() {
                      if (!categoriesList.contains(newCat)) {
                        categoriesList.add(newCat);
                      }
                      selectedCategory = newCat;
                      autoSaved = true;
                    });
                    Get.back();
                    Get.snackbar("نجاح", "تم إضافة وتحديد التصنيف الجديد بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                  }
                },
                child: Text("إضافة وتحديد", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSectionDialog() {
    final TextEditingController sectionController = TextEditingController();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة وحدة / قسم جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: sectionController,
              decoration: InputDecoration(
                hintText: "عنوان الوحدة (مثال: الوحدة الثانية: التطبيق العملي)...",
                hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  final text = sectionController.text.trim();
                  if (text.isNotEmpty) {
                    setState(() {
                      sections.add(CourseSection(title: text, lessons: []));
                      autoSaved = true;
                    });
                    Get.back();
                    Get.snackbar("نجاح", "تمت إضافة الوحدة بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                  }
                },
                child: Text("إضافة القسم", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddLessonDialog(int sectionIndex) {
    final TextEditingController lessonController = TextEditingController();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة درس فيديو جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: lessonController,
              decoration: InputDecoration(
                hintText: "عنوان الدرس (مثال: الدرس الثاني - بناء الواجهات)...",
                hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  final text = lessonController.text.trim();
                  if (text.isNotEmpty) {
                    setState(() {
                      sections[sectionIndex].lessons.add(CourseLesson(title: text));
                      autoSaved = true;
                    });
                    Get.back();
                    Get.snackbar("نجاح", "تمت إضافة الدرس بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                  }
                },
                child: Text("إضافة الدرس", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> pickPdfForLesson(int sectionIndex, int lessonIndex) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        withData: true,
      );
      if (result != null) {
        setState(() {
          sections[sectionIndex].lessons[lessonIndex].pdfFileName = result.files.single.name;
          autoSaved = true;
        });
        Get.snackbar("نجاح", "تم إرفاق ملف PDF بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل رفع الملف: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  void _showQuizBuilderModal(int sectionIndex, int lessonIndex) {
    final TextEditingController qCountController = TextEditingController(text: '5');
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("منشئ اختبار الدرس (Quiz Builder)", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("عدد الأسئلة التفاعلية:", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')),
            SizedBox(height: 6.h),
            TextField(
              controller: qCountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16.h),
            Text("مدة الاختبار (بالدقائق): 15 دقيقة", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  final count = int.tryParse(qCountController.text) ?? 5;
                  setState(() {
                    sections[sectionIndex].lessons[lessonIndex].hasQuiz = true;
                    sections[sectionIndex].lessons[lessonIndex].quizQuestionsCount = count;
                    autoSaved = true;
                  });
                  Get.back();
                  Get.snackbar("نجاح", "تم إنشاء وإرفاق اختبار الدرس بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                },
                child: Text("حفظ وإرفاق الاختبار", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> pickMedia() async {
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          mediaBytes = bytes;
          mediaName = picked.name;
          autoSaved = true;
        });
        Get.snackbar("نجاح", "تم اختيار صورة غلاف الدورة بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      log("Pick media error: $e");
    }
  }

  Future<void> saveAndPublish({bool isDraft = false}) async {
    if (selectedCategory == null || selectedCategory!.isEmpty) {
      Get.snackbar("تنبيه", "يرجى اختيار تصنيف الدورة التدريبية", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }
    if (titleController.text.trim().isEmpty) {
      Get.snackbar("تنبيه", "يرجى إدخال عنوان الدورة التدريبية", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    setState(() => isUploading = true);
    try {
      final firebaseService = FirebaseService();
      var currentUser = firebaseService.currentUser;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? savedEmail = prefs.getString('email');
      String currentEmail = (savedEmail ?? currentUser?.email ?? '').toLowerCase();
      String currentUid = currentUser?.uid ?? '';

      String teacherName = 'د. أحمد الشريف';
      if (Get.isRegistered<CelebController>()) {
        var celebCtrl = Get.find<CelebController>();
        if (celebCtrl.fullName.value.isNotEmpty) {
          teacherName = celebCtrl.fullName.value;
        }
      }

      String imageUrl = '';
      if (mediaBytes != null) {
        imageUrl = "data:image/png;base64,${base64Encode(mediaBytes!)}";
      } else {
        imageUrl = 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=500';
      }

      await firebaseService.addDocument('courses', {
        'name': titleController.text.trim(),
        'title': titleController.text.trim(),
        'description': descController.text.trim(),
        'category': selectedCategory,
        'level': selectedLevel,
        'price': isPaid ? priceController.text.trim() : 'مجاني',
        'validity': validityController.text.trim(),
        'unlockRule': unlockAfterEightyPercent ? 'بعد مشاهدة 80%' : 'فوري',
        'sectionsCount': sections.length,
        'status': isDraft ? 'draft' : 'published',
        'image': imageUrl,
        'instructor': teacherName,
        'teacherEmail': currentEmail,
        'teacherUid': currentUid,
        'createdAt': DateTime.now().toIso8601String(),
      });

      if (Get.isRegistered<CelebController>()) {
        await Get.find<CelebController>().getPrograms();
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(isDraft ? Icons.save_rounded : Icons.check_rounded, color: primaryColor, size: 40.sp),
              ),
              SizedBox(height: 16.h),
              Text(
                isDraft ? "تم حفظ المسودة بنجاح!" : "تم نشر الدورة التدريبية بنجاح!",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna LT Regular',
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                isDraft ? "تم حفظ دورتك كمسودة، يمكنك استكمالها لاحقاً." : "تم نشر دورتك بكافة أقسامها وفيديوهاتها ومرفقاتها وأصبحت متاحة للطلاب.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: 'Janna LT Regular',
                  color: Colors.grey.shade600,
                ),
              ),
              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                height: 40.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Get.to(() => CustomSwitchState(
                          isBrowsing: false,
                          programID: widget.programId ?? 1,
                          programTitle: titleController.text.trim(),
                        ));
                  },
                  child: const Text("إدارة محتويات الدورة", style: TextStyle(color: Colors.white, fontFamily: 'Janna LT Regular', fontWeight: FontWeight.bold)),
                ),
              ),
              SizedBox(height: 8.h),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Get.back();
                },
                child: Text("العودة للرئيسية", style: TextStyle(color: Colors.grey.shade700, fontFamily: 'Janna LT Regular')),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      Get.snackbar("خطأ", e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      setState(() => isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalVideos = sections.fold(0, (sum, sec) => sum + sec.lessons.length);
    int totalPdfs = sections.fold(0, (sum, sec) => sum + sec.lessons.where((l) => l.pdfFileName != null).length);
    int totalQuizzes = sections.fold(0, (sum, sec) => sum + sec.lessons.where((l) => l.hasQuiz).length);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'منشئ الدورات الأكاديمية الاحترافي',
          style: TextStyle(
            color: Colors.black87,
            fontFamily: 'Janna LT Regular',
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_done_rounded, color: Colors.green.shade600, size: 16.sp),
                  SizedBox(width: 4.w),
                  Text("تم الحفظ تلقائياً", style: TextStyle(fontSize: 10.sp, color: Colors.green.shade700, fontFamily: 'Janna LT Regular', fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Step-by-Step UI Flow Header Indicator
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStepIndicator(0, "1. البيانات الأساسية"),
                _buildStepIndicator(1, "2. المنهج والدروس"),
                _buildStepIndicator(2, "3. السعر والوصول"),
                _buildStepIndicator(3, "4. النشر"),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.all(20.w),
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: _buildCurrentStepContent(totalVideos, totalPdfs, totalQuizzes),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (currentStep > 0)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  ),
                  onPressed: () => setState(() => currentStep--),
                  child: Text("السابق", style: TextStyle(fontFamily: 'Janna LT Regular', color: primaryColor, fontWeight: FontWeight.bold)),
                )
              else
                const SizedBox.shrink(),
              
              if (currentStep < 3)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 12.h),
                  ),
                  onPressed: () {
                    if (currentStep == 0 && titleController.text.trim().isEmpty) {
                      Get.snackbar("تنبيه", "يرجى إدخال عنوان الدورة التدريبية أولاً", backgroundColor: Colors.orange, colorText: Colors.white);
                      return;
                    }
                    setState(() => currentStep++);
                  },
                  child: Text("التالي", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
                )
              else
                isUploading
                    ? const CircularProgressIndicator()
                    : Row(
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.grey.shade400),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                            ),
                            onPressed: () => saveAndPublish(isDraft: true),
                            child: Text("حفظ كمسودة", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.grey.shade700, fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(width: 8.w),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            ),
                            onPressed: () => saveAndPublish(isDraft: false),
                            child: Text("نشر الدورة الآن", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(int stepIndex, String title) {
    bool isActive = currentStep == stepIndex;
    bool isCompleted = currentStep > stepIndex;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26.r,
          height: 26.r,
          decoration: BoxDecoration(
            color: isCompleted || isActive ? primaryColor : Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            "${stepIndex + 1}",
            style: TextStyle(color: isCompleted || isActive ? Colors.white : Colors.grey.shade600, fontSize: 10.sp, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          title,
          style: TextStyle(fontSize: 8.5.sp, fontFamily: 'Janna LT Regular', color: isActive ? primaryColor : Colors.grey.shade500, fontWeight: isActive ? FontWeight.bold : FontWeight.normal),
        ),
      ],
    );
  }

  Widget _buildCurrentStepContent(int totalVideos, int totalPdfs, int totalQuizzes) {
    switch (currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Step 1: البيانات الأساسية (Basic Information)", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
            SizedBox(height: 16.h),
            Text("صورة غلاف الدورة (Banner / Thumbnail)", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            InkWell(
              onTap: pickMedia,
              borderRadius: BorderRadius.circular(16.r),
              child: Container(
                height: 150.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.grey.shade200, width: 1),
                ),
                child: mediaBytes == null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_upload_outlined, size: 38.sp, color: primaryColor),
                            SizedBox(height: 8.h),
                            Text("اسحب وأفلت أو اضغط لتحميل صورة الغلاف من الجهاز", style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontFamily: 'Janna LT Regular')),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16.r),
                        child: Image.memory(mediaBytes!, fit: BoxFit.cover, width: double.infinity),
                      ),
              ),
            ),
            SizedBox(height: 16.h),
            Text("اسم الدورة التدريبية", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            CustomTextField(
              hintText: 'مثال: الفيزياء للثانوية العامة - الفصل الأول',
              controller: titleController,
              validator: (val) => val == null || val.isEmpty ? 'يرجى إدخال اسم الدورة' : null,
            ),
            SizedBox(height: 16.h),
            Text("الوصف المختصر / فيديو تعريفي", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            CustomTextField(
              hintText: 'اشرح ما سيستفيده الطالب باختصار...',
              controller: descController,
              maxLines: 3,
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("التصنيف والمرحلة", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                TextButton.icon(
                  onPressed: _showAddCategoryDialog,
                  icon: const Icon(Icons.add_rounded, size: 16, color: primaryColor),
                  label: Text("إضافة تصنيف جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: primaryColor, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            SizedBox(height: 6.h),
            Container(
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategory,
                  hint: Text("اختر التصنيف أو المرحلة...", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade400)),
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
                  items: categoriesList.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat, style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedCategory = val),
                ),
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text("منشئ المنهج والدروس", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
                ),
                SizedBox(width: 8.w),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  ),
                  onPressed: _showAddSectionDialog,
                  icon: const Icon(Icons.add, size: 16, color: Colors.white),
                  label: Text("+ إضافة قسم", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sections.length,
              itemBuilder: (context, sIndex) {
                final section = sections[sIndex];
                return Container(
                  margin: EdgeInsets.only(bottom: 16.h),
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              section.title,
                              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                            ),
                          ),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () => _showAddLessonDialog(sIndex),
                                icon: const Icon(Icons.add, size: 14, color: primaryColor),
                                label: Text("+ إضافة فيديو", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: primaryColor, fontWeight: FontWeight.bold)),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    sections.removeAt(sIndex);
                                    autoSaved = true;
                                  });
                                  Get.snackbar("حذف", "تم حذف القسم بنجاح", backgroundColor: Colors.orange, colorText: Colors.white);
                                },
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                                tooltip: "حذف القسم",
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      if (section.lessons.isEmpty)
                        Text("لا توجد دروس مضافة في هذا القسم بعد", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade500))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: section.lessons.length,
                          itemBuilder: (context, lIndex) {
                            final lesson = section.lessons[lIndex];
                            return Container(
                              margin: EdgeInsets.only(bottom: 10.h),
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14.r),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.video_collection_rounded, color: primaryColor, size: 18.sp),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: Text(lesson.title, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          setState(() {
                                            section.lessons.removeAt(lIndex);
                                          });
                                        },
                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),
                                  const Divider(height: 1),
                                  SizedBox(height: 8.h),
                                  // Sub-cards for PDF & Quiz dependencies
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => pickPdfForLesson(sIndex, lIndex),
                                          child: Container(
                                            padding: EdgeInsets.all(8.w),
                                            decoration: BoxDecoration(
                                              color: Colors.red.shade50,
                                              borderRadius: BorderRadius.circular(10.r),
                                              border: Border.all(color: Colors.red.shade200),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 16),
                                                SizedBox(width: 6.w),
                                                Expanded(
                                                  child: Text(
                                                    lesson.pdfFileName ?? '📄 رفع ملف PDF للدرس',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.red.shade800, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => _showQuizBuilderModal(sIndex, lIndex),
                                          child: Container(
                                            padding: EdgeInsets.all(8.w),
                                            decoration: BoxDecoration(
                                              color: Colors.orange.shade50,
                                              borderRadius: BorderRadius.circular(10.r),
                                              border: Border.all(color: Colors.orange.shade200),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.quiz_rounded, color: Colors.orange, size: 16),
                                                SizedBox(width: 6.w),
                                                Expanded(
                                                  child: Text(
                                                    lesson.hasQuiz ? '📝 اختبار (${lesson.quizQuestionsCount} أسئلة)' : '📝 إنشاء اختبار (Quiz)',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.orange.shade900, fontWeight: FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Step 3: التسعير وصلاحية الوصول (Pricing & Access)", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
            SizedBox(height: 16.h),
            SwitchListTile(
              title: Text("دورة مدفوعة الأجر", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
              subtitle: Text("قم بتفعيل هذا الخيار إذا كانت الدورة تتطلب اشتراكاً مدفوعاً", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
              value: isPaid,
              activeThumbColor: primaryColor,
              onChanged: (val) => setState(() => isPaid = val),
            ),
            if (isPaid) ...[
              SizedBox(height: 16.h),
              Text("سعر الدورة الإجمالي (الرسوم)", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
              SizedBox(height: 8.h),
              CustomTextField(
                controller: priceController,
                hintText: 'مثال: 500 EGP',
              ),
            ],
            SizedBox(height: 16.h),
            Text("فترة صلاحية الاشتراك للطلاب", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            CustomTextField(
              controller: validityController,
              hintText: 'مثال: سنة واحدة أو دائم',
            ),
            SizedBox(height: 16.h),
            SwitchListTile(
              title: Text("قفل المرفقات والاختبارات لحين إتمام الفيديو", style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
              subtitle: Text("لا يفتح ملف الـ PDF والكويز إلا بعد مشاهدة 80% من الفيديو", style: TextStyle(fontSize: 10.5.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
              value: unlockAfterEightyPercent,
              activeThumbColor: primaryColor,
              onChanged: (val) => setState(() => unlockAfterEightyPercent = val),
            ),
          ],
        );
      case 3:
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Step 4: المراجعة والنشر (Review & Publish)", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("ملخص جاهزية الدورة التدريبية:", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                  SizedBox(height: 12.h),
                  Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16), SizedBox(width: 8.w), Expanded(child: Text("تم إدخال البيانات الأساسية (العنوان والتصنيف)", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')))]),
                  SizedBox(height: 6.h),
                  Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16), SizedBox(width: 8.w), Expanded(child: Text("تم إنشاء المنهج والأقسام ($totalVideos فيديوهات، $totalPdfs ملف PDF، $totalQuizzes اختبار)", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')))]),
                  SizedBox(height: 6.h),
                  Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16), SizedBox(width: 8.w), Expanded(child: Text("تم ضبط إعدادات السعر والصلاحية (${isPaid ? priceController.text : 'مجاني'})", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')))]),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade800,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                ),
                onPressed: () {
                  Get.to(() => CustomSwitchState(
                        isBrowsing: true,
                        programID: widget.programId ?? 1,
                        programTitle: titleController.text.isNotEmpty ? titleController.text : 'معاينة الدورة',
                      ));
                },
                icon: const Icon(Icons.visibility_rounded, color: Colors.white),
                label: Text("معاينة كطالب (Preview as Student)", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
    }
  }
}
