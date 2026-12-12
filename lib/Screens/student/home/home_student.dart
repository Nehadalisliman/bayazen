import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/Controllers/student/student_home_controller.dart';
import 'package:e_learning/Controllers/student/favorite_controller.dart';
import 'package:e_learning/core/global/globalloading.dart';
import 'package:e_learning/Screens/student/student_browsing/student_browsing.dart';
import 'package:e_learning/Screens/student/student_courses_screen.dart';
import 'package:e_learning/Screens/student/student_lectures_screen.dart';
import 'package:e_learning/Screens/student/auth/student_login_screen.dart';
import 'package:e_learning/Screens/celebrity/auth/login_celebrity_screen.dart';
import 'package:e_learning/Screens/student/profile/student_profile.dart';
import 'package:e_learning/Screens/student/channels_screen.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';
import 'package:e_learning/Screens/celebrity/custom_switch_state.dart';
import 'package:e_learning/Widgets/custom_elevated_button.dart';
import 'package:e_learning/Widgets/custom_text.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:e_learning/Screens/student/student_notifications_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:e_learning/Widgets/fade_in_slide.dart';

class HomeStudent extends StatelessWidget {
  HomeStudent({Key? key}) : super(key: key);

  final controller = Get.put<StudentHomeController>(StudentHomeController());
  final FavoriteController favController = Get.put(FavoriteController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F6F9),
      body: RefreshIndicator(
        color: primaryColor,
        onRefresh: () async {
          await controller.getPrograms();
          return Future.value(true);
        },
        child: FadeInSlide(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            children: [
              // 1. Top Header (Greeting & Avatar matching reference image 1)
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withOpacity(0.18),
                      primaryColor.withOpacity(0.04),
                      Colors.white,
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: primaryColor.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    // Menu Button on right (RTL)
                    InkWell(
                      onTap: () => _showStudentDrawer(context),
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                        ),
                        child: Icon(Icons.menu_rounded, color: primaryColor, size: 20.sp),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Stack(
                      children: [
                        AppImage(
                          imageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500',
                          width: 44.r,
                          height: 44.r,
                          borderRadius: BorderRadius.circular(22.r),
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          bottom: 1,
                          right: 1,
                          child: Container(
                            width: 10.r,
                            height: 10.r,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() => Row(
                            children: [
                              Text(
                                "أهلاً بك، ",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.black87,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  "${controller.fullName.value} ✨",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Janna LT Regular',
                                    color: primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          )),
                          SizedBox(height: 2.h),
                          Text(
                            "أهلاً بك في منصة التدريس الذكية ومتابعة التعلم",
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Notification Bell
                    InkWell(
                      onTap: () {
                        if (Get.isRegistered<StudentHomeController>()) {
                          Get.find<StudentHomeController>().changeTab(3);
                        } else {
                          Get.to(() => const StudentNotificationsScreen());
                        }
                      },
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                        ),
                        child: Stack(
                          children: [
                            Icon(Icons.notifications_none_rounded, color: primaryColor, size: 20.sp),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                width: 7.r,
                                height: 7.r,
                                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              // 2. Top 4 Student-Focused Quick Action Buttons (Live Broadcast, Ratings, My Courses, Favorites)
              Row(
                children: [
                  Expanded(
                    child: _buildStudentActionCard(
                      "بث مباشر",
                      Icons.live_tv_rounded,
                      primaryColor.withOpacity(0.12),
                      primaryColor,
                      () => Get.to(() => const StudentLecturesScreen()),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildStudentActionCard(
                      "التقييمات",
                      Icons.star_rounded,
                      primaryColor.withOpacity(0.12),
                      primaryColor,
                      () => _showRatingsDialog(context),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildStudentActionCard(
                      "دوراتي",
                      Icons.menu_book_rounded,
                      primaryColor.withOpacity(0.12),
                      primaryColor,
                      () => Get.to(() => const StudentCoursesScreen(initialTabIndex: 0)),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _buildStudentActionCard(
                      "المفضلة",
                      Icons.favorite_rounded,
                      primaryColor.withOpacity(0.12),
                      primaryColor,
                      () => Get.to(() => const StudentCoursesScreen(initialTabIndex: 2)),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20.h),

              // 3. "متابعة التعلم" Banner
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                child: Text(
                  "متابعة التعلم",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.black87,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFF8F9FA),
                      Color(0xFFE9ECEF),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "دورة Flutter & Dart الشاملة",
                            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            "65% وجدية درس",
                            style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                          ),
                          SizedBox(height: 12.h),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6.r),
                            child: LinearProgressIndicator(
                              value: 0.65,
                              minHeight: 6.h,
                              color: primaryColor,
                              backgroundColor: Colors.grey.shade300,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                            ),
                            onPressed: () {},
                            child: Text(
                              "استكمال الدرس",
                              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
                      ),
                      child: Icon(Icons.flutter_dash, color: primaryColor, size: 32.sp),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20.h),

              // 4. "استكشاف الدورات" Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "استكشاف الدورات",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.black87,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.to(() => const StudentBrowsing());
                    },
                    child: Text(
                      "الكل",
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),

              // 5. Courses Grid
              Obx(() {
                if (controller.isProgramsLoading.value) {
                  return const Center(child: GlobalLoading());
                }
                if (controller.progData.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.h),
                      child: Text(
                        "لا توجد كورسات متاحة حالياً",
                        style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey),
                      ),
                    ),
                  );
                }
                return _buildStudentCoursesGrid(context, controller);
              }),

              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentActionCard(String title, IconData icon, Color bgColor, Color iconColor, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 20.sp),
              ),
              SizedBox(height: 6.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentCoursesGrid(BuildContext context, StudentHomeController controller) {
    double width = MediaQuery.of(context).size.width;
    int crossAxisCount = width > 900 ? 3 : 2;

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 14.w,
        mainAxisSpacing: 14.h,
        childAspectRatio: 0.70,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.progData.length,
      itemBuilder: (context, index) {
        final program = controller.progData[index];
        final courseId = program.id is int ? program.id.toString() : program.id.toString();
        final studentCount = (120 + (index * 47)) % 300;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16.r),
              onTap: () {
                Get.to(() => CustomSwitchState(
                      isBrowsing: true,
                      programID: program.id is int ? program.id : int.tryParse(program.id.toString()) ?? 1,
                      programTitle: program.name,
                    ));
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thumbnail with Overlays (Matching teacher card style without edit)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(16.r), topRight: Radius.circular(16.r)),
                        child: AppImage(
                          height: 85.h,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          imageUrl: program.image ?? '',
                        ),
                      ),
                      // Top-Right Pill Badge
                      Positioned(
                        top: 8.h,
                        right: 8.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6.r,
                                height: 6.r,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                "دورة تعليمية",
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Top-Left Favorite Heart Button
                      Positioned(
                        top: 8.h,
                        left: 8.w,
                        child: Obx(() {
                          final isFav = favController.isFavorite(courseId);
                          return InkWell(
                            onTap: () => favController.toggleFavorite(courseId),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)],
                              ),
                              child: Icon(
                                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: isFav ? Colors.red : Colors.grey.shade700,
                                size: 16.sp,
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.group_rounded, size: 12.sp, color: primaryColor),
                                  SizedBox(width: 4.w),
                                  Flexible(
                                    child: Text(
                                      "$studentCount طالب مسجل",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9.5.sp,
                                        fontFamily: 'Janna LT Regular',
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                program.name ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                program.description ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 9.5.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade500),
                              ),
                            ],
                          ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                                padding: EdgeInsets.symmetric(vertical: 2.h),
                              ),
                              onPressed: () {
                                Get.to(() => CustomSwitchState(
                                      isBrowsing: true,
                                      programID: program.id is int ? program.id : int.tryParse(program.id.toString()) ?? 1,
                                      programTitle: program.name,
                                    ));
                              },
                              child: Text(
                                "التفاصيل",
                                style: TextStyle(
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showRatingsDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber),
            SizedBox(width: 8.w),
            Text("تقديرات وتقييمات المعلمين لك", style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text("ممتاز 🌟", style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
                  SizedBox(width: 8.w),
                  Row(
                    children: List.generate(5, (index) => const Icon(Icons.star, color: Colors.amber, size: 16)),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text("آراء وتقديرات أساتذتك عن اجتهادك وأدائك في الدورات", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
              SizedBox(height: 14.h),
              _buildRatingItem("معلم Flutter", "طالب مجتهد جداً، أداء ممتاز في الواجبات والامتحانات.", "5.0"),
              SizedBox(height: 10.h),
              _buildRatingItem("أ. خالد الفاروق (معلم علوم البيانات)", "مشاركة فعالة وحرص دائم على الفهم والتطبيق العملي.", "4.9"),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                height: 42.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                  ),
                  onPressed: () {
                    Get.back();
                  },
                  child: Text("إغلاق", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13.sp)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingItem(String name, String comment, String rating) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  SizedBox(width: 4.w),
                  Text(rating, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                ],
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Text(comment, style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  void _showStudentDrawer(BuildContext context) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        clipBehavior: Clip.antiAlias,
        child: Container(
          width: 320.w,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24.r),
                    topRight: Radius.circular(24.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                      onPressed: () {
                        Get.back();
                      },
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "طالب بايزين",
                          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          "منصة بيازين التعليمية",
                          style: TextStyle(fontSize: 10.5.sp, fontFamily: 'Janna LT Regular', color: Colors.white70),
                        ),
                      ],
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.person, color: primaryColor, size: 22.sp),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildDrawerItem("الرئيسية", Icons.home_rounded, () {
                        Get.back();
                        if (Get.isRegistered<StudentHomeController>()) {
                          Get.find<StudentHomeController>().changeTab(0);
                        }
                      }),
                      SizedBox(height: 4.h),
                      _buildDrawerItem("استكشاف الدورات", Icons.search_rounded, () {
                        Get.back();
                        Get.to(() => const StudentBrowsing());
                      }),
                      SizedBox(height: 4.h),
                      _buildDrawerItem("إشعاراتي", Icons.notifications_none_rounded, () {
                        Get.back();
                        if (Get.isRegistered<StudentHomeController>()) {
                          Get.find<StudentHomeController>().changeTab(3);
                        } else {
                          Get.to(() => const StudentNotificationsScreen());
                        }
                      }),
                      SizedBox(height: 4.h),
                      _buildDrawerItem("الملف الشخصي", Icons.person_outline_rounded, () {
                        Get.back();
                        if (Get.isRegistered<StudentHomeController>()) {
                          Get.find<StudentHomeController>().changeTab(4);
                        } else {
                          Get.to(() => UpdateStudentScreen());
                        }
                      }),
                      const Divider(height: 16),
                      _buildDrawerItem("تسجيل الدخول كمؤثر / معلم", Icons.admin_panel_settings_outlined, () {
                        Get.back();
                        Get.to(() => LoginCelebrityScreen());
                      }, color: primaryColor),
                      SizedBox(height: 4.h),
                      _buildDrawerItem("تسجيل الخروج", Icons.logout_rounded, () {
                        SharedPrefHelper.clear();
                        Get.offAll(() => StudentBottomNavBar());
                      }, color: Colors.red),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierColor: Colors.black.withOpacity(0.5),
    );
  }

  Widget _buildDrawerItem(String title, IconData icon, VoidCallback onTap, {Color color = Colors.black87}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Get.back();
          onTap();
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna LT Regular',
                  color: color,
                ),
              ),
              Container(
                padding: EdgeInsets.all(7.w),
                decoration: BoxDecoration(
                  color: color == Colors.red
                      ? Colors.red.shade50
                      : color == primaryColor
                          ? primaryColor.withOpacity(0.1)
                          : const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, color: color, size: 18.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
