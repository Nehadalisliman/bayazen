import 'package:e_learning/Controllers/admin/admin_controller.dart';
import 'package:e_learning/Screens/admin/admin_login_screen.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminController controller = Get.isRegistered<AdminController>() ? Get.find<AdminController>() : Get.put(AdminController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
          "لوحة تحكم المشرف العام (Admin)",
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.red),
            onPressed: () {
              Get.defaultDialog(
                title: "تسجيل الخروج",
                middleText: "هل أنت متأكد من تسجيل الخروج من لوحة الأدمن؟",
                textConfirm: "نعم",
                textCancel: "إلغاء",
                confirmTextColor: Colors.white,
                onConfirm: () {
                  Get.offAll(() => AdminLoginScreen());
                },
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primaryColor,
          labelStyle: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular'),
          unselectedLabelStyle: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular'),
          tabs: const [
            Tab(text: "المدرسين"),
            Tab(text: "الطلاب"),
            Tab(text: "الدورات"),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top System Overview Stats Bar
            Container(
              padding: EdgeInsets.all(16.w),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(child: Obx(() => _buildStatBox("المدرسين", controller.totalTeachersCount.value.toString(), Icons.school_rounded, const Color(0xFFE3F2FD), const Color(0xFF1976D2)))),
                  SizedBox(width: 10.w),
                  Expanded(child: Obx(() => _buildStatBox("الطلاب", controller.totalStudentsCount.value.toString(), Icons.people_alt_rounded, const Color(0xFFE8F5E9), const Color(0xFF2E7D32)))),
                  SizedBox(width: 10.w),
                  Expanded(child: Obx(() => _buildStatBox("الدورات", controller.totalCoursesCount.value.toString(), Icons.menu_book_rounded, const Color(0xFFFFF3E0), const Color(0xFFE65100)))),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildTeachersTab(),
                  _buildStudentsTab(),
                  _buildCoursesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String title, String count, IconData icon, Color bg, Color iconColor) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: bg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: bg),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
                SizedBox(height: 2.h),
                Text(count, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeachersTab() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.allTeachers.isEmpty) {
        return Center(child: Text("لا توجد مذكرات أو مدرسين مسجلين", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)));
      }
      return ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: controller.allTeachers.length,
        itemBuilder: (context, index) {
          final t = controller.allTeachers[index];
          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Text((t['name'] ?? 'م')[0], style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t['name'] ?? 'معلم جديد', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                      SizedBox(height: 2.h),
                      Text("${t['spec'] ?? ''} • ${t['email'] ?? ''}", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  onPressed: () {
                    controller.deleteTeacher(t['id']?.toString() ?? index.toString());
                  },
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildStudentsTab() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.allStudents.isEmpty) {
        return Center(child: Text("لا يوجد طلاب مسجلون", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)));
      }
      return ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: controller.allStudents.length,
        itemBuilder: (context, index) {
          final s = controller.allStudents[index];
          final isPaid = s['isPaid'] ?? true;
          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: Colors.green.shade50,
                  child: Text((s['fullname'] ?? s['name'] ?? 'ط')[0], style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(s['fullname'] ?? s['name'] ?? 'طالب', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: isPaid ? Colors.green.shade50 : Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(isPaid ? "مدفوع ✓" : "غير مدفوع ✗", style: TextStyle(fontSize: 8.5.sp, fontWeight: FontWeight.bold, color: isPaid ? Colors.green.shade700 : Colors.orange.shade800)),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text("${s['course'] ?? ''} • موبايل: ${s['phone'] ?? '+20 1012345678'}", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  onPressed: () {
                    controller.deleteStudent(s['id']?.toString() ?? index.toString());
                  },
                ),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildCoursesTab() {
    return Obx(() {
      if (controller.allCourses.isEmpty) {
        return Center(child: Text("لا توجد دورات مضافة", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)));
      }
      return ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: controller.allCourses.length,
        itemBuilder: (context, index) {
          final c = controller.allCourses[index];
          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(12.r)),
                  child: Icon(Icons.menu_book_rounded, color: const Color(0xFFE65100), size: 22.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c['name'] ?? 'دورة تعليمية', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                      SizedBox(height: 2.h),
                      Text("المعلم: ${c['teacher'] ?? 'د. أحمد الشريف'} • عدد الطلاب: ${c['studentsCount'] ?? 120}", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
