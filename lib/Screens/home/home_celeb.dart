import 'package:e_learning/Widgets/app_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Models/celebrity/program_home_model.dart';
import '../../constants.dart';
import 'package:e_learning/core/shared_pref.dart';
import '../celebrity/add_educational_curricula.dart';
import '../celebrity/live/start_live_session_screen.dart';
import '../celebrity/custom_switch_state.dart';
import '../celebrity/courses/edit_courses_screen.dart';
import '../celebrity/celeb_notifications_screen.dart';
import '../celebrity/celeb_messages_screen.dart';
import '../celebrity/auth/celeb_reset_password.dart';
import '../celebrity/profile_techer/pages/profilePage/profile_details_page.dart';
import 'package:e_learning/Screens/celebrity/courses/teacher_student_submissions_screen.dart';
import 'package:e_learning/Screens/celebrity/quizzes/create_quiz_screen.dart';
import 'package:e_learning/Screens/celebrity/announcements/teacher_announcements_screen.dart';
import '../old_work/identification_screen.dart';

class HomeCeleb extends StatefulWidget {
  HomeCeleb({Key? key}) : super(key: key);

  @override
  State<HomeCeleb> createState() => _HomeCelebState();
}

class _HomeCelebState extends State<HomeCeleb> {
  late CelebController celebController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<CelebController>()) {
      celebController = Get.put(CelebController());
    } else {
      celebController = Get.find<CelebController>();
    }
    celebController.getPrograms();
  }

  void _showEditCourseDialog(BuildContext context, ProgramsHomeData program) {
    Get.to(() => EditCourseCleb(
          courseId: program.documentId ?? program.id,
          title: program.name,
          description: program.description,
          image: program.image,
        ));
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    bool isDesktop = width > 950;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F6F9),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "قائمة المعلم السريعة",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                const Divider(),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22.r,
                        backgroundImage: const NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500'),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              celebController.fullName.value.isNotEmpty ? celebController.fullName.value : 'معلم',
                              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                            ),
                            Text(
                              "تخصص برمجة وتطوير الويب",
                              style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.notifications_none_rounded, color: primaryColor),
                        title: const Text("التنبيهات والإشعارات", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13)),
                        onTap: () {
                          Navigator.pop(context);
                          if (Get.isRegistered<CelebController>()) {
                            Get.find<CelebController>().changeTab(3);
                          } else {
                            Get.to(() => const CelebNotificationsScreen());
                          }
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.quiz_rounded, color: primaryColor),
                        title: const Text("بناء اختبار تفاعلي للطلاب (MCQ)", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13)),
                        onTap: () {
                          Navigator.pop(context);
                          Get.to(() => const CreateQuizScreen());
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.campaign_rounded, color: primaryColor),
                        title: const Text("نشر إعلان / تنبيه عام للطلاب 📢", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13)),
                        onTap: () {
                          Navigator.pop(context);
                          Get.to(() => const TeacherAnnouncementsScreen());
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded, color: primaryColor),
                        title: const Text("الملف الشخصي وتعديل البيانات", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13)),
                        onTap: () {
                          Navigator.pop(context);
                          Get.to(() => ProfileDetailsPage());
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.security_rounded, color: primaryColor),
                        title: const Text("الأمان وتغيير كلمة المرور", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13)),
                        onTap: () {
                          Navigator.pop(context);
                          Get.to(() => CelebResetPassword());
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: Colors.red),
                  title: const Text("تسجيل الخروج", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13)),
                  onTap: () {
                    Navigator.pop(context);
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        title: Text("تسجيل الخروج", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 16.sp, fontWeight: FontWeight.bold)),
                        content: Text("هل أنت متأكد من تسجيل الخروج من حساب المعلم؟", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 13.sp)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            child: Text("إلغاء", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.grey.shade700)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                            ),
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              SharedPrefHelper.clear();
                              Get.offAll(() => const IdentificationScreen());
                            },
                            child: const Text("نعم", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: () async {
            await celebController.getPrograms();
            return Future.value(true);
          },
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40.w : 16.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Top Clean Student-Style Header with Sidebar Menu Icon (Overflow-Safe)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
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
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(color: primaryColor.withOpacity(0.12)),
                  ),
                  child: Row(
                    children: [
                      // Sidebar Menu Icon Button
                      InkWell(
                        onTap: () => _scaffoldKey.currentState?.openDrawer(),
                        borderRadius: BorderRadius.circular(20.r),
                        child: Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                          ),
                          child: Icon(Icons.menu_rounded, color: primaryColor, size: 18.sp),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Stack(
                        children: [
                          AppImage(
                            imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500',
                            width: 38.r,
                            height: 38.r,
                            borderRadius: BorderRadius.circular(19.r),
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            bottom: 1,
                            right: 1,
                            child: Container(
                              width: 8.r,
                              height: 8.r,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "أهلاً، ",
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Janna LT Regular',
                                    color: Colors.black87,
                                  ),
                                ),
                                Expanded(
                                  child: Obx(() {
                                    return Text(
                                      "${celebController.fullName.value.isNotEmpty ? celebController.fullName.value : 'معلم'} ✨",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Janna LT Regular',
                                        color: primaryColor,
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              "لوحة تحكم المعلم الذكية",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5.sp,
                                fontFamily: 'Janna LT Regular',
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              if (Get.isRegistered<CelebController>()) {
                                Get.find<CelebController>().changeTab(3);
                              } else {
                                Get.to(() => const CelebNotificationsScreen());
                              }
                            },
                            borderRadius: BorderRadius.circular(16.r),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                              ),
                              child: Stack(
                                children: [
                                  Icon(Icons.notifications_none_rounded, color: primaryColor, size: 16.sp),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      width: 6.r,
                                      height: 6.r,
                                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          InkWell(
                            onTap: () => Get.to(() => const CelebMessagesScreen()),
                            borderRadius: BorderRadius.circular(16.r),
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                              ),
                              child: Icon(Icons.chat_bubble_outline_rounded, color: primaryColor, size: 16.sp),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 22.h),

                // 2. Quick Action Bar (Minimal & Clean with Smooth Scrolling)
                ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                      PointerDeviceKind.stylus,
                    },
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _buildActionPill("إضافة دورة", Icons.add_circle_outline_rounded, true, () => Get.to(() => AddEducationalCurricula())),
                        SizedBox(width: 8.w),
                        _buildActionPill("بث مباشر", Icons.live_tv_rounded, false, () => Get.to(() => const StartLiveSessionScreen())),
                        SizedBox(width: 8.w),
                        _buildActionPill("إجابات الطلاب", Icons.grading_rounded, false, () => Get.to(() => const TeacherStudentSubmissionsScreen(courseTitle: 'جميع الدورات'))),
                        SizedBox(width: 8.w),
                        _buildActionPill("الرسائل", Icons.chat_bubble_outline_rounded, false, () => Get.to(() => const CelebMessagesScreen())),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 22.h),

                // 3. Courses Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                      'دورات وبرامج المعلم',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'عرض الكل',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // 4. Courses Grid
                Obx(() {
                  if (celebController.isHomeLoading.value) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 30.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }
                  return _buildResponsiveProgramsGrid(context);
                }),

                SizedBox(height: 24.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionPill(String title, IconData icon, bool isPrimary, VoidCallback onTap) {
    return Material(
      color: isPrimary ? primaryColor : Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isPrimary ? primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: isPrimary ? Colors.transparent : Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: isPrimary ? Colors.white : primaryColor, size: 16.sp),
              SizedBox(width: 6.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna LT Regular',
                  color: isPrimary ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResponsiveProgramsGrid(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    int crossAxisCount = width > 950 ? 4 : (width > 600 ? 3 : 2);
    double childAspectRatio = width > 950 ? 1.05 : (width > 600 ? 0.98 : 0.68);

    if (celebController.programsData.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Text(
            "لا توجد دورات مضافة حالياً",
            style: TextStyle(
              fontSize: 12.sp,
              fontFamily: 'Janna LT Regular',
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 14.w,
        mainAxisSpacing: 14.h,
        childAspectRatio: childAspectRatio,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: celebController.programsData.length,
      itemBuilder: (context, index) {
        final program = celebController.programsData[index];
        final studentCount = program.id != null ? (program.id! * 12) + 5 : (index + 1) * 8;

        return Container(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail with Overlays (Matching reference image)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.r),
                      topRight: Radius.circular(16.r),
                    ),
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
                  // Top-Left Three-Dots Popup Menu Button
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      width: 28.r,
                      height: 28.r,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert_rounded, size: 16, color: Colors.black87),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                        onSelected: (value) async {
                          if (value == 'edit') {
                            _showEditCourseDialog(context, program);
                          } else if (value == 'details') {
                            Get.to(() => CustomSwitchState(
                                  isBrowsing: true,
                                  programID: program.id is int ? program.id : int.tryParse(program.id.toString()) ?? 1,
                                  programTitle: program.name,
                                ));
                          } else if (value == 'delete') {
                            await celebController.deleteCourse(program.documentId ?? program.id.toString());
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('تعديل الدورة', style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11))),
                          const PopupMenuItem(value: 'details', child: Text('مشاهدة كطالب', style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11))),
                          const PopupMenuItem(value: 'delete', child: Text('حذف', style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11, color: Colors.red))),
                        ],
                      ),
                    ),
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
                            program.name ?? 'لا يوجد اسم',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            program.description ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 9.5.sp,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: primaryColor, width: 1),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6.r)),
                                padding: EdgeInsets.symmetric(vertical: 2.h),
                              ),
                              onPressed: () {
                                _showEditCourseDialog(context, program);
                              },
                              child: Text(
                                "تعديل",
                                style: TextStyle(
                                  fontSize: 9.5.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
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
                                "مشاهدة كطالب",
                                style: TextStyle(
                                  fontSize: 9.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
