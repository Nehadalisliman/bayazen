import 'package:e_learning/Screens/celebrity/celeb_messages_screen.dart';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CourseStudentsScreen extends StatefulWidget {
  final String courseTitle;

  const CourseStudentsScreen({Key? key, required this.courseTitle}) : super(key: key);

  @override
  State<CourseStudentsScreen> createState() => _CourseStudentsScreenState();
}

class _CourseStudentsScreenState extends State<CourseStudentsScreen> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  final FirebaseService _fb = FirebaseService();
  List<Map<String, dynamic>> courseStudents = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourseStudents();
  }

  Future<void> _loadCourseStudents() async {
    try {
      final enrollments = await _fb.getCourseEnrollments('', courseTitle: widget.courseTitle);
      if (enrollments.isNotEmpty) {
        setState(() {
          courseStudents = enrollments.map((e) => {
            'name': e['studentName'] ?? e['studentEmail'] ?? 'طالب مشترك',
            'phone': e['studentPhone'] ?? '+20 1012345678',
            'progress': '${e['progress'] ?? 0}%',
            'isPaid': e['isPaid'] ?? true,
            'image': e['studentImage'] ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500',
          }).toList();
          isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint("Error fetching course students: $e");
    }

    // Default sample data fallback if no enrollments in DB
    setState(() {
      courseStudents = [
        {
          'name': 'محمد خالد عبد الله',
          'phone': '+20 1012345678',
          'progress': '90%',
          'isPaid': true,
          'image': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500',
        },
        {
          'name': 'سارة أحمد محمود',
          'phone': '+20 1098765432',
          'progress': '95%',
          'isPaid': false,
          'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=500',
        },
      ];
      isLoading = false;
    });
  }

  void _showRateStudentDialog(BuildContext context, String studentName) {
    final TextEditingController reviewController = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("تقييم وإرسال تقدير للطالب: $studentName", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 14.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("التقدير والتقييم:", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')),
            SizedBox(height: 8.h),
            Row(
              children: List.generate(5, (index) => const Icon(Icons.star_rounded, color: Colors.amber, size: 28)),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "اكتب رسالة تقدير وإثادة لاجتهاد الطالب (مثال: طالب مجتهد ومتميز جداً)...",
                hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: Colors.grey.shade400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  Get.back();
                  Get.snackbar("نجاح", "تم إرسال التقييم وشهادة التقدير للطالب بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                },
                child: Text("إرسال التقييم للطالب", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var filteredStudents = courseStudents.where((s) {
      return (s['name'] ?? '').toString().toLowerCase().contains(searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "طلاب دورة: ${widget.courseTitle}",
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            children: [
              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (val) {
                    setState(() => searchQuery = val.trim().toLowerCase());
                  },
                  decoration: InputDecoration(
                    hintText: "ابحث عن طالب في هذه الدورة...",
                    hintStyle: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.grey.shade400,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF00A3EF), size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Students List
              filteredStudents.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 40.h),
                        child: Text(
                          "لا يوجد طلاب مسجلون في هذه الدورة حالياً",
                          style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredStudents.length,
                      itemBuilder: (context, index) {
                        final s = filteredStudents[index];
                        final name = s['name'];
                        final phone = s['phone'];
                        final progress = s['progress'];
                        final isPaid = s['isPaid'];
                        final image = s['image'];

                        return Container(
                          margin: EdgeInsets.only(bottom: 12.h),
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              AppImage(
                                imageUrl: image,
                                width: 44.r,
                                height: 44.r,
                                borderRadius: BorderRadius.circular(22.r),
                                fit: BoxFit.cover,
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Janna LT Regular',
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                          decoration: BoxDecoration(
                                            color: isPaid ? Colors.green.shade50 : Colors.orange.shade50,
                                            borderRadius: BorderRadius.circular(6.r),
                                          ),
                                          child: Text(
                                            isPaid ? "مدفوع ✓" : "غير مدفوع ✗",
                                            style: TextStyle(
                                              fontSize: 8.5.sp,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Janna LT Regular',
                                              color: isPaid ? Colors.green.shade700 : Colors.orange.shade800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      "موبايل: $phone • الإنجاز: $progress",
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        fontFamily: 'Janna LT Regular',
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFE3F2FD),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                                ),
                                onPressed: () {
                                  _showRateStudentDialog(context, name);
                                },
                                icon: const Icon(Icons.star_rounded, size: 14, color: Colors.amber),
                                label: Text("تقييم", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: const Color(0xFF1976D2), fontWeight: FontWeight.bold)),
                              ),
                              SizedBox(width: 4.w),
                              IconButton(
                                icon: Icon(Icons.chat_bubble_outline_rounded, color: primaryColor, size: 20.sp),
                                onPressed: () {
                                  Get.to(() => const CelebMessagesScreen());
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
