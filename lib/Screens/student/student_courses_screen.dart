import 'package:e_learning/Controllers/student/student_home_controller.dart';
import 'package:e_learning/Controllers/student/favorite_controller.dart';
import 'package:e_learning/Screens/celebrity/custom_switch_state.dart';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/activepieces_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:e_learning/Screens/student/student_certificate_screen.dart';
import '../auth/universal_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StudentCoursesScreen extends StatefulWidget {
  final int initialTabIndex;
  const StudentCoursesScreen({Key? key, this.initialTabIndex = 0}) : super(key: key);

  @override
  State<StudentCoursesScreen> createState() => _StudentCoursesScreenState();
}

class _StudentCoursesScreenState extends State<StudentCoursesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FavoriteController favController = Get.put(FavoriteController());
  final StudentHomeController homeController = Get.isRegistered<StudentHomeController>() ? Get.find<StudentHomeController>() : Get.put(StudentHomeController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: widget.initialTabIndex);
    homeController.getPrograms();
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
          "دوراتي",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: primaryColor,
          labelStyle: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular'),
          unselectedLabelStyle: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular'),
          tabs: const [
            Tab(text: "نشطة"),
            Tab(text: "مكتملة"),
            Tab(text: "المفضلة"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildActiveCoursesList(),
          _buildCompletedCoursesList(),
          _buildFavoriteCoursesList(),
        ],
      ),
    );
  }

  Widget _buildActiveCoursesList() {
    return GetBuilder<StudentHomeController>(
      builder: (controller) {
        if (controller.isProgramsLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final courses = controller.progData;
        if (courses.isEmpty) {
          return Center(
            child: Text("لا توجد دورات نشطة حالياً", style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)),
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final c = courses[index];
            return _buildCourseCard(c.name ?? 'دورة تعليمية', 'تم إنجاز ${(index * 3 + 4)}/20 درس', c.image ?? '', c.id is int ? c.id : int.tryParse(c.id.toString()) ?? 1);
          },
        );
      },
    );
  }

  Widget _buildCompletedCoursesList() {
    return GetBuilder<StudentHomeController>(
      builder: (controller) {
        final courses = controller.progData;
        if (courses.isEmpty) {
          return Center(
            child: Text("لا توجد دورات مكتملة حالياً", style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)),
          );
        }
        final c = courses.first;
        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          children: [
            _buildCourseCard('${c.name ?? 'دورة'} (مكتملة)', 'مكتمل بنسبة 100%', c.image ?? '', c.id is int ? c.id : int.tryParse(c.id.toString()) ?? 1),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade700,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                padding: EdgeInsets.symmetric(vertical: 12.h),
              ),
              onPressed: () {
                Get.to(() => StudentCertificateScreen(
                      studentName: SharedPrefHelper.getPref('fullname') ?? 'أحمد محمد',
                      courseName: c.name ?? 'دورة تطوير تطبيقات الموبايل بـ Flutter',
                    ));
              },
              icon: const Icon(Icons.workspace_premium_rounded, color: Colors.white),
              label: Text("عرض ونشر شهادة الإتمام 🎓", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFavoriteCoursesList() {
    return Obx(() {
      final favIds = favController.favoriteCourseIds;
      final allCourses = homeController.progData;
      final favoriteCourses = allCourses.where((c) => favIds.contains(c.id.toString())).toList();

      if (favoriteCourses.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite_border_rounded, size: 50.sp, color: Colors.grey.shade400),
              SizedBox(height: 10.h),
              Text(
                "لا توجد دورات في قائمة المفضلة حالياً",
                style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        itemCount: favoriteCourses.length,
        itemBuilder: (context, index) {
          final c = favoriteCourses[index];
          final cId = c.id.toString();

          return Container(
            margin: EdgeInsets.only(bottom: 14.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: AppImage(imageUrl: c.image ?? '', width: 70.w, height: 70.h, fit: BoxFit.cover),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name ?? '',
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        c.description ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                            ),
                            onPressed: () {
                              Get.to(() => CustomSwitchState(
                                    isBrowsing: true,
                                    programID: c.id is int ? c.id : int.tryParse(c.id.toString()) ?? 1,
                                    programTitle: c.name,
                                  ));
                            },
                            child: Text("ابدأ الآن", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                          ),
                          IconButton(
                            onPressed: () => favController.toggleFavorite(cId),
                            icon: const Icon(Icons.favorite_rounded, color: Colors.red),
                          ),
                        ],
                      ),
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

  Widget _buildCourseCard(String title, String progress, String image, int courseId) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: AppImage(imageUrl: image, width: 70.w, height: 70.h, fit: BoxFit.cover),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                ),
                SizedBox(height: 4.h),
                Text(
                  progress,
                  style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                ),
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                    ),
                    onPressed: () async {
                      final token = SharedPrefHelper.getPref('token');
                      final email = SharedPrefHelper.getPref('email');
                      final name = SharedPrefHelper.getPref('name') ?? 'طالب بايزين';

                      if (token == null || token.isEmpty) {
                        Get.defaultDialog(
                          title: "تسجيل الدخول مطلوب",
                          middleText: "يرجى تسجيل الدخول بحسابك أولاً لتتمكن من البدء في الكورس وتسجيل حضورك.",
                          textConfirm: "تسجيل الدخول",
                          textCancel: "إلغاء",
                          confirmTextColor: Colors.white,
                          onConfirm: () {
                            Get.back();
                            Get.to(() => const UniversalLoginScreen());
                          },
                        );
                        return;
                      }

                      await ActivepiecesService.sendStudentToAutomation(
                        name: name,
                        email: email ?? 'student@bayzin.com',
                        course: title,
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تسجيلك في الكورس بنجاح وتم إرسال البيانات للـ Automation! 🎉')),
                      );
                      Get.to(() => CustomSwitchState(
                            isBrowsing: true,
                            programID: courseId,
                            programTitle: title,
                          ));
                    },
                    child: Text("ابدأ الآن", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
