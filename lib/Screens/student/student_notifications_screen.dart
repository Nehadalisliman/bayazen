import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StudentNotificationsScreen extends StatelessWidget {
  const StudentNotificationsScreen({Key? key}) : super(key: key);

  static final FirebaseService _fb = FirebaseService();

  String get myId =>
      _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'student';

  IconData _icon(String type) {
    switch (type) {
      case 'grade':
        return Icons.grading_rounded;
      case 'assignment':
        return Icons.assignment_rounded;
      case 'enrollment':
        return Icons.school_rounded;
      case 'general':
        return Icons.info_outline_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _bgColor(String type) {
    switch (type) {
      case 'grade':
        return const Color(0xFFE0F7FA);
      case 'assignment':
        return const Color(0xFFE8F5E9);
      case 'enrollment':
        return const Color(0xFFE3F2FD);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _iconColor(String type) {
    switch (type) {
      case 'grade':
        return const Color(0xFF00838F);
      case 'assignment':
        return const Color(0xFF2E7D32);
      case 'enrollment':
        return const Color(0xFF1976D2);
      default:
        return Colors.grey;
    }
  }

  String _fmtTime(dynamic ts) {
    if (ts == null) return '';
    if (ts is Timestamp) {
      final dt = ts.toDate().toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
      return 'منذ ${diff.inDays} يوم';
    }
    return '';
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
          "إشعاراتي",
          style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
              color: Colors.black87),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.streamNotifications(myId),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final notifs = snap.data ?? [];
          if (notifs.isEmpty) {
            return _empty();
          }
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            itemCount: notifs.length,
            itemBuilder: (_, i) => _card(notifs[i]),
          );
        },
      ),
    );
  }

  Widget _card(Map<String, dynamic> n) {
    final isRead = n['isRead'] ?? false;
    final type = n['type'] ?? 'general';
    return GestureDetector(
      onTap: () {
        if (n['id'] != null) _fb.markNotificationRead(n['id']);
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
                blurRadius: 8,
                offset: const Offset(0, 2))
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
                        child: Text(n['title'] ?? '',
                            style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Janna LT Regular',
                                color: Colors.black87)),
                      ),
                      if (!isRead)
                        Container(
                          width: 8.r,
                          height: 8.r,
                          decoration: const BoxDecoration(
                              color: primaryColor, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(n['body'] ?? '',
                      style: TextStyle(
                          fontSize: 11.sp,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.grey.shade600)),
                  SizedBox(height: 6.h),
                  Text(_fmtTime(n['createdAt']),
                      style: TextStyle(
                          fontSize: 10.sp,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.grey.shade400)),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                  color: _bgColor(type),
                  borderRadius: BorderRadius.circular(12.r)),
              child: Icon(_icon(type), color: _iconColor(type), size: 20.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_rounded,
              size: 56.sp, color: Colors.grey.shade300),
          SizedBox(height: 14.h),
          Text("لا توجد إشعارات جديدة",
              style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: 'Janna LT Regular',
                  color: Colors.grey.shade500)),
          SizedBox(height: 6.h),
          Text("ستظهر هنا تنبيهاتك من المعلمين",
              style: TextStyle(
                  fontSize: 11.sp,
                  fontFamily: 'Janna LT Regular',
                  color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}
