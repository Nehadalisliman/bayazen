import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Screens/celebrity/browsing/celeb_browsing.dart';
import 'package:e_learning/Screens/celebrity/celeb_students_screen.dart';
import 'package:e_learning/Screens/celebrity/celeb_notifications_screen.dart';
import 'package:e_learning/Screens/home/home_celeb.dart';
import 'package:e_learning/Screens/celebrity/profile_techer/pages/profilePage/profile_details_page.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CelebBottomNavBar extends StatefulWidget {
  const CelebBottomNavBar({Key? key}) : super(key: key);

  @override
  State<CelebBottomNavBar> createState() => _CelebBottomNavBarState();
}

class _CelebBottomNavBarState extends State<CelebBottomNavBar> {
  late CelebController celebController;
  final FirebaseService _fbService = FirebaseService();

  final List<Widget> _screens = [
    HomeCeleb(),
    CelebBrowsing(),
    CelebStudentsScreen(),
    const CelebNotificationsScreen(),
    ProfileDetailsPage(),
  ];

  @override
  void initState() {
    super.initState();
    celebController = Get.isRegistered<CelebController>()
        ? Get.find<CelebController>()
        : Get.put(CelebController());
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isWeb = screenWidth > 768;

    return Obx(() {
      int activeIndex = celebController.currentTab.value;
      if (activeIndex < 0 || activeIndex >= _screens.length) {
        activeIndex = 0;
      }

      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F9),
        body: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isWeb ? 520.w : double.infinity),
            child: IndexedStack(
              index: activeIndex,
              children: _screens,
            ),
          ),
        ),
        bottomNavigationBar: isWeb
            ? null
            : SafeArea(
                child: Container(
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
                      _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'الرئيسية', activeIndex, badge: null),
                      _buildCoursesNavItem(1, activeIndex),
                      _buildStudentsNavItem(2, activeIndex),
                      _buildNotifNavItem(3, activeIndex),
                      _buildNavItem(4, Icons.person_rounded, Icons.person_outline_rounded, 'حسابي', activeIndex, badge: null),
                    ],
                  ),
                ),
              ),
      );
    });
  }

  Widget _buildNavItem(int index, IconData selectedIcon, IconData unselectedIcon, String label, int activeIndex, {String? badge}) {
    bool isSelected = activeIndex == index;
    return GestureDetector(
      onTap: () {
        celebController.changeTab(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 14.w : 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected ? selectedIcon : unselectedIcon,
                  size: isSelected ? 18.sp : 20.sp,
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                ),
                if (isSelected) ...[
                  SizedBox(width: 5.w),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                    ),
                  ),
                ],
              ],
            ),
            if (!isSelected && badge != null)
              Positioned(
                top: -5.h,
                right: -6.w,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: BoxConstraints(minWidth: 15.w, minHeight: 15.h),
                  child: Text(
                    badge,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 7.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoursesNavItem(int index, int activeIndex) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirebaseService.streamCollection('courses'),
      builder: (ctx, snap) {
        final count = snap.data?.length ?? celebController.programsData.length;
        final badge = count > 0 ? count.toString() : null;
        return _buildNavItem(index, Icons.menu_book_rounded, Icons.menu_book_outlined, 'الدورات', activeIndex, badge: badge);
      },
    );
  }

  Widget _buildStudentsNavItem(int index, int activeIndex) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirebaseService.streamCollection('students'),
      builder: (ctx, snap) {
        final count = snap.data?.length ?? 0;
        final badge = count > 0 ? count.toString() : null;
        return _buildNavItem(index, Icons.people_rounded, Icons.people_outline_rounded, 'الطلاب', activeIndex, badge: badge);
      },
    );
  }

  Widget _buildNotifNavItem(int index, int activeIndex) {
    final myId = _fbService.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';
    bool isSelected = activeIndex == index;
    return GestureDetector(
      onTap: () {
        celebController.changeTab(index);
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
                      isSelected ? Icons.notifications_rounded : Icons.notifications_none_rounded,
                      size: isSelected ? 18.sp : 20.sp,
                      color: isSelected ? Colors.white : Colors.grey.shade600,
                    ),
                    if (isSelected) ...[
                      SizedBox(width: 5.w),
                      Text(
                        'الإشعارات',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                        ),
                      ),
                    ],
                  ],
                ),
                if (!isSelected && unread > 0)
                  Positioned(
                    top: -5.h,
                    right: -6.w,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: BoxConstraints(minWidth: 15.w, minHeight: 15.h),
                      child: Text(
                        unread > 9 ? '9+' : unread.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 7.sp,
                          fontWeight: FontWeight.bold,
                        ),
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
