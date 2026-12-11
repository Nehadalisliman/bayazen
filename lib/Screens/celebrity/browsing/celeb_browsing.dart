import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Models/celebrity/program_home_model.dart';
import 'package:e_learning/Screens/celebrity/add_educational_curricula.dart';
import 'package:e_learning/Screens/celebrity/custom_switch_state.dart';
import 'package:e_learning/Screens/celebrity/courses/edit_courses_screen.dart';
import 'package:e_learning/Screens/celebrity/courses/course_students_screen.dart';
import 'package:e_learning/Screens/celebrity/courses/teacher_student_submissions_screen.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CelebBrowsing extends StatefulWidget {
  final String? libraryName;
  final String? programTitle;
  final int? programId;
  final bool isStudent;

  const CelebBrowsing({
    Key? key,
    this.programId,
    this.isStudent = false,
    this.libraryName,
    this.programTitle,
  }) : super(key: key);

  @override
  State<CelebBrowsing> createState() => _CelebBrowsingState();
}

class _CelebBrowsingState extends State<CelebBrowsing> {
  late CelebController celebController;
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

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

  void _showCourseStudents(BuildContext context, String courseTitle) {
    Get.to(() => CourseStudentsScreen(courseTitle: courseTitle));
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
          "إدارة الدورات البرمجية والأكاديمية",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: Colors.black87,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Section Title & Add Course Button Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "الدورات الفعالة والبرامج",
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.black87,
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A3EF),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    ),
                    onPressed: () {
                      Get.to(() => AddEducationalCurricula());
                    },
                    icon: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                    label: Text(
                      "إضافة دورة",
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              // 2. Search Bar
              Container(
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
                child: TextField(
                  controller: searchController,
                  onChanged: (val) {
                    setState(() => searchQuery = val.trim().toLowerCase());
                  },
                  decoration: InputDecoration(
                    hintText: "ابحث في دوراتك...",
                    hintStyle: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.grey.shade400,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFF00A3EF), size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // 3. Course Cards List
              Obx(() {
                if (celebController.isHomeLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                List<ProgramsHomeData> courses = celebController.programsData;
                if (searchQuery.isNotEmpty) {
                  courses = courses.where((c) => (c.name ?? '').toLowerCase().contains(searchQuery)).toList();
                }

                if (courses.isEmpty) {
                  return Column(
                    children: [
                      _buildSampleCourseCard(
                        title: "مقدمة في لغة C البرمجية",
                        subtitle: "12 فيديو | 12 PDF | 12 اختبار",
                        tag: "برمجة أساسية",
                        status: "نشط",
                        isStatusGreen: true,
                        studentCount: "127",
                        icon: Icons.code_rounded,
                        iconBgColor: const Color(0xFFE3F2FD),
                        iconColor: const Color(0xFF1976D2),
                        courseId: 1,
                      ),
                      SizedBox(height: 12.h),
                      _buildSampleCourseCard(
                        title: "الذكاء الاصطناعي وتطبيقاته",
                        subtitle: "18 فيديو | 18 PDF | 18 اختبار",
                        tag: "تكنولوجيا متقدمة",
                        status: "نشط",
                        isStatusGreen: true,
                        studentCount: "240",
                        icon: Icons.psychology_rounded,
                        iconBgColor: const Color(0xFFEDE7F6),
                        iconColor: const Color(0xFF5E35B1),
                        courseId: 2,
                      ),
                    ],
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final c = courses[index];
                    final pId = c.id is int ? c.id : int.tryParse(c.id.toString()) ?? (index + 1);

                    return Container(
                      margin: EdgeInsets.only(bottom: 12.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18.r),
                          onTap: () {
                            Get.to(() => CustomSwitchState(
                                  isBrowsing: false,
                                  programID: pId,
                                  programTitle: c.name,
                                ));
                          },
                          child: Padding(
                            padding: EdgeInsets.all(14.w),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(12.w),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE3F2FD),
                                        borderRadius: BorderRadius.circular(14.r),
                                      ),
                                      child: Icon(Icons.code_rounded, color: const Color(0xFF1976D2), size: 24.sp),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  c.name ?? "دورة برمجية",
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    fontWeight: FontWeight.bold,
                                                    fontFamily: 'Janna LT Regular',
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFE8F5E9),
                                                  borderRadius: BorderRadius.circular(8.r),
                                                ),
                                                child: Text(
                                                  "نشط",
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.bold,
                                                    fontFamily: 'Janna LT Regular',
                                                    color: const Color(0xFF2E7D32),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            "12 فيديو | 12 PDF | 12 اختبار",
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              fontFamily: 'Janna LT Regular',
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                const Divider(height: 1),
                                SizedBox(height: 10.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "الطلاب: ${(pId * 12) + 5}",
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontFamily: 'Janna LT Regular',
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        physics: const BouncingScrollPhysics(),
                                        reverse: true,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildActionButton("إدارة المحتوى", () {
                                              Get.to(() => CustomSwitchState(
                                                    isBrowsing: false,
                                                    programID: pId,
                                                    programTitle: c.name,
                                                  ));
                                            }, isPrimary: true),
                                            SizedBox(width: 6.w),
                                            _buildActionButton("تعديل", () {
                                              _showEditCourseDialog(context, c);
                                            }, isPrimary: false),
                                            SizedBox(width: 6.w),
                                            _buildActionButton("الطلاب", () {
                                              _showCourseStudents(context, c.name ?? 'الدورة');
                                            }, isPrimary: false),
                                            SizedBox(width: 6.w),
                                            _buildActionButton("الامتحانات", () {
                                              Get.to(() => TeacherStudentSubmissionsScreen(courseTitle: c.name ?? 'الدورة'));
                                            }, isPrimary: false),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),

              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSampleCourseCard({
    required String title,
    required String subtitle,
    required String tag,
    required String status,
    required bool isStatusGreen,
    required String studentCount,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required int courseId,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18.r),
          onTap: () {
            Get.to(() => CustomSwitchState(
                  isBrowsing: false,
                  programID: courseId,
                  programTitle: title,
                ));
          },
          child: Padding(
            padding: EdgeInsets.all(14.w),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Icon(icon, color: iconColor, size: 24.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Janna LT Regular',
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: isStatusGreen ? const Color(0xFFE8F5E9) : const Color(0xFFFFF8E1),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Janna LT Regular',
                                    color: isStatusGreen ? const Color(0xFF2E7D32) : const Color(0xFFF57F17),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontFamily: 'Janna LT Regular',
                              color: Colors.grey.shade500,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 9.sp,
                                fontFamily: 'Janna LT Regular',
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                const Divider(height: 1),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "الطلاب: $studentCount",
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.grey.shade600,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        reverse: true,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildActionButton("إدارة المحتوى", () {
                              Get.to(() => CustomSwitchState(
                                    isBrowsing: false,
                                    programID: courseId,
                                    programTitle: title,
                                  ));
                            }, isPrimary: true),
                            SizedBox(width: 6.w),
                            _buildActionButton("تعديل", () {
                              _showEditSampleDialog(title);
                            }, isPrimary: false),
                            SizedBox(width: 6.w),
                            _buildActionButton("الطلاب", () {
                              _showCourseStudents(context, title);
                            }, isPrimary: false),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, VoidCallback onTap, {required bool isPrimary}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: isPrimary ? const Color(0xFFE3F2FD) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Janna LT Regular',
            color: isPrimary ? const Color(0xFF1976D2) : Colors.black87,
          ),
        ),
      ),
    );
  }

  void _showEditCourseDialog(BuildContext context, ProgramsHomeData program) {
    Get.to(() => EditCourseCleb(
          courseId: program.documentId ?? program.id,
          title: program.name,
          description: program.description,
          image: program.image,
        ));
  }

  void _showEditSampleDialog(String currentTitle) {
    Get.to(() => EditCourseCleb(
          title: currentTitle,
        ));
  }
}
