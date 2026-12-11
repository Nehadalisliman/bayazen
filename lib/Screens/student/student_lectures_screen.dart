import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StudentLecturesScreen extends StatelessWidget {
  const StudentLecturesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "المحاضرات والبث المباشر",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "جدول البث المباشر القادم",
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
            ),
            SizedBox(height: 12.h),
            _buildLiveSessionCard(
              title: "دورة Flutter & Dart الشاملة",
              instructor: "محمد نهاد علي",
              timeBadge: "تبدأ خلال 15 دقيقة",
              image: "https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500",
            ),
            SizedBox(height: 12.h),
            _buildLiveSessionCard(
              title: "مقدمة في علوم البيانات",
              instructor: "د. أحمد الشريف",
              timeBadge: "تبدأ خلال ساعة",
              image: "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=500",
            ),
            SizedBox(height: 20.h),
            Text(
              "المحاضرات المسجلة حديثاً",
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: _buildRecordedCard("أساسيات البرمجة بلغة جافا", "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=500")),
                SizedBox(width: 12.w),
                Expanded(child: _buildRecordedCard("الذكاء الاصطناعي وتطبيقاته", "https://images.unsplash.com/photo-1677442136019-21780efad99a?q=80&w=500")),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveSessionCard({required String title, required String instructor, required String timeBadge, required String image}) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: AppImage(imageUrl: image, width: 65.r, height: 65.r, fit: BoxFit.cover),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87))),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration: BoxDecoration(color: primaryColor.withOpacity(0.12), borderRadius: BorderRadius.circular(6.r)),
                      child: Text(timeBadge, style: TextStyle(fontSize: 9.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor)),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text("المحاضر: $instructor", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
                SizedBox(height: 8.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 5.h),
                    ),
                    onPressed: () {},
                    child: Text("الانضمام الآن", style: TextStyle(fontSize: 10.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordedCard(String title, String image) {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: AppImage(imageUrl: image, width: double.infinity, height: 90.h, fit: BoxFit.cover),
              ),
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
        ],
      ),
    );
  }
}
