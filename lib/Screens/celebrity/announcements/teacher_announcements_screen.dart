import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class TeacherAnnouncementsScreen extends StatefulWidget {
  final String courseId;
  final String courseName;
  const TeacherAnnouncementsScreen({
    Key? key,
    this.courseId = "1",
    this.courseName = "دورة Flutter الشاملة",
  }) : super(key: key);

  @override
  State<TeacherAnnouncementsScreen> createState() => _TeacherAnnouncementsScreenState();
}

class _TeacherAnnouncementsScreenState extends State<TeacherAnnouncementsScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final FirebaseService _fb = FirebaseService();

  void _publish() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      Get.snackbar("تنبيه", "يرجى ملء كافة الخانات", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final myId = _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';
    final myName = SharedPrefHelper.getPref('fullname') ?? 'د. أحمد الشريف';

    await _fb.publishAnnouncement(
      teacherId: myId,
      teacherName: myName,
      courseId: widget.courseId,
      courseName: widget.courseName,
      title: title,
      content: content,
    );

    _titleController.clear();
    _contentController.clear();
    Get.snackbar("نجاح ✅", "تم نشر الإعلان وإرسال إشعارات فورية لطلاب الدورة", backgroundColor: Colors.green, colorText: Colors.white);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text("مركز إعلانات الطلاب 📢", style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
        leading: Padding(padding: EdgeInsets.symmetric(horizontal: 8.w), child: const CustomBackButton()),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)]),
              child: Column(
                children: [
                  TextField(controller: _titleController, decoration: const InputDecoration(labelText: "عنوان الإعلان")),
                  SizedBox(height: 10.h),
                  TextField(controller: _contentController, maxLines: 4, decoration: const InputDecoration(labelText: "نص الإعلان أو التنبيه")),
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)), padding: EdgeInsets.symmetric(vertical: 12.h)),
                      onPressed: _publish,
                      child: Text("نشر الإعلان للطلاب 📢", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Align(alignment: Alignment.centerRight, child: Text("الإعلانات المنشورة سابقاً:", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular'))),
            SizedBox(height: 10.h),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _fb.streamCourseAnnouncements(widget.courseId),
                builder: (context, snapshot) {
                  final list = snapshot.data ?? [];
                  if (list.isEmpty) {
                    return Center(child: Text("لا توجد إعلانات منشورة حالياً", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)));
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, idx) {
                      final item = list[idx];
                      return Container(
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['title'] ?? '', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
                            SizedBox(height: 4.h),
                            Text(item['content'] ?? '', style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
