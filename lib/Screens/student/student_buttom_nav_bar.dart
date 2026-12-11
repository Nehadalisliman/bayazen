import 'package:e_learning/Controllers/student/student_home_controller.dart';
import 'package:e_learning/Screens/student/profile/student_profile.dart';
import 'package:e_learning/Screens/student/home/home_student.dart';
import 'package:e_learning/Screens/student/student_courses_screen.dart';
import 'package:e_learning/Screens/student/student_lectures_screen.dart';
import 'package:e_learning/Screens/student/auth/student_login_screen.dart';
import 'package:e_learning/Screens/student/student_notifications_screen.dart';
import 'package:e_learning/Screens/celebrity/auth/login_celebrity_screen.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants.dart';

class StudentBottomNavBar extends StatefulWidget {
  const StudentBottomNavBar({Key? key}) : super(key: key);

  @override
  State<StudentBottomNavBar> createState() => _StudentBottomNavBarState();
}

class _StudentBottomNavBarState extends State<StudentBottomNavBar> {
  final celebcont = Get.put(StudentHomeController());
  final FirebaseService _fbService = FirebaseService();

  final List<Widget> _screens = [
    HomeStudent(),
    StudentCoursesScreen(),
    StudentLecturesScreen(),
    const StudentNotificationsScreen(),
    UpdateStudentScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isWeb = screenWidth > 768;

    return Obx(() {
      int activeIndex = celebcont.currentTab.value;
      if (activeIndex < 0 || activeIndex >= _screens.length) {
        activeIndex = 0;
      }

      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: isWeb
            ? PreferredSize(
                preferredSize: Size.fromHeight(72.h),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset('assets/biz.png', height: 36.h),
                          SizedBox(width: 10.w),
                          Text(
                            "منصة بيازين",
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Janna LT Regular',
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _buildWebNavItem(0, 'الرئيسية', CupertinoIcons.home, activeIndex),
                          SizedBox(width: 12.w),
                          _buildWebNavItem(1, 'دوراتي', CupertinoIcons.book, activeIndex),
                          SizedBox(width: 12.w),
                          _buildWebNavItem(2, 'المحاضرات', CupertinoIcons.tv, activeIndex),
                          SizedBox(width: 12.w),
                          _buildWebNotifNavItem(3, activeIndex),
                          SizedBox(width: 12.w),
                          _buildWebNavItem(4, 'حسابي', CupertinoIcons.person, activeIndex),
                          SizedBox(width: 20.w),
                          PopupMenuButton<String>(
                            offset: const Offset(0, 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'teacher',
                                child: Row(
                                  children: [
                                    Icon(Icons.admin_panel_settings_outlined, color: primaryColor, size: 18.sp),
                                    SizedBox(width: 8.w),
                                    Text("تسجيل الدخول كمؤثر / معلم", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp)),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'logout',
                                child: Row(
                                  children: [
                                    Icon(Icons.logout, color: Colors.red.shade600, size: 18.sp),
                                    SizedBox(width: 8.w),
                                    Text("تسجيل الخروج", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.red.shade600)),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'teacher') {
                                Get.to(() => LoginCelebrityScreen());
                              } else if (value == 'logout') {
                                SharedPrefHelper.clear();
                                Get.offAll(() => StudentBottomNavBar());
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.person_outline_rounded, color: primaryColor, size: 20.sp),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            : null,
        body: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isWeb ? 1100.w : double.infinity),
            child: IndexedStack(
              index: activeIndex,
              children: _screens,
            ),
          ),
        ),
        bottomNavigationBar: isWeb
            ? null
            : Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 25,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, CupertinoIcons.home, 'الرئيسية', activeIndex),
                    _buildNavItem(1, CupertinoIcons.book, 'دوراتي', activeIndex),
                    _buildNavItem(2, CupertinoIcons.tv, 'المحاضرات', activeIndex),
                    _buildNotifNavItem(3, activeIndex),
                    _buildNavItem(4, CupertinoIcons.person, 'حسابي', activeIndex),
                  ],
                ),
              ),
      );
    });
  }

  Widget _buildWebNavItem(int index, String label, IconData icon, int activeIndex) {
    bool isSelected = activeIndex == index;
    return InkWell(
      onTap: () {
        celebcont.changeTab(index);
      },
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.sp, color: isSelected ? primaryColor : Colors.grey.shade600),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? primaryColor : Colors.black87,
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                fontFamily: 'Janna LT Regular',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebNotifNavItem(int index, int activeIndex) {
    final myId = _fbService.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'student';
    bool isSelected = activeIndex == index;
    return InkWell(
      onTap: () {
        celebcont.changeTab(index);
      },
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirebaseService.streamNotifications(myId),
          builder: (ctx, snap) {
            final unread = (snap.data ?? []).where((n) => n['isRead'] == false).length;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(CupertinoIcons.bell, size: 16.sp, color: isSelected ? primaryColor : Colors.grey.shade600),
                    if (unread > 0)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
                SizedBox(width: 6.w),
                Text(
                  'إشعاراتي',
                  style: TextStyle(
                    color: isSelected ? primaryColor : Colors.black87,
                    fontSize: 13.sp,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    fontFamily: 'Janna LT Regular',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, int activeIndex) {
    bool isSelected = activeIndex == index;
    return GestureDetector(
      onTap: () {
        celebcont.changeTab(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 14.w : 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18.sp,
              color: isSelected ? Colors.white : Colors.grey.shade500,
            ),
            if (isSelected) ...[
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Janna LT Regular',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotifNavItem(int index, int activeIndex) {
    final myId = _fbService.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'student';
    bool isSelected = activeIndex == index;
    return GestureDetector(
      onTap: () {
        celebcont.changeTab(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 14.w : 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: FirebaseService.streamNotifications(myId),
          builder: (ctx, snap) {
            final unread = (snap.data ?? []).where((n) => n['isRead'] == false).length;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.bell,
                      size: 18.sp,
                      color: isSelected ? Colors.white : Colors.grey.shade500,
                    ),
                    if (isSelected) ...[
                      SizedBox(width: 6.w),
                      Text(
                        'إشعاراتي',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                        ),
                      ),
                    ],
                  ],
                ),
                if (!isSelected && unread > 0)
                  Positioned(
                    top: -4.h,
                    right: -4.w,
                    child: Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      constraints: BoxConstraints(minWidth: 14.w, minHeight: 14.h),
                      child: Text(
                        unread > 9 ? '9+' : unread.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 7.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
