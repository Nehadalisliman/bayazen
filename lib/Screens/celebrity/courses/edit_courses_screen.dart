import 'dart:convert';
import 'dart:typed_data';

import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/core/global/globalloading.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/Widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import 'package:e_learning/Widgets/custom_back_button.dart';
import '../custom_switch_state.dart';

class CourseSection {
  String title;
  List<CourseLesson> lessons;
  CourseSection({required this.title, this.lessons = const []});
}

class CourseLesson {
  String title;
  String videoUrl;
  String? videoFileName;
  String? pdfFileName;
  Uint8List? examImageBytes;
  bool hasQuiz;
  int quizQuestionsCount;

  CourseLesson({
    required this.title,
    this.videoUrl = '',
    this.videoFileName,
    this.pdfFileName,
    this.examImageBytes,
    this.hasQuiz = false,
    this.quizQuestionsCount = 0,
  });
}

class EditCourseCleb extends StatefulWidget {
  final dynamic courseId;
  final String? title;
  final String? description;
  final String? image;

  const EditCourseCleb({
    Key? key,
    this.title,
    this.courseId,
    this.description,
    this.image,
  }) : super(key: key);

  @override
  _EditCourseState createState() => _EditCourseState();
}

class _EditCourseState extends State<EditCourseCleb> {
  int currentStep = 0; // 0: Basic Info, 1: Curriculum Builder, 2: Pricing & Access, 3: Preview & Publish

  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late final TextEditingController _imageController;
  final TextEditingController priceController = TextEditingController(text: 'مجاني');
  final TextEditingController validityController = TextEditingController(text: 'سنة واحدة');

  final CelebController teacherController = Get.isRegistered<CelebController>() ? Get.find<CelebController>() : Get.put(CelebController());
  final picker = ImagePicker();
  Uint8List? pickedImageBytes;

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

  // Curriculum Builder Data
  List<CourseSection> sections = [
    CourseSection(
      title: 'الوحدة الأولى: محتوى الكورس الأساسي',
      lessons: [
        CourseLesson(
          title: 'الدرس الأول: مقدمة ومراجعة عامة',
          pdfFileName: 'Lesson_Notes.pdf',
          hasQuiz: true,
          quizQuestionsCount: 5,
        ),
      ],
    ),
  ];

