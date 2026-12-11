import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Screens/celebrity/live/start_live_session_screen.dart';
import 'package:e_learning/Screens/celebrity/celeb_students_screen.dart';
import 'package:e_learning/Screens/celebrity/courses/teacher_student_submissions_screen.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CelebNotificationsScreen extends StatefulWidget {
  const CelebNotificationsScreen({Key? key}) : super(key: key);

  @override
  State<CelebNotificationsScreen> createState() =>
      _CelebNotificationsScreenState();
}

class _CelebNotificationsScreenState extends State<CelebNotificationsScreen> {
  final FirebaseService _fb = FirebaseService();
  late CelebController celebController;

  String get myId =>
      _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';

  @override
  void initState() {
    super.initState();
    celebController = Get.isRegistered<CelebController>()
        ? Get.find<CelebController>()
        : Get.put(CelebController());
    _seedInitialNotificationsIfNeeded();
  }

  Future<void> _seedInitialNotificationsIfNeeded() async {
    try {
      final existing = await _fb.getCollection('notifications');
      if (existing.isEmpty) {
        await _fb.sendNotification(
          toUserId: myId,
          title: 'مرحباً بك في منصة بيازين 🎉',
          body: 'ابدأ بإنشاء دوراتك وتفاعل مع طلابك الآن!',
          type: 'general',
        );
        await _fb.sendNotification(
          toUserId: myId,
          title: 'طلب انضمام طالب جديد 🎓',
          body: 'انضم الطالب محمد خالد إلى دورتك التعليمية',
          type: 'enrollment',
        );
        await _fb.sendNotification(
          toUserId: myId,
          title: 'تسليم واجب جديد 📝',
          body: 'قامت الطالبات والطلاب بتسليم واجب الوحدة الأولى',
          type: 'assignment',
        );
      }
    } catch (e) {
      debugPrint("Error seeding initial notifications: $e");
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'assignment':
        return Icons.assignment_turned_in_rounded;
      case 'enrollment':
        return Icons.person_add_alt_1_rounded;
      case 'live':
        return Icons.notifications_active_rounded;
      case 'question':
        return Icons.help_outline_rounded;
      case 'rating':
        return Icons.star_rounded;
      case 'grade':
        return Icons.grading_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _typeBgColor(String type) {
    switch (type) {
      case 'assignment':
        return const Color(0xFFE8F5E9);
      case 'enrollment':
        return const Color(0xFFE3F2FD);
      case 'live':
        return const Color(0xFFFFF8E1);
      case 'question':
        return const Color(0xFFEDE7F6);
      case 'rating':
        return const Color(0xFFFFF3E0);
      case 'grade':
        return const Color(0xFFE0F7FA);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _typeIconColor(String type) {
    switch (type) {
      case 'assignment':
        return const Color(0xFF2E7D32);
      case 'enrollment':
        return const Color(0xFF1976D2);
      case 'live':
        return const Color(0xFFF57F17);
      case 'question':
        return const Color(0xFF5E35B1);
      case 'rating':
        return const Color(0xFFE65100);
      case 'grade':
        return const Color(0xFF00838F);
      default:
        return Colors.grey;
    }
  }

  String _formatTime(dynamic ts) {
    if (ts == null) return 'الآن';
    if (ts is Timestamp) {
      final dt = ts.toDate().toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'الآن';
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
      return 'منذ ${diff.inDays} يوم';
    }
    return 'منذ قليل';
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
          "التنبيهات والإشعارات",
          style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
              color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final subs = await _fb.getCollection('notifications');
              for (final n in subs) {
                if (n['id'] != null && (n['isRead'] == false || n['isRead'] == null)) {
                  await _fb.markNotificationRead(n['id']);
                }
              }
              Get.snackbar("تم", "تم تعليم جميع الإشعارات كمقروءة",
                  backgroundColor: primaryColor, colorText: Colors.white);
            },
            child: Text("تعليم الكل",
                style: TextStyle(
                    fontFamily: 'Janna LT Regular',
                    fontSize: 11.sp,
                    color: primaryColor)),
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.streamNotifications(myId),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notifs = snap.data ?? [];

          if (notifs.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            itemCount: notifs.length,
            itemBuilder: (context, i) {
              final n = notifs[i];
              final isRead = n['isRead'] ?? false;
              final type = n['type'] ?? 'general';
              return _buildCard(n, isRead, type);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_rounded, size: 64.sp, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            "لا توجد تنبيهات حالياً",
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            "ستظهر هنا إشعارات الطلبات والاشتراكات والأسئلة فور وصولها من الفايربيز",
            style: TextStyle(
              fontSize: 11.sp,
              fontFamily: 'Janna LT Regular',
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> n, bool isRead, String type) {
    return GestureDetector(
      onTap: () {
        if (n['id'] != null) _fb.markNotificationRead(n['id']);
        if (type == 'live') {
          Get.to(() => const StartLiveSessionScreen());
        } else if (type == 'enrollment') {
          celebController.changeTab(2); // Go to Students Tab
        } else if (type == 'assignment') {
          Get.to(() => const TeacherStudentSubmissionsScreen(courseTitle: 'الدورة'));
        } else {
          Get.dialog(AlertDialog(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r)),
            title: Text(n['title'] ?? 'تنبيه',
                style: TextStyle(
                    fontFamily: 'Janna LT Regular',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold)),
            content: Text(n['body'] ?? n['subtitle'] ?? '',
                style: TextStyle(
                    fontFamily: 'Janna LT Regular',
                    fontSize: 12.sp,
                    color: Colors.black87)),
            actions: [
              TextButton(
                  onPressed: Get.back,
                  child: const Text("إغلاق",
                      style: TextStyle(
                          fontFamily: 'Janna LT Regular',
                          fontWeight: FontWeight.bold)))
            ],
          ));
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFFAFDFF),
          borderRadius: BorderRadius.circular(18.r),
          border: isRead
              ? null
              : Border.all(
                  color: primaryColor.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          n['title'] ?? '',
                          style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.black87),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    n['body'] ?? n['subtitle'] ?? '',
                    style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade600),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    n['time'] ?? _formatTime(n['createdAt']),
                    style: TextStyle(
                        fontSize: 10.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: _typeBgColor(type),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(_typeIcon(type),
                  color: _typeIconColor(type), size: 22.sp),
            ),
          ],
        ),
      ),
    );
  }
}
