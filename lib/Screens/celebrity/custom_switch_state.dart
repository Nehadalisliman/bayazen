import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:e_learning/Screens/celebrity/category/category_details.dart';
import 'package:e_learning/Screens/celebrity/chapters/chapter_detail.dart';
import 'package:e_learning/Screens/celebrity/edit_category_screen.dart';
import 'package:e_learning/Screens/celebrity/pagination/model/library_item.dart';
import 'package:e_learning/Screens/celebrity/store/video_story.dart';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/Widgets/custom_text.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/helpers/helper_dio.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:e_learning/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'library/edit_library.dart';
import 'pagination/model/category_item.dart';
import 'add_video_screen.dart';
import 'add_educational_curricula.dart';
import 'assignments/upload_assignment_screen.dart';
import 'library/create_library_screen.dart';
import 'courses/course_students_screen.dart';
import '../student/student_lesson_view.dart';

const double borderRadius = 25.0;

class CustomSwitchState extends StatefulWidget {
  final bool isBrowsing;
  final int? celebId;
  final String? programTitle;
  final int? programID;

  const CustomSwitchState({
    Key? key,
    this.programTitle,
    this.programID,
    this.isBrowsing = false,
    this.celebId,
  }) : super(key: key);

  @override
  _CustomSwitchStateState createState() => _CustomSwitchStateState();
}