  bool isPaid = false;
  bool unlockAfterEightyPercent = true;
  bool autoSaved = true;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _showAddCategoryDialog() {
    final TextEditingController newCatController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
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
                    Navigator.of(ctx).pop();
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة وحدة / قسم جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: sectionController,
              decoration: InputDecoration(
                hintText: "عنوان الوحدة (مثال: الوحدة الثانية)...",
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
                    Navigator.of(ctx).pop();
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة درس فيديو جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: lessonController,
              decoration: InputDecoration(
                hintText: "عنوان الدرس...",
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
                    Navigator.of(ctx).pop();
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

  Future<void> _showAddVideoDialog(int sectionIndex, int lessonIndex) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        withData: true,
      );
      if (result != null) {
        final fileName = result.files.single.name;
        final path = result.files.single.path ?? fileName;
        setState(() {
          sections[sectionIndex].lessons[lessonIndex].videoUrl = path;
          sections[sectionIndex].lessons[lessonIndex].videoFileName = fileName;
          autoSaved = true;
        });
        Get.snackbar("نجاح", "تم تحميل فيديو الدرس بنجاح: $fileName", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل اختيار الفيديو: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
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

  Future<void> pickExamImageForLesson(int sectionIndex, int lessonIndex) async {
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          sections[sectionIndex].lessons[lessonIndex].examImageBytes = bytes;
          sections[sectionIndex].lessons[lessonIndex].hasQuiz = true;
          sections[sectionIndex].lessons[lessonIndex].quizQuestionsCount = 5;
          autoSaved = true;
        });
        Get.snackbar("نجاح", "تم رفع صورة الاختبار بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل رفع صورة الاختبار: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> _pickImageFromDesktop() async {
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          pickedImageBytes = bytes;
          _imageController.text = "data:image/png;base64,${base64Encode(bytes)}";
          autoSaved = true;
        });
        Get.snackbar("نجاح", "تم تحميل صورة الغلاف بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل اختيار الصورة: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.title ?? '');
    _descController = TextEditingController(text: widget.description ?? '');
    _imageController = TextEditingController(text: widget.image ?? 'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500');
    selectedCategory = 'البرمجة وتطوير التطبيقات';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _imageController.dispose();
    priceController.dispose();
    validityController.dispose();
    super.dispose();
  }

  Future<void> saveChanges() async {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar("تنبيه", "يرجى إدخال عنوان الدورة", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    await teacherController.updateCourse(
      courseId: widget.courseId?.toString() ?? '1',
      name: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: selectedCategory ?? 'البرمجة وتطوير التطبيقات',
      level: selectedLevel ?? 'مبتدئ إلى الاحتراف',
      price: isPaid ? priceController.text.trim() : 'مجاني',
      validity: validityController.text.trim(),
      image: _imageController.text.trim(),
    );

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
              child: Icon(Icons.check_rounded, color: primaryColor, size: 40.sp),
            ),
            SizedBox(height: 16.h),
            Text(
              "تم حفظ تحديثات الدورة الشاملة بنجاح!",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
            ),
            SizedBox(height: 8.h),
            Text("تمت مراجعة وتحديث كافة محتويات الدورة وقاعدة البيانات.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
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
                  Get.back();
                },
                child: const Text("حسناً", style: TextStyle(color: Colors.white, fontFamily: 'Janna LT Regular')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalVideos = sections.fold(0, (sum, sec) => sum + sec.lessons.length);
    int totalPdfs = sections.fold(0, (sum, sec) => sum + sec.lessons.where((l) => l.pdfFileName != null).length);
    int totalQuizzes = sections.fold(0, (sum, sec) => sum + sec.lessons.where((l) => l.hasQuiz || l.examImageBytes != null).length);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'تعديل تفاصيل الدورة الشاملة (Wizard)',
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
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStepIndicator(0, "1. البيانات الأساسية"),
                _buildStepIndicator(1, "2. المنهج والدروس"),
                _buildStepIndicator(2, "3. السعر والوصول"),
                _buildStepIndicator(3, "4. المراجعة والنشر"),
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
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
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
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -3))],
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
                  onPressed: () => setState(() => currentStep++),
                  child: Text("التالي", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
                )
              else
                Obx(() {
                  if (teacherController.isEditCourseLoading.value) {
                    return const Center(child: GlobalLoading());
                  }
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    ),
                    onPressed: saveChanges,
                    child: Text("حفظ التعديلات الشاملة", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
                  );
                }),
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
          child: Text("${stepIndex + 1}", style: TextStyle(color: isCompleted || isActive ? Colors.white : Colors.grey.shade600, fontSize: 10.sp, fontWeight: FontWeight.bold)),
        ),
        SizedBox(height: 3.h),
        Text(title, style: TextStyle(fontSize: 8.5.sp, fontFamily: 'Janna LT Regular', color: isActive ? primaryColor : Colors.grey.shade500, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildCurrentStepContent(int totalVideos, int totalPdfs, int totalQuizzes) {
    switch (currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Step 1: البيانات الأساسية والتعديل", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
            SizedBox(height: 16.h),
            Text("صورة غلاف الدورة (Thumbnail)", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            if (pickedImageBytes != null)
              Container(
                margin: EdgeInsets.only(bottom: 10.h),
                height: 140.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.memory(pickedImageBytes!, fit: BoxFit.cover, width: double.infinity),
                ),
              )
            else if (_imageController.text.isNotEmpty)
              Container(
                margin: EdgeInsets.only(bottom: 10.h),
                height: 140.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.grey.shade300),
                  image: DecorationImage(
                    image: _imageController.text.startsWith('data:image') || _imageController.text.startsWith('http')
                        ? NetworkImage(_imageController.text)
                        : AssetImage(_imageController.text) as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                ),
                onPressed: _pickImageFromDesktop,
                icon: const Icon(Icons.cloud_upload_rounded, color: Colors.white, size: 20),
                label: Text("تغيير صورة الغلاف من الديسكتوب", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white)),
              ),
            ),
            SizedBox(height: 16.h),
            Text("عنوان الدورة", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            CustomTextField(controller: _titleController, hintText: 'عنوان الدورة', maxLines: 1),
            SizedBox(height: 16.h),
            Text("وصف الدورة التفصيلي", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            CustomTextField(controller: _descController, hintText: 'وصف الدورة...', maxLines: 4),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("تصنيف الدورة", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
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
                  hint: Text("اختر تصنيف الدورة...", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade400)),
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
                  items: categoriesList.map((cat) {
                    return DropdownMenuItem<String>(value: cat, child: Text(cat, style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.black87)));
                  }).toList(),
                  onChanged: (val) => setState(() => selectedCategory = val),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("مستوى الدورة", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                      SizedBox(height: 8.h),
                      Container(
                        height: 50.h,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16.r), border: Border.all(color: Colors.grey.shade300)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedLevel,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryColor),
                            items: levelsList.map((lvl) => DropdownMenuItem<String>(value: lvl, child: Text(lvl, style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')))).toList(),
                            onChanged: (val) => setState(() => selectedLevel = val),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("سعر الدورة (الرسوم)", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                      SizedBox(height: 8.h),
                      CustomTextField(controller: priceController, hintText: 'مجاني أو 500 EGP'),
                    ],
                  ),
                ),
              ],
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
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16.r), border: Border.all(color: Colors.grey.shade200)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(section.title, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular'))),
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
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))]),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.video_collection_rounded, color: primaryColor, size: 18.sp),
                                      SizedBox(width: 8.w),
                                      Expanded(child: Text(lesson.title, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular'))),
                                      IconButton(
                                        onPressed: () => _showAddVideoDialog(sIndex, lIndex),
                                        icon: const Icon(Icons.video_call_rounded, color: Color(0xFF1976D2), size: 18),
                                        tooltip: "تحميل فيديو",
                                      ),
                                      IconButton(
                                        onPressed: () => setState(() => section.lessons.removeAt(lIndex)),
                                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 18),
                                      ),
                                    ],
                                  ),
                                  if (lesson.videoFileName != null || lesson.videoUrl.isNotEmpty) ...[
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 6.h),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check_circle_rounded, color: Colors.blue, size: 14),
                                          SizedBox(width: 4.w),
                                          Expanded(
                                            child: Text(
                                              "🎥 فيديو مرفق: ${lesson.videoFileName ?? lesson.videoUrl.split('/').last}",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: 8.h),
                                  const Divider(height: 1),
                                  SizedBox(height: 8.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => pickPdfForLesson(sIndex, lIndex),
                                          child: Container(
                                            padding: EdgeInsets.all(8.w),
                                            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10.r), border: Border.all(color: Colors.red.shade200)),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 16),
                                                SizedBox(width: 6.w),
                                                Expanded(child: Text(lesson.pdfFileName ?? 'رفع ملف PDF', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.red.shade800, fontWeight: FontWeight.bold))),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => pickExamImageForLesson(sIndex, lIndex),
                                          child: Container(
                                            padding: EdgeInsets.all(8.w),
                                            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10.r), border: Border.all(color: Colors.orange.shade200)),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.image_rounded, color: Colors.orange, size: 16),
                                                SizedBox(width: 6.w),
                                                Expanded(child: Text(lesson.examImageBytes != null ? 'تم رفع صورة الاختبار' : 'رفع اختبار صورة', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.orange.shade900, fontWeight: FontWeight.bold))),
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
              CustomTextField(controller: priceController, hintText: 'مثال: 500 EGP'),
            ],
            SizedBox(height: 16.h),
            Text("فترة صلاحية الاشتراك للطلاب", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
            SizedBox(height: 8.h),
            CustomTextField(controller: validityController, hintText: 'مثال: سنة واحدة أو دائم'),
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
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16.r), border: Border.all(color: Colors.grey.shade200)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("ملخص جاهزية التعديلات:", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                  SizedBox(height: 12.h),
                  Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16), SizedBox(width: 8.w), Expanded(child: Text("تم تحديث البيانات الأساسية", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')))]),
                  SizedBox(height: 6.h),
                  Row(children: [const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16), SizedBox(width: 8.w), Expanded(child: Text("تم تحديث الأقسام والمنهج ($totalVideos فيديوهات، $totalPdfs ملف PDF، $totalQuizzes اختبار)", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')))]),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade800, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))),
                onPressed: () {
                  final cId = widget.courseId is int ? widget.courseId : int.tryParse(widget.courseId.toString()) ?? 1;
                  Get.to(() => CustomSwitchState(isBrowsing: true, programID: cId, programTitle: _titleController.text));
                },
                icon: const Icon(Icons.visibility_rounded, color: Colors.white),
                label: Text("معاينة التعديلات كطالب (Student View)", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
    }
  }
}
