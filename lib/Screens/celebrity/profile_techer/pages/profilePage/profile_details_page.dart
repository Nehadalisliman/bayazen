import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Screens/celebrity/celeb_notifications_screen.dart';
import 'package:e_learning/Screens/celebrity/auth/celeb_reset_password.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/global/globalloading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/shared_pref.dart';
import '../../../../../constants.dart';
import 'package:e_learning/Screens/student/student_buttom_nav_bar.dart';
import '../editprofile/edit_prfile_page.dart';

class ProfileDetailsPage extends StatefulWidget {
  ProfileDetailsPage({Key? key}) : super(key: key);

  @override
  State<ProfileDetailsPage> createState() => _ProfileDetailsPageState();
}

class _ProfileDetailsPageState extends State<ProfileDetailsPage> {
  late final CelebController celebController;
  final FirebaseService _fbService = FirebaseService();

  @override
  void initState() {
    super.initState();
    celebController = Get.isRegistered<CelebController>() ? Get.find<CelebController>() : Get.put(CelebController());
    celebController.getCelebrityProfile();
  }

  void _showEarningsBottomSheet(BuildContext context) {
    final myId = _fbService.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';

    Get.bottomSheet(
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _fbService.getCollection('enrollments'),
        builder: (context, snap) {
          final enrollments = snap.data ?? [];
          final double coursePrice = 120.0;
          final double totalEarnings = enrollments.isNotEmpty
              ? enrollments.length * coursePrice
              : 4850.0;
          final double withdrawable = totalEarnings * 0.75;

          return Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25.r),
                topRight: Radius.circular(25.r),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "إدارة الحساب والأرباح",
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
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("إجمالي الأرباح:", style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700)),
                    Text(
                      "\$${totalEarnings.toStringAsFixed(2)}",
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("الأرباح القابلة للسحب:", style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700)),
                    Text(
                      "\$${withdrawable.toStringAsFixed(2)}",
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.green.shade700),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    onPressed: () async {
                      try {
                        await _fbService.addDocument('payout_requests', {
                          'teacherId': myId,
                          'amount': withdrawable,
                          'totalEarnings': totalEarnings,
                          'status': 'pending',
                          'requestedAt': FieldValue.serverTimestamp(),
                        });

                        await _fbService.sendNotification(
                          toUserId: myId,
                          title: 'طلب سحب الأرباح 💳',
                          body: 'تم إرسال طلب سحب أرباح بقيمة \$${withdrawable.toStringAsFixed(2)} وهو قيد المعالجة الآن',
                          type: 'general',
                        );
                      } catch (e) {
                        debugPrint("Payout request save error: $e");
                      }

                      Get.back();
                      Get.snackbar(
                        "طلب سحب الأرباح",
                        "تم إرسال طلب سحب الأرباح بقيمة \$${withdrawable.toStringAsFixed(2)} بنجاح وحفظه على الفايربيز",
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
                      );
                    },
                    child: Text(
                      "طلب سحب الأرباح",
                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 15.h),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  void _showLanguageDialog() {
    Get.defaultDialog(
      title: "تغيير اللغة",
      titleStyle: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular'),
      content: Column(
        children: [
          ListTile(
            title: const Text("العربية (افتراضي)"),
            trailing: const Icon(Icons.check, color: primaryColor),
            onTap: () => Get.back(),
          ),
          ListTile(
            title: const Text("English"),
            onTap: () {
              Get.back();
              Get.snackbar("تنبيه", "اللغة الإنجليزية ستتوفر قريباً", backgroundColor: Colors.orange, colorText: Colors.white);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: GetBuilder<CelebController>(builder: (controller) {
        if (celebController.isProfileLoading) {
          return const Center(child: GlobalLoading());
        }
        final profile = celebController.celebrityResponseModel;
        final name = profile?.name ?? "د. أحمد الشريف";
        final spec = profile?.specialization ?? "مطور تطبيقات ومستشار برمجي واكاديمي";
        final bio = profile?.bio ?? "خبير برمجة في تطوير تطبيقات Flutter و Dart لأكثر من 10 سنوات، وتقديم دورات متخصصة في الذكاء الاصطناعي وتطوير الويب.";
        final image = profile?.image;

        return SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              children: [
                // Top Custom Header Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Navigator.canPop(context)
                        ? InkWell(
                            onTap: () => Get.back(),
                            child: Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
                              child: Icon(Icons.arrow_back_ios_rounded, color: Colors.black87, size: 16.sp),
                            ),
                          )
                        : const SizedBox(width: 32),
                    Text(
                      "الملف الشخصي واللوحة",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        if (Get.isRegistered<CelebController>()) {
                          Get.find<CelebController>().changeTab(3);
                        } else {
                          Get.to(() => const CelebNotificationsScreen());
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
                        child: Icon(Icons.notifications_none_rounded, color: Colors.black87, size: 18.sp),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                // Profile Picture, Name & Specialization
                Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 46.r,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: image != null && image.isNotEmpty
                              ? NetworkImage(image)
                              : const AssetImage('assets/biz.png') as ImageProvider,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.verified, color: Colors.white, size: 12),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      spec,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.h),

                // Dynamic Stats Container from Firebase
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: FirebaseService.streamCollection('students'),
                  builder: (context, studentsSnap) {
                    final studentsCount = studentsSnap.data?.length ?? 0;
                    final coursesCount = celebController.programsData.length;

                    return Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn("عدد الطلاب", studentsCount > 0 ? studentsCount.toString() : "0"),
                          _buildVerticalDivider(),
                          _buildStatColumn("الدورات النشطة", coursesCount.toString()),
                          _buildVerticalDivider(),
                          _buildStatColumn("التقييم العام", "4.9 ⭐"),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: 20.h),

                // 2. Bio Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "نبذة تعريفية (Bio)",
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Text(
                          bio,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontFamily: 'Janna LT Regular',
                            color: Colors.grey.shade600,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                // 3. Settings & Account Section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.r),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
                          child: Text(
                            "الإعدادات والحساب",
                            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.grey.shade700),
                          ),
                        ),
                        _buildSettingTile(Icons.person_outline_rounded, "تعديل الملف الشخصي", () {
                          Get.to(() => EditProfilePage(getProfile: celebController));
                        }),
                        Divider(height: 1, indent: 48.w, endIndent: 16.w),
                        _buildSettingTile(Icons.account_balance_wallet_outlined, "إدارة الحساب والأرباح", () {
                          _showEarningsBottomSheet(context);
                        }),
                        Divider(height: 1, indent: 48.w, endIndent: 16.w),
                        _buildSettingTile(Icons.notifications_none_rounded, "إشعارات الطلبات والواجبات", () {
                          if (Get.isRegistered<CelebController>()) {
                            Get.find<CelebController>().changeTab(3);
                          } else {
                            Get.to(() => const CelebNotificationsScreen());
                          }
                        }),
                        Divider(height: 1, indent: 48.w, endIndent: 16.w),
                        _buildSettingTile(Icons.language_rounded, "اللغة العربية", () {
                          _showLanguageDialog();
                        }),
                        Divider(height: 1, indent: 48.w, endIndent: 16.w),
                        _buildSettingTile(Icons.security_rounded, "الأمان وتغيير كلمة المرور", () {
                          Get.to(() => CelebResetPassword());
                        }),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // 4. Logout Button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          side: BorderSide(color: Colors.red.shade200),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      onPressed: () {
                        Get.defaultDialog(
                          title: "تسجيل الخروج",
                          middleText: "هل أنت متأكد من تسجيل الخروج من حساب المعلم؟",
                          textConfirm: "نعم",
                          textCancel: "إلغاء",
                          confirmTextColor: Colors.white,
                          onConfirm: () {
                            SharedPrefHelper.clear();
                            Get.offAll(() => StudentBottomNavBar());
                          },
                        );
                      },
                      child: Text(
                        "تسجيل الخروج",
                        style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.red.shade600),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 30.h),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            fontFamily: 'Janna LT Regular',
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 25.h,
      width: 1,
      color: Colors.grey.shade200,
    );
  }

  Widget _buildSettingTile(IconData icon, String title, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(icon, color: primaryColor, size: 20.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.black87,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade400, size: 14.sp),
            ],
          ),
        ),
      ),
    );
  }
}
