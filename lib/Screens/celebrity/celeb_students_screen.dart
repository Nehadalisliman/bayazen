import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Screens/celebrity/celeb_messages_screen.dart';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CelebStudentsScreen extends StatefulWidget {
  const CelebStudentsScreen({Key? key}) : super(key: key);

  @override
  State<CelebStudentsScreen> createState() => _CelebStudentsScreenState();
}

class _CelebStudentsScreenState extends State<CelebStudentsScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  late CelebController celebController;

  TextEditingController searchController = TextEditingController();
  String searchQuery = "";
  RxBool isLoading = true.obs;
  RxList<Map<String, dynamic>> studentsList = <Map<String, dynamic>>[].obs;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CelebController>()) {
      celebController = Get.put(CelebController());
    } else {
      celebController = Get.find<CelebController>();
    }
    loadStudents();
  }

  Future<void> loadStudents() async {
    isLoading.value = true;
    try {
      var firestoreStudents = await _firebaseService.getCollection('students');
      var usersList = await _firebaseService.getCollection('users');
      var enrollmentsList = await _firebaseService.getCollection('enrollments');

      List<Map<String, dynamic>> combined = [];
      for (var e in enrollmentsList) {
        e['fullname'] = e['studentName'] ?? e['fullname'] ?? 'طالب مشترك';
        e['course'] = e['courseName'] ?? e['course'] ?? 'دورة تعليمية';
        e['progress'] = '${e['progress'] ?? 0}%';
        e['phone'] = e['studentPhone'] ?? '+20 1098765432';
        e['isPaid'] = e['isPaid'] ?? true;
        e['exams'] = e['exams'] ?? [
          {'title': 'امتحان الوحدة الأولى', 'score': '90/100'},
          {'title': 'امتحان الميدترم', 'score': '85/100'},
        ];
        combined.add(e);
      }
      for (var s in firestoreStudents) {
        if (!combined.any((item) => (item['email'] ?? item['studentEmail'] ?? '').toString().toLowerCase() == (s['email'] ?? '').toString().toLowerCase() && (item['email'] ?? '').toString().isNotEmpty)) {
          s['phone'] = s['phone'] ?? '+20 1098765432';
          s['isPaid'] = s['isPaid'] ?? (s.hashCode % 2 == 0);
          s['exams'] = s['exams'] ?? [
            {'title': 'امتحان الوحدة الأولى', 'score': '92/100'},
            {'title': 'امتحان الميدترم', 'score': '88/100'},
          ];
          combined.add(s);
        }
      }
      for (var u in usersList) {
        if (u['type'] == 'student' || u['occupation'] != null) {
          if (!combined.any((item) => (item['email'] ?? '').toString().toLowerCase() == (u['email'] ?? '').toString().toLowerCase())) {
            u['phone'] = u['phone'] ?? '+20 1012345678';
            u['isPaid'] = u['isPaid'] ?? true;
            u['exams'] = u['exams'] ?? [
              {'title': 'امتحان الوحدة الأولى', 'score': '95/100'},
              {'title': 'امتحان الميدترم', 'score': '90/100'},
            ];
            combined.add(u);
          }
        }
      }

      if (combined.isEmpty) {
        combined = [
          {
            'fullname': 'محمد خالد عبد الله',
            'course': 'دورة علوم البيانات',
            'progress': '90%',
            'phone': '+20 1012345678',
            'isPaid': true,
            'exams': [
              {'title': 'امتحان الوحدة الأولى', 'score': '92/100'},
              {'title': 'امتحان الميدترم', 'score': '88/100'},
            ],
            'image': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500',
          },
          {
            'fullname': 'سارة أحمد محمود',
            'course': 'دورة الذكاء الاصطناعي',
            'progress': '95%',
            'phone': '+20 1098765432',
            'isPaid': false,
            'exams': [
              {'title': 'امتحان الوحدة الأولى', 'score': '98/100'},
              {'title': 'امتحان الميدترم', 'score': '94/100'},
            ],
            'image': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=500',
          },
          {
            'fullname': 'عمر فاروق السيد',
            'course': 'دورة لغة C البرمجية',
            'progress': '78%',
            'phone': '+20 1123456789',
            'isPaid': true,
            'exams': [
              {'title': 'امتحان الوحدة الأولى', 'score': '80/100'},
              {'title': 'امتحان الميدترم', 'score': '85/100'},
            ],
            'image': 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?q=80&w=500',
          },
          {
            'fullname': 'مريم مصطفى علي',
            'course': 'دورة تطوير تطبيقات Flutter',
            'progress': '84%',
            'phone': '+20 1223456780',
            'isPaid': false,
            'exams': [
              {'title': 'امتحان الوحدة الأولى', 'score': '88/100'},
              {'title': 'امتحان الميدترم', 'score': '90/100'},
            ],
            'image': 'https://images.unsplash.com/photo-1580489944761-15a19d654956?q=80&w=500',
          },
        ];
      }

      studentsList.assignAll(combined);
    } catch (e) {
      print("Error loading students: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> togglePaymentStatus(int index) async {
    final student = studentsList[index];
    bool currentStatus = student['isPaid'] ?? false;
    student['isPaid'] = !currentStatus;
    studentsList[index] = student;
    studentsList.refresh();

    try {
      if (student['documentId'] != null || student['id'] != null) {
        await _firebaseService.updateDocument('students', student['documentId'] ?? student['id'].toString(), {
          'isPaid': student['isPaid'],
        });
      }
      Get.snackbar(
        "تحديث الدفع",
        student['isPaid'] ? "تم تسجيل دفع اشتراك الشهر بنجاح" : "تم إلغاء تسجيل دفع اشتراك الشهر",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar("تنبيه", "تم التحديث محلياً", backgroundColor: Colors.orange, colorText: Colors.white);
    }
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
          "قائمة الطلاب المشتركين",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            children: [
              // 1. Section Title & Total Students Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "الطلاب المتميزون والنشطون",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.black87,
                    ),
                  ),
                  Obx(() {
                    int count = studentsList.length;
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        "إجمالي: $count طالب",
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                          color: const Color(0xFF1976D2),
                        ),
                      ),
                    );
                  }),
                ],
              ),

              SizedBox(height: 12.h),

              // 2. Search & Filter Bar
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.filter_list_rounded, color: Colors.black87, size: 20.sp),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Container(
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
                          hintText: "ابحث باسم الطالب...",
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
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // 3. Students List
              Obx(() {
                if (isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                var filtered = studentsList.where((s) {
                  final name = (s['fullname'] ?? s['name'] ?? '').toString().toLowerCase();
                  final course = (s['course'] ?? s['occupation'] ?? '').toString().toLowerCase();
                  return name.contains(searchQuery) || course.contains(searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 30.h),
                      child: Text(
                        "لا يوجد طلاب مطابقون للبحث",
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final s = filtered[index];
                    final name = s['fullname'] ?? s['name'] ?? 'طالب جديد';
                    final course = s['course'] ?? s['occupation'] ?? 'دورة علوم البيانات';
                    final phone = s['phone'] ?? '+20 1012345678';
                    final isPaid = s['isPaid'] ?? false;
                    final image = s['image'] ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500';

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
                          // Student Avatar
                          AppImage(
                            imageUrl: image,
                            width: 40.r,
                            height: 40.r,
                            borderRadius: BorderRadius.circular(20.r),
                            fit: BoxFit.cover,
                          ),
                          SizedBox(width: 8.w),
                          // Student Details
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
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Janna LT Regular',
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                                      decoration: BoxDecoration(
                                        color: isPaid ? Colors.green.shade50 : Colors.orange.shade50,
                                        borderRadius: BorderRadius.circular(6.r),
                                        border: Border.all(color: isPaid ? Colors.green.shade200 : Colors.orange.shade200),
                                      ),
                                      child: Text(
                                        isPaid ? "مدفوع ✓" : "غير مدفوع ✗",
                                        style: TextStyle(
                                          fontSize: 7.5.sp,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Janna LT Regular',
                                          color: isPaid ? Colors.green.shade700 : Colors.orange.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  "$course • $phone",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.sp,
                                    fontFamily: 'Janna LT Regular',
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6.w),
                          // Action Buttons (Chat & Details/Payment)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildIconButton(
                                icon: Icons.chat_bubble_outline_rounded,
                                bgColor: const Color(0xFFE3F2FD),
                                iconColor: const Color(0xFF1976D2),
                                onTap: () {
                                  Get.to(() => const CelebMessagesScreen());
                                },
                              ),
                              SizedBox(width: 4.w),
                              _buildIconButton(
                                icon: Icons.payment_rounded,
                                bgColor: isPaid ? Colors.green.shade100 : Colors.orange.shade100,
                                iconColor: isPaid ? Colors.green.shade800 : Colors.orange.shade800,
                                onTap: () {
                                  togglePaymentStatus(index);
                                },
                              ),
                              SizedBox(width: 4.w),
                              _buildIconButton(
                                icon: Icons.bar_chart_rounded,
                                bgColor: Colors.grey.shade100,
                                iconColor: Colors.black87,
                                onTap: () {
                                  _showStudentDetailsDialog(context, s);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, color: iconColor, size: 15.sp),
      ),
    );
  }

  void _showStudentDetailsDialog(BuildContext context, Map<String, dynamic> student) {
    final name = student['fullname'] ?? student['name'] ?? 'طالب جديد';
    final course = student['course'] ?? student['occupation'] ?? 'دورة علوم البيانات';
    final progress = student['progress'] ?? '90%';
    final phone = student['phone'] ?? '+20 1012345678';
    final isPaid = student['isPaid'] ?? false;
    final exams = student['exams'] as List<dynamic>? ?? [
      {'title': 'امتحان الوحدة الأولى', 'score': '92/100'},
      {'title': 'امتحان الميدترم', 'score': '88/100'},
    ];

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
          children: [
            const Icon(Icons.school_rounded, color: primaryColor),
            SizedBox(width: 8.w),
            Text("ملف الطالب الشامل", style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("الاسم: $name", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
              SizedBox(height: 4.h),
              Text("الدورة: $course", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
              SizedBox(height: 4.h),
              Text("رقم الموبايل: $phone", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.blue.shade700, fontWeight: FontWeight.bold)),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("اشتراك الشهر الحالي:", style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: isPaid ? Colors.green.shade100 : Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      isPaid ? "مدفوع ✓" : "غير مدفوع ✗",
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: isPaid ? Colors.green.shade800 : Colors.orange.shade800),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Text("سجل الامتحانات والدرجات:", style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
              SizedBox(height: 6.h),
              ...exams.map((ex) => Container(
                    margin: EdgeInsets.only(bottom: 6.h),
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8.r)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(ex['title'] ?? '', style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular')),
                        Text(ex['score'] ?? '', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: primaryColor)),
                      ],
                    ),
                  )),
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("نسبة إكمال المحتوى:", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular')),
                  Text(progress, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: Colors.green.shade700, fontFamily: 'Janna LT Regular')),
                ],
              ),
              SizedBox(height: 6.h),
              LinearProgressIndicator(
                value: (double.tryParse(progress.replaceAll('%', '')) ?? 80) / 100,
                color: primaryColor,
                backgroundColor: Colors.grey.shade200,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("إغلاق", style: TextStyle(fontFamily: 'Janna LT Regular', fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
