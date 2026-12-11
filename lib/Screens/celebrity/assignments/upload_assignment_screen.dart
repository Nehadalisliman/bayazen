import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e_learning/Widgets/custom_text_field.dart';
import 'package:e_learning/Widgets/custom_elevated_button.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:e_learning/core/Services/firebase_service.dart';

class UploadAssignmentScreen extends StatefulWidget {
  const UploadAssignmentScreen({Key? key}) : super(key: key);

  @override
  State<UploadAssignmentScreen> createState() => _UploadAssignmentScreenState();
}

class _UploadAssignmentScreenState extends State<UploadAssignmentScreen> {
  int selectedTab = 0; // 0: مذكرة / واجب, 1: رفع امتحان (صورة ورقة الأسئلة)
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController scoreController = TextEditingController(text: '100');
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  File? selectedFile;
  Uint8List? fileBytes;
  String? fileName;
  bool isUploading = false;

  // Courses list for teacher
  List<Map<String, dynamic>> teacherCourses = [];
  Map<String, dynamic>? selectedCourse;
  bool isLoadingCourses = true;

  // Exam Image picker
  Uint8List? examImageBytes;
  String? examImageName;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadTeacherCourses();
  }

  Future<void> loadTeacherCourses() async {
    setState(() => isLoadingCourses = true);
    try {
      final firebaseService = FirebaseService();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? savedEmail = prefs.getString('email');
      var currentUser = firebaseService.currentUser;
      String currentEmail = (savedEmail ?? currentUser?.email ?? '').toLowerCase();
      String currentUid = currentUser?.uid ?? '';

      var coursesList = await firebaseService.getCollection('courses');
      teacherCourses.clear();

      for (var c in coursesList) {
        String cEmail = (c['teacherEmail'] ?? '').toString().toLowerCase();
        String cUid = (c['teacherUid'] ?? '').toString();
        bool isMine = false;
        if (currentEmail.isNotEmpty && cEmail == currentEmail) {
          isMine = true;
        } else if (currentUid.isNotEmpty && cUid == currentUid) {
          isMine = true;
        } else if (cEmail.isEmpty && cUid.isEmpty) {
          if (currentEmail == 'teacher@gmail.com' || currentEmail.isEmpty) {
            isMine = true;
          }
        }

        if (isMine) {
          teacherCourses.add(c);
        }
      }

      if (teacherCourses.isNotEmpty) {
        selectedCourse = teacherCourses.first;
      }
    } catch (e) {
      print("Load courses error: $e");
    } finally {
      if (mounted) setState(() => isLoadingCourses = false);
    }
  }

  Future<void> pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'txt'],
        withData: true,
      );
      if (result != null) {
        setState(() {
          fileName = result.files.single.name;
          fileBytes = result.files.single.bytes;
          if (result.files.single.path != null) {
            selectedFile = File(result.files.single.path!);
          }
        });
        Get.snackbar("نجاح", "تم اختيار الملف بنجاح: $fileName", backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("خطأ", "فشل اختيار الملف: $e", backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> pickExamImage() async {
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          examImageBytes = bytes;
          examImageName = picked.name;
        });
      }
    } catch (e) {
      print("Pick exam image error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'إدارة المذكرات والامتحانات',
          style: TextStyle(
            color: Colors.black87,
            fontFamily: 'Janna LT Regular',
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Smart Tab Selector
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedTab = 0),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        decoration: BoxDecoration(
                          color: selectedTab == 0 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: selectedTab == 0
                              ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "رفع مذكرة / واجب",
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Janna LT Regular',
                            color: selectedTab == 0 ? primaryColor : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedTab = 1),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        decoration: BoxDecoration(
                          color: selectedTab == 1 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: selectedTab == 1
                              ? [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "رفع امتحان (صورة ورقة الأسئلة)",
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Janna LT Regular',
                            color: selectedTab == 1 ? primaryColor : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            Container(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "اختر الدورة أو البرنامج التابع له",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    isLoadingCourses
                        ? const Center(child: CircularProgressIndicator())
                        : teacherCourses.isEmpty
                            ? Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade50,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: Colors.amber.shade300),
                                ),
                                child: Text(
                                  "لا توجد دورات مضافة بعد. يرجى إضافة دورة أولاً.",
                                  style: TextStyle(fontSize: 12.sp, color: Colors.amber.shade900, fontFamily: 'Janna LT Regular'),
                                ),
                              )
                            : DropdownButtonFormField<Map<String, dynamic>?>(
                                value: selectedCourse,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide(color: Colors.grey.shade300)),
                                ),
                                hint: const Text("اختر الدورة", style: TextStyle(fontFamily: 'Janna LT Regular')),
                                items: teacherCourses.map((course) {
                                  return DropdownMenuItem<Map<String, dynamic>?>(
                                    value: course,
                                    child: Text(course['name'] ?? course['title'] ?? 'دورة تدريبية', style: const TextStyle(fontFamily: 'Janna LT Regular')),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    selectedCourse = val;
                                  });
                                },
                              ),
                    SizedBox(height: 16.h),
                    Text(
                      selectedTab == 0 ? "عنوان المذكرة أو الواجب" : "عنوان الاختبار",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    CustomTextField(
                      hintText: selectedTab == 0 ? 'أدخل عنوان المذكرة...' : 'أدخل عنوان الامتحان النهائي...',
                      controller: titleController,
                      validator: (val) => val == null || val.isEmpty ? 'يرجى إدخال العنوان' : null,
                    ),
                    SizedBox(height: 16.h),
                    if (selectedTab == 1) ...[
                      Text(
                        "الدرجة الكلية",
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      CustomTextField(
                        hintText: '100',
                        controller: scoreController,
                      ),
                      SizedBox(height: 16.h),
                    ],
                    Text(
                      "الوصف والتعليمات",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    CustomTextField(
                      hintText: 'اكتب الشروط والتعليمات للطلاب...',
                      controller: descController,
                      maxLines: 3,
                    ),
                    SizedBox(height: 20.h),

                    if (selectedTab == 0) ...[
                      Text(
                        "ملف المذكرة / الواجب (PDF)",
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      InkWell(
                        onTap: pickFile,
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.grey.shade200, width: 1),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.upload_file_rounded, color: primaryColor, size: 24.sp),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Text(
                                  fileName ?? "اختر ملف PDF أو مستند...",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontFamily: 'Janna LT Regular',
                                    color: fileName != null ? Colors.black87 : Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      Divider(height: 30.h),
                      Text(
                        "صورة ورقة الأسئلة (سيقوم الطالب بتحميلها وحلها وإعادة رفعها للتصحيح)",
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                          color: primaryColor,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      InkWell(
                        onTap: pickExamImage,
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          height: 180.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: Colors.grey.shade200, width: 1),
                          ),
                          child: examImageBytes == null
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate_rounded, size: 40.sp, color: primaryColor),
                                      SizedBox(height: 8.h),
                                      Text(
                                        "اضغط لاختيار صورة ورقة الامتحان من الجهاز",
                                        style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600, fontFamily: 'Janna LT Regular'),
                                      ),
                                    ],
                                  ),
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(16.r),
                                  child: Image.memory(examImageBytes!, fit: BoxFit.cover, width: double.infinity),
                                ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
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
          child: isUploading
              ? const Center(child: CircularProgressIndicator())
              : SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: customElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        if (selectedCourse == null) {
                          Get.snackbar("تنبيه", "يرجى اختيار الدورة التابع لها هذا المحتوى", backgroundColor: Colors.orange, colorText: Colors.white);
                          return;
                        }
                        if (selectedTab == 0 && fileBytes == null && selectedFile == null) {
                          Get.snackbar("تنبيه", "يرجى اختيار ملف المذكرة أو الواجب أولاً", backgroundColor: Colors.orange, colorText: Colors.white);
                          return;
                        }
                        if (selectedTab == 1 && examImageBytes == null) {
                          Get.snackbar("تنبيه", "يرجى اختيار صورة ورقة الامتحان أولاً", backgroundColor: Colors.orange, colorText: Colors.white);
                          return;
                        }

                        setState(() => isUploading = true);
                        try {
                          final firebaseService = FirebaseService();
                          String examImageBase64 = '';
                          if (examImageBytes != null) {
                            examImageBase64 = "data:image/png;base64,${base64Encode(examImageBytes!)}";
                          }

                          String fileBase64 = '';
                          if (fileBytes != null) {
                            fileBase64 = "data:application/pdf;base64,${base64Encode(fileBytes!)}";
                          }

                          await firebaseService.addDocument('assignments', {
                            'title': titleController.text,
                            'description': descController.text,
                            'type': selectedTab == 0 ? 'assignment' : 'image_exam',
                            'score': scoreController.text,
                            'fileName': fileName ?? 'مذكرة تعليمية',
                            'fileData': fileBase64,
                            'examImage': examImageBase64,
                            'programId': selectedCourse!['id'] ?? 1,
                            'programTitle': selectedCourse!['name'] ?? selectedCourse!['title'] ?? '',
                            'instructor': 'د. أحمد الشريف',
                            'createdAt': DateTime.now().toIso8601String(),
                          });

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
                                    selectedTab == 0 ? "تم حفظ ونشر المذكرة/الواجب بنجاح!" : "تم حفظ ونشر الامتحان بنجاح!",
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna LT Regular',
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    "تمت إضافة المحتوى إلى لوحة التحكم وقاعدة البيانات.",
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
                                        Navigator.of(ctx).pop(); // close dialog
                                        Get.back(); // go back from screen
                                      },
                                      child: const Text("حسناً", style: TextStyle(color: Colors.white, fontFamily: 'Janna LT Regular')),
                                    ),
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
                    },
                    text: selectedTab == 0 ? 'نشر المذكرة أو الواجب للدورة' : 'نشر الامتحان للدورة المحددة',
                  ),
                ),
        ),
      ),
    );
  }
}