class _CustomSwitchStateState extends State<CustomSwitchState>
    with SingleTickerProviderStateMixin {
  PageController? _pageController;
  int activePageIndex = 0;
  int? lastID;

  final PagingController<int, CategoryItem> _pagingCategoryController =
      PagingController(firstPageKey: 0);

  final PagingController<int, LibraryItem> _pagingLibraryController =
      PagingController(firstPageKey: 0);

  List<Map<String, dynamic>> courseVideos = [];
  bool isLoadingVideos = false;

  Future<void> fetchCourseVideos() async {
    setState(() => isLoadingVideos = true);
    try {
      final firebaseService = FirebaseService();
      final videos = await firebaseService.getCollection('videos');
      courseVideos = videos.where((v) {
        final pId = v['programId'];
        return pId == widget.programID || pId?.toString() == widget.programID?.toString();
      }).toList();
    } catch (e) {
      log("Fetch videos error: $e");
    } finally {
      if (mounted) setState(() => isLoadingVideos = false);
    }
  }

  getDataCategoriesFromApi({int? lastId, required bool isFirst}) async {
    try {
      var query = isFirst
          ? {"programId": widget.programID, "onlySome": true}
          : {"programId": widget.programID, "onlySome": true, "lastId": lastId};

      var response = await HelperDio.get(
        endpoint: 'categories',
        data: query,
        token: userToken,
      );

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic>? data = response.data['categories'];
        bool? last = response.data['Last'] ?? true;
        List<CategoryItem> categoryItems = [];
        if (data != null) {
          for (var element in data) {
            categoryItems.add(CategoryItem.fromJson(element));
          }
        }
        if (categoryItems.isEmpty) {
          categoryItems.add(CategoryItem(id: 1, title: 'المنهج الأساسي للبرمجة وتطوير التطبيقات'));
        }
        return {'last': last, 'categories': categoryItems};
      }
    } catch (_) {}

    try {
      final firebaseService = FirebaseService();
      var list = await firebaseService.getCollection('categories');
      List<CategoryItem> categoryItems = [];
      for (var doc in list) {
        if (doc['title'] != null) {
          categoryItems.add(CategoryItem(id: doc['id'] is int ? doc['id'] : 1, title: doc['title']));
        }
      }
      if (categoryItems.isEmpty) {
        categoryItems.add(CategoryItem(id: 1, title: 'المنهج الأساسي للدورة والبرمجة'));
      }
      return {'last': true, 'categories': categoryItems};
    } catch (_) {
      return {'last': true, 'categories': [CategoryItem(id: 1, title: 'المنهج الأساسي للدورة والبرمجة')]};
    }
  }

  getDataCategoriesFromApiBrowsing({int? lastId, required bool isFirst}) async {
    return await getDataCategoriesFromApi(lastId: lastId, isFirst: isFirst);
  }

  Future<void> fetchNewPageCategories() async {
    bool? last;
    List<CategoryItem>? newItems = [];
    var data;

    try {
      if (lastID == -1 || lastID == null) {
        data = widget.isBrowsing
            ? await getDataCategoriesFromApiBrowsing(isFirst: true, lastId: 0)
            : await getDataCategoriesFromApi(isFirst: true, lastId: 0);
        last = data['last'] ?? true;
        newItems = data['categories'];

        if (last!) {
          _pagingCategoryController.appendLastPage(newItems!);
          return;
        }
        lastID = newItems!.isNotEmpty ? newItems.last.id : 1;
        _pagingCategoryController.appendPage(newItems, lastID);
        return;
      }
      data = widget.isBrowsing
          ? await getDataCategoriesFromApiBrowsing(isFirst: false, lastId: lastID)
          : await getDataCategoriesFromApi(isFirst: false, lastId: lastID);
      last = data['last'] ?? true;
      newItems = data['categories'];
      if (last!) {
        lastID = newItems!.isNotEmpty ? newItems.last.id : 1;
        _pagingCategoryController.appendLastPage(newItems);
        return;
      } else {
        lastID = newItems!.isNotEmpty ? newItems.last.id : 1;
        _pagingCategoryController.appendPage(newItems, lastID);
        return;
      }
    } catch (e) {
      _pagingCategoryController.appendLastPage([CategoryItem(id: 1, title: widget.programTitle ?? 'الدورة التعليمية')]);
    }
  }

  getDataLibrariesFromApiBrowsing({int? lastId, required bool isFirst}) async {
    return await getDataLibrariesFromApi(lastId: lastId, isFirst: isFirst);
  }

  getDataLibrariesFromApi({int? lastId, required bool isFirst}) async {
    try {
      var query = isFirst
          ? {"programId": widget.programID, "onlySome": true}
          : {"programId": widget.programID, "onlySome": true, "lastId": lastId};
      var response = await HelperDio.get(
        endpoint: 'libraries',
        data: query,
        token: userToken,
      );

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic>? data = response.data['libraries'];
        bool? last = response.data['Last'] ?? true;
        List<LibraryItem> libraryItems = [];
        if (data != null) {
          for (var element in data) {
            libraryItems.add(LibraryItem.fromJson(element));
          }
        }
        if (libraryItems.isEmpty) {
          libraryItems.add(LibraryItem(id: 1, title: 'المكتبة الافتراضية العامة', description: 'مكتبة الملفات والمراجع الأساسية للدورة'));
        }
        return {'last': last, 'categories': libraryItems};
      }
    } catch (_) {}

    try {
      final firebaseService = FirebaseService();
      var list = await firebaseService.getCollection('libraries');
      List<LibraryItem> libraryItems = [];
      for (var doc in list) {
        if (doc['title'] != null) {
          libraryItems.add(LibraryItem(id: doc['id'] is int ? doc['id'] : 1, title: doc['title'], description: doc['description'] ?? ''));
        }
      }
      if (libraryItems.isEmpty) {
        libraryItems.add(LibraryItem(id: 1, title: 'مكتبة المراجع والمستندات', description: 'المراجع الشاملة والمذكرات'));
      }
      return {'last': true, 'categories': libraryItems};
    } catch (_) {
      return {'last': true, 'categories': [LibraryItem(id: 1, title: 'مكتبة المراجع والمستندات', description: 'المراجع الشاملة والمذكرات')]};
    }
  }

  Future<void> fetchNewPageLibraries() async {
    bool? last;
    List<LibraryItem>? newItems = [];
    var data;

    try {
      if (lastID == -1 || lastID == null) {
        data = widget.isBrowsing
            ? await getDataLibrariesFromApiBrowsing(isFirst: true, lastId: 0)
            : await getDataLibrariesFromApi(isFirst: true, lastId: 0);
        last = data['last'] ?? true;
        newItems = data['categories'];

        if (last!) {
          _pagingLibraryController.appendLastPage(newItems!);
          return;
        }
        lastID = newItems!.isNotEmpty ? newItems.last.id : 1;
        _pagingLibraryController.appendPage(newItems, lastID);
        return;
      }
      data = widget.isBrowsing
          ? await getDataLibrariesFromApiBrowsing(isFirst: false, lastId: lastID)
          : await getDataLibrariesFromApi(isFirst: false, lastId: lastID);
      last = data['last'] ?? true;
      newItems = data['categories'];
      if (last!) {
        lastID = newItems!.isNotEmpty ? newItems.last.id : 1;
        _pagingLibraryController.appendLastPage(newItems);
        return;
      } else {
        lastID = newItems!.isNotEmpty ? newItems.last.id : 1;
        _pagingLibraryController.appendPage(newItems, lastID);
        return;
      }
    } catch (e) {
      _pagingLibraryController.appendLastPage([LibraryItem(id: 1, title: 'مكتبة المراجع والمستندات', description: 'المراجع الشاملة والمذكرات')]);
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    _pagingCategoryController.dispose();
    _pagingLibraryController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    lastID = -1;
    _pageController = PageController(initialPage: activePageIndex);
    _pagingCategoryController.addPageRequestListener((page) {
      fetchNewPageCategories();
    });
    _pagingLibraryController.addPageRequestListener((page) {
      fetchNewPageLibraries();
    });
    fetchCourseVideos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE1F5FE), // Soft pastel sky blue
              Color(0xFFFFF3E0), // Soft pastel warm peach
              Color(0xFFF4F6F9),
            ],
            stops: [0.0, 0.25, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom Header App Bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  children: [
                    // Back Button
                    InkWell(
                      onTap: () {
                        Get.back();
                      },
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(Icons.arrow_back_ios_rounded, size: 18.sp, color: Colors.black87),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        !widget.isBrowsing ? "لوحة المدرس" : (widget.programTitle ?? "تفاصيل الدورة"),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Janna LT Regular',
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    // Notification Icon & Profile Avatar
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.notifications_none_rounded, color: Colors.black87, size: 22.sp),
                          onPressed: () {},
                        ),
                        SizedBox(width: 4.w),
                        AppImage(
                          imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500',
                          width: 34.r,
                          height: 34.r,
                          borderRadius: BorderRadius.circular(17.r),
                          fit: BoxFit.cover,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: <Widget>[
                      // Teacher Quick Action 2x2 Grid Cards
                      if (!widget.isBrowsing) ...[
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTeacherActionGridCard(
                                icon: Icons.library_add_rounded,
                                iconBgColor: const Color(0xFFE8F5E9),
                                iconColor: const Color(0xFF2E7D32),
                                title: "إضافة منهج تعليمي",
                                subtitle: "إضافة قسم أو تصنيف جديد",
                                onTap: () {
                                  Get.to(() => AddEducationalCurricula(programId: widget.programID ?? 1))?.then((_) {
                                    _pagingCategoryController.refresh();
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTeacherActionGridCard(
                                icon: Icons.video_call_rounded,
                                iconBgColor: const Color(0xFFE3F2FD),
                                iconColor: const Color(0xFF1976D2),
                                title: "رفع فيديو درس جديد",
                                subtitle: "إضافة فيديو تعليمي إلى الدورة",
                                onTap: () {
                                  Get.to(() => AddVideoScreen(programId: widget.programID ?? 1))?.then((_) {
                                    fetchCourseVideos();
                                    _pagingCategoryController.refresh();
                                    _pagingLibraryController.refresh();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTeacherActionGridCard(
                                icon: Icons.quiz_rounded,
                                iconBgColor: const Color(0xFFFFF3E0),
                                iconColor: const Color(0xFFE65100),
                                title: "إنشاء اختبار/امتحان",
                                subtitle: "أسئلة تفاعلية، تصحيح تلقائي",
                                onTap: () {
                                  Get.to(() => const UploadAssignmentScreen())?.then((_) {
                                    fetchCourseVideos();
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTeacherActionGridCard(
                                icon: Icons.people_alt_rounded,
                                iconBgColor: const Color(0xFFE0F7FA),
                                iconColor: const Color(0xFF006064),
                                title: "إدارة طلاب الدورة",
                                subtitle: "عرض الطلاب والرسوم والمتابعة",
                                onTap: () {
                                  Get.to(() => CourseStudentsScreen(courseTitle: widget.programTitle ?? 'الدورة'));
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                      ],

                      // Tab Menu Selector Bar (Only in student browsing mode)
                      if (widget.isBrowsing) ...[
                        _menuBar(context),
                        SizedBox(height: 16.h),

                        // Tab View List Content
                        SizedBox(
                          height: 380.h,
                          child: PageView(
                            controller: _pageController,
                            physics: const BouncingScrollPhysics(),
                            onPageChanged: (int i) {
                              FocusScope.of(context).unfocus();
                              setState(() {
                                activePageIndex = i;
                              });
                            },
                            children: <Widget>[
                              // Tab 0: فيديوهات الدورة
                              isLoadingVideos
                                  ? const Center(child: CircularProgressIndicator())
                                  : courseVideos.isEmpty
                                      ? Center(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.video_library_outlined, size: 40.sp, color: Colors.grey.shade400),
                                              SizedBox(height: 8.h),
                                              Text("لا توجد فيديوهات مضافة لهذه الدورة بعد", style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: Colors.grey)),
                                            ],
                                          ),
                                        )
                                      : ListView.builder(
                                          physics: const BouncingScrollPhysics(),
                                          itemCount: courseVideos.length,
                                          itemBuilder: (context, index) {
                                            final vid = courseVideos[index];
                                            final videoTitle = vid['title'] ?? 'درس فيديو';
                                            final videoDesc = vid['description'] ?? '';
                                            final videoLink = vid['link'] ?? '';

                                            return Container(
                                              margin: EdgeInsets.only(bottom: 12.h),
                                              padding: EdgeInsets.all(14.w),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(18.r),
                                                boxShadow: [
                                                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 3)),
                                                ],
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: EdgeInsets.all(10.w),
                                                        decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(12.r)),
                                                        child: Icon(Icons.play_circle_fill_rounded, color: const Color(0xFF1976D2), size: 24.sp),
                                                      ),
                                                      SizedBox(width: 12.w),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(videoTitle, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5.sp, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                                                            if (videoDesc.isNotEmpty) ...[
                                                              SizedBox(height: 3.h),
                                                              Text(videoDesc, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
                                                            ],
                                                          ],
                                                        ),
                                                      ),
                                                      ElevatedButton.icon(
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: primaryColor,
                                                          elevation: 0,
                                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                                                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                                        ),
                                                        onPressed: () {
                                                          Get.to(() => StudentLessonView(
                                                                lessonTitle: videoTitle,
                                                                videoUrl: videoLink,
                                                                pdfFileName: '$videoTitle.pdf',
                                                              ));
                                                        },
                                                        icon: const Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white),
                                                        label: Text("مشاهدة", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 12.h),
                                                  const Divider(height: 1),
                                                  SizedBox(height: 10.h),
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                    children: [
                                                      _buildVideoModuleBadge(Icons.picture_as_pdf_rounded, "ملف الدرس (PDF)", Colors.red.shade700, () {
                                                        Get.to(() => StudentLessonView(
                                                              lessonTitle: videoTitle,
                                                              videoUrl: videoLink,
                                                              pdfFileName: '$videoTitle.pdf',
                                                            ));
                                                      }),
                                                      _buildVideoModuleBadge(Icons.quiz_rounded, "اختبار الدرس", Colors.orange.shade800, () {
                                                        Get.to(() => StudentLessonView(
                                                              lessonTitle: videoTitle,
                                                              videoUrl: videoLink,
                                                              pdfFileName: '$videoTitle.pdf',
                                                            ));
                                                      }),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),

                              // Tab 1: سلسلة المكتبات
                              RefreshIndicator(
                                color: primaryColor,
                                onRefresh: () => Future.sync(
                                  () {
                                    setState(() {
                                      lastID = -1;
                                      _pagingLibraryController.refresh();
                                    });
                                  },
                                ),
                                child: PagedListView<int, LibraryItem>(
                                  pagingController: _pagingLibraryController,
                                  builderDelegate: PagedChildBuilderDelegate<LibraryItem>(
                                    noItemsFoundIndicatorBuilder: ((context) => Center(
                                          child: Text(
                                            "لا توجد مكتبات مضافة حالياً",
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: 'Janna LT Regular',
                                              color: Colors.grey,
                                            ),
                                          ),
                                        )),
                                    itemBuilder: (context, item, index) {
                                      return cardLibrary(
                                        id: item.id,
                                        name: item.title!,
                                        description: item.description ?? "المراجع الشاملة والمذكرات",
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12.h),
                      ],

                      // Bottom Teacher Stats Card (Matching reference image 2)
                      if (!widget.isBrowsing)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "الطلاب النشطون: ",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna LT Regular',
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    "120",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna LT Regular',
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    "الإنجاز: ",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna LT Regular',
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Text(
                                    "80%",
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Janna LT Regular',
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeacherActionGridCard({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: iconBgColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: iconColor, size: 22.sp),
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
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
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
            ],
          ),
        ),
      ),
    );
  }



  Widget cardCategory(String name, int? id) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Container(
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
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(16.r),
            onTap: () {
              Get.to(() => CategoryDetails(
                    isBrowsing: widget.isBrowsing,
                    celebId: widget.celebId,
                    programTitle: widget.programTitle,
                    categoryTitle: name,
                    categoryId: id,
                  ));
            },
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(Icons.menu_book_rounded, color: const Color(0xFF1976D2), size: 22.sp),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontFamily: 'Janna LT Regular',
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  if (!widget.isBrowsing)
                    IconButton(
                      onPressed: () {
                        Get.to(() => EditCategory(
                              title: name,
                              categoryId: id,
                            ));
                      },
                      icon: Icon(Icons.mode_edit_outlined, color: primaryColor, size: 20.sp),
                    ),
                  Icon(Icons.arrow_back_ios_rounded, color: Colors.grey.shade400, size: 16.sp),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget cardLibrary({int? id, required String name, required String description}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Container(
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
          borderRadius: BorderRadius.circular(18.r),
          child: InkWell(
            borderRadius: BorderRadius.circular(18.r),
            onTap: () {
              Get.to(() => ChapterDetails(
                    isBrowsing: widget.isBrowsing,
                    celebId: widget.celebId,
                    programTitle: widget.programTitle,
                    libraryName: name,
                    programId: widget.programID,
                  ));
            },
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F2FD),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Icon(Icons.library_books_rounded, color: const Color(0xFF1976D2), size: 24.sp),
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: 'Janna LT Regular',
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            if (description.isNotEmpty) ...[
                              SizedBox(height: 4.h),
                              Text(
                                description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 11.sp,
                                  fontFamily: 'Janna LT Regular',
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  const Divider(height: 1),
                  SizedBox(height: 10.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildLibraryBadge(Icons.play_circle_fill_rounded, "فيديو الشرح", const Color(0xFF1976D2)),
                      _buildLibraryBadge(Icons.picture_as_pdf_rounded, "ملف PDF", Colors.red.shade700),
                      _buildLibraryBadge(Icons.quiz_rounded, "اختبار تفاعلي", Colors.orange.shade800),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLibraryBadge(IconData icon, String label, Color color) {
    return InkWell(
      onTap: () {
        if (label.contains("فيديو")) {
          Get.to(() => const VideoStory(videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'));
        } else if (label.contains("PDF")) {
          Get.dialog(
            Center(
              child: Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: primaryColor),
                    SizedBox(height: 16.h),
                    Text(
                      "جاري تحميل وتجهيز ملف الـ PDF...",
                      style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            barrierDismissible: false,
          );
          Future.delayed(const Duration(milliseconds: 1200), () {
            Get.back(); // close loading dialog
            Get.to(() => StudentLessonView(
                  lessonTitle: "مستندات المكتبة والمراجع الشاملة",
                  videoUrl: '',
                  pdfFileName: 'Comprehensive_Reference.pdf',
                ));
          });
        } else {
          Get.dialog(
            Center(
              child: Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: primaryColor),
                    SizedBox(height: 16.h),
                    Text(
                      "جاري تحميل الاختبار التفاعلي...",
                      style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),
            barrierDismissible: false,
          );
          Future.delayed(const Duration(milliseconds: 1000), () {
            Get.back(); // close loading dialog
            Get.to(() => StudentLessonView(
                  lessonTitle: "الاختبار التفاعلي الشامل",
                  videoUrl: '',
                  hasQuiz: true,
                ));
          });
        }
      },
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.sp, color: color),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'Janna LT Regular',
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoModuleBadge(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15.sp, color: color),
            SizedBox(width: 5.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'Janna LT Regular',
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Row(
        children: <Widget>[
          _buildPillTab(0, "فيديوهات الدورة"),
          _buildPillTab(1, "سلسلة المكتبات"),
        ],
      ),
    );
  }

  Widget _buildPillTab(int index, String title) {
    bool isSelected = activePageIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          _pageController!.animateToPage(index, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2B5899) : Colors.transparent,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFF2B5899).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade800,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
            ),
          ),
        ),
      ),
    );
  }
}
