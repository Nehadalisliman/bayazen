import 'package:e_learning/Controllers/student/student_controller.dart';
import 'package:e_learning/Screens/student/auth/student_login_screen.dart';
import 'package:e_learning/Screens/celebrity/auth/login_celebrity_screen.dart';
import 'package:e_learning/core/global/globalloading.dart';
import 'package:e_learning/Screens/student/profile/update_student_profile.dart';
import 'package:e_learning/Widgets/app_color.dart' hide primaryColor;
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../student_courses_screen.dart';

class UpdateStudentScreen extends StatefulWidget {
  UpdateStudentScreen({Key? key}) : super(key: key);

  @override
  State<UpdateStudentScreen> createState() => _UpdateStudentScreenState();
}

class _UpdateStudentScreenState extends State<UpdateStudentScreen> {
  final controller = Get.put(StudentController());

  @override
  Widget build(BuildContext context) {
    final String? token = SharedPrefHelper.getPref('token');
    if (token == null || token.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          title: Text(
            "حسابي والشهادات",
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                fontFamily: 'Janna LT Regular'),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_outline_rounded, size: 38.sp, color: primaryColor),
                ),
                SizedBox(height: 16.h),
                Text(
                  "يرجى تسجيل الدخول أولاً",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "قم بتسجيل الدخول للوصول إلى ملفك الشخصي ومتابعة دوراتك وشهاداتك.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.grey.shade500,
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: 200.w,
                  height: 42.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () {
                      Get.to(() => LoginStudent());
                    },
                    child: Text(
                      "تسجيل الدخول",
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: SafeArea(
        child: RefreshIndicator(
          color: primaryColor,
          onRefresh: () async {
            await controller.getCurrentStudentProfile();
            return Future.value(true);
          },
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              Obx(() {
                if (controller.isProfileLoading.value) {
                  return SizedBox(
                    height: 0.6.sh,
                    child: const Center(child: GlobalLoading()),
                  );
                }

                final name = controller.profileModel.name ?? "Nehad Ali";
                final email = controller.profileModel.email ?? "منصة بيازين";
                final image = controller.profileModel.image;

                return Column(
                  children: [
                    // Top Sky Blue Header Banner & Overlapping Profile Card (Matching Reference Image)
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 150.h,
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(30.r),
                              bottomRight: Radius.circular(30.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "حسابي والشهادات",
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 60.h,
                          left: 16.w,
                          right: 16.w,
                          child: Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 38.r,
                                  backgroundColor: Colors.grey.shade200,
                                  backgroundImage: image != "" && image != null
                                      ? Image.network(image).image
                                      : Image.asset("assets/biz.png").image,
                                ),
                                SizedBox(height: 10.h),
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Janna LT Regular',
                                    color: Colors.black87,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  email,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    fontFamily: 'Janna LT Regular',
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                const Divider(height: 1),
                                SizedBox(height: 12.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildStatColumn("عدد النقاط", "1250"),
                                    _buildVerticalDivider(),
                                    _buildStatColumn("الكورسات", "2"),
                                    _buildVerticalDivider(),
                                    _buildStatColumn("الشهادات", "2"),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 180.h), // Space for overlapping card

                    // Section: الشهادات المعتمدة (Certified Certificates)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "الشهادات المعتمدة",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Expanded(child: _buildCertificateCard("شهادة دورة Flutter", "PDF")),
                              SizedBox(width: 12.w),
                              Expanded(child: _buildCertificateCard("شهادة علوم البيانات", "PDF")),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Section: Settings & Actions
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 8.h),
                              child: Text(
                                "Settings",
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Janna LT Regular',
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ),
                            _buildActionTile(
                              icon: Icons.favorite_rounded,
                              title: "دوراتي المفضلة",
                              color: Colors.red,
                              onTap: () {
                                Get.to(() => const StudentCoursesScreen(initialTabIndex: 2));
                              },
                            ),
                            Divider(height: 1, indent: 50.w, endIndent: 16.w),
                            _buildActionTile(
                              icon: Icons.settings_outlined,
                              title: "المتابعة وإدارة الحساب",
                              onTap: () {
                                Get.to(() => UpdateProfile(
                                      email: controller.profileModel.email,
                                      image: controller.profileModel.image,
                                      name: controller.profileModel.name,
                                      occupation: controller.profileModel.occupation,
                                      bio: controller.profileModel.bio,
                                    ));
                              },
                            ),
                            Divider(height: 1, indent: 50.w, endIndent: 16.w),
                            _buildActionTile(
                              icon: Icons.tune_rounded,
                              title: "الموافقة والتفضيلات",
                              onTap: () {},
                            ),
                            Divider(height: 1, indent: 50.w, endIndent: 16.w),
                            _buildActionTile(
                              icon: Icons.public_rounded,
                              title: "المواصة واللغة",
                              onTap: () {},
                            ),
                            Divider(height: 1, indent: 50.w, endIndent: 16.w),
                            _buildActionTile(
                              icon: Icons.admin_panel_settings_outlined,
                              title: "تسجيل الدخول كمؤثر / معلم",
                              onTap: () {
                                Get.to(() => LoginCelebrityScreen());
                              },
                            ),
                            Divider(height: 1, indent: 50.w, endIndent: 16.w),
                            _buildActionTile(
                              icon: Icons.logout_rounded,
                              title: "تسجيل الخروج",
                              color: Colors.red.shade700,
                              onTap: () {
                                SharedPrefHelper.clear();
                                Get.offAll(() => LoginStudent());
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 30.h),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15.sp,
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

  Widget _buildCertificateCard(String title, String fileType) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.picture_as_pdf_rounded, color: Colors.red.shade600, size: 22.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "شهادة معتمدة • PDF",
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontFamily: 'Janna LT Regular',
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {
              Get.snackbar("تحميل الشهادة", "جاري تحميل الشهادة بصيغة PDF...", backgroundColor: Colors.green, colorText: Colors.white);
            },
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.download_rounded, color: Colors.green.shade700, size: 16.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final defaultColor = color ?? Colors.black87;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(icon, color: defaultColor, size: 20.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Janna LT Regular',
                    color: defaultColor,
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
