import 'dart:developer';
import 'dart:io';
import 'package:e_learning/Controllers/celeb/upload_video_controller.dart';
import 'package:e_learning/Models/celebrity/chapter_model.dart';
import 'package:e_learning/Screens/celebrity/store/video_story.dart';
import 'package:e_learning/core/global/globalloading.dart';
import 'package:e_learning/Widgets/custom_elevated_button.dart';
import 'package:e_learning/Widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../Widgets/custom_text_field.dart';
import '../../Widgets/flushbar_helper.dart';
import '../../Widgets/custom_back_button.dart';
import '../../constants.dart';

class AddVideoScreen extends StatefulWidget {
  final List<Chapter> chapters;
  final List<dynamic>? libraries;

  final int programId;
  AddVideoScreen({
    Key? key,
    this.chapters = const [],
    this.programId = 1,
    this.libraries,
  }) : super(key: key);

  @override
  State<AddVideoScreen> createState() => _AddVideoScreenState();
}

class _AddVideoScreenState extends State<AddVideoScreen> {
  File? _video;

  VideoPlayerController? _videoPlayerController;

  static final dropdownchaptersController = TextEditingController();
  static final dropdownlibrariesController = TextEditingController();

  String? selectedChapter;
  String? selectedLibraryName;

  List<String> chaptersList = [
    'الفصل الأول: مقدمة الدورة',
    'الفصل الثاني: التطبيق العملي',
  ];

  List<String> librariesList = ['المكتبة الافتراضية العامة'];

  void _showAddChapterDialog() {
    final TextEditingController newChapController = TextEditingController();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة فصل جديد", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newChapController,
              decoration: InputDecoration(
                hintText: "أدخل عنوان الفصل الجديد...",
                hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  final newChap = newChapController.text.trim();
                  if (newChap.isNotEmpty) {
                    setState(() {
                      if (!chaptersList.contains(newChap)) {
                        chaptersList.add(newChap);
                      }
                      selectedChapter = newChap;
                      dropdownchaptersController.text = newChap;
                    });
                    Get.back();
                    Get.snackbar("نجاح", "تم إضافة وتحديد الفصل الجديد بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                  }
                },
                child: Text("إضافة وتحديد", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddLibraryDialog() {
    final TextEditingController newLibController = TextEditingController();
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text("إضافة مكتبة جديدة", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 15.sp, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newLibController,
              decoration: InputDecoration(
                hintText: "أدخل عنوان المكتبة الجديدة...",
                hintStyle: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 12.sp, color: Colors.grey.shade400),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                onPressed: () {
                  final newLib = newLibController.text.trim();
                  if (newLib.isNotEmpty) {
                    setState(() {
                      if (!librariesList.contains(newLib)) {
                        librariesList.add(newLib);
                      }
                      selectedLibraryName = newLib;
                      dropdownlibrariesController.text = newLib;
                    });
                    Get.back();
                    Get.snackbar("نجاح", "تم إضافة وتحديد المكتبة الجديدة بنجاح", backgroundColor: Colors.green, colorText: Colors.white);
                  }
                },
                child: Text("إضافة وتحديد", style: TextStyle(fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // todo عنوان الفيديو
  final titleController = TextEditingController();

  // todo الوصف
  final descriptionController = TextEditingController();

  // todo عنوان المكتبه
  final librariesController = TextEditingController();

  // todo عنوان الشابتر
  final chaptersController = TextEditingController();

  final picker = ImagePicker();
  late UploadVideoController uploadController;

  @override
  void initState() {
    super.initState();
    uploadController = Get.isRegistered<UploadVideoController>()
        ? Get.find<UploadVideoController>()
        : Get.put(UploadVideoController());
    uploadController.getLibrary(widget.programId);
  }

  @override
  void dispose() {
    if (_videoPlayerController != null) {
      _videoPlayerController!.dispose();
    }
    super.dispose();
  }

  static final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    log("rebudVideo ALl");
    return Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          centerTitle: true,
          toolbarHeight: 45.h,
          backgroundColor: Colors.white,
          elevation: 0,
          leading: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: CustomBackButton(),
          ),
          title: customText(
              text: 'رفع فيديو',
              color: Colors.black,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold),
        ),
        body: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                StatefulBuilder(builder: (BuildContext context, setTState) {
                  if (_video == null) {
                    return Padding(
                      padding: EdgeInsets.only(
                        top: 10.h,
                        left: 10.w,
                        right: 10.w,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Colors.grey.shade300,
                        ),
                        height: 150.h,
                        child: Center(
                          child: IconButton(
                              color: Colors.blueAccent,
                              onPressed: () async {
                                final video = (await picker.pickVideo(
                                    source: ImageSource.gallery))!;
                                _video = File(video.path);
                                _videoPlayerController =
                                    VideoPlayerController.file(_video!)
                                      ..initialize().then((_) {
                                        setState(() {});
                                      });
                              },
                              icon: const Icon(Icons.cloud_upload_outlined)),
                        ),
                      ),
                    );
                  }
                  return Directionality(
                    textDirection: TextDirection.ltr,
                    child: VideoStory(
                      videoUrl: _video!.path,
                    ),
                  );
                }),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 30.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("اختر المكتبة التعليمية", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                          TextButton.icon(
                            onPressed: _showAddLibraryDialog,
                            icon: const Icon(Icons.add_rounded, size: 16, color: primaryColor),
                            label: Text(
                              "إضافة مكتبة جديدة",
                              style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: primaryColor, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      customLibrariesDropDown(context),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("عنوان الفصل / القسم", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
                          TextButton.icon(
                            onPressed: _showAddChapterDialog,
                            icon: const Icon(Icons.add_rounded, size: 16, color: primaryColor),
                            label: Text(
                              "إضافة فصل جديد",
                              style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 11.sp, color: primaryColor, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      customChaptersDropDown(context),
                      SizedBox(height: 20.h),
                      CustomTextField(
                        controller: titleController,
                        hintText: 'عنوان الفيديو',
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return "برجاء ادخال عنوان فيديو";
                          }
                          if (value.length < 3) {
                            return "عنوان الفيديو يجب ان يكون اكثر من 3 حروف";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20.h),
                      CustomTextField(
                        controller: descriptionController,
                        hintText: 'الوصف',
                        maxLines: 4,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return "برجاء ادخال وصف فيديو";
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Obx(() {
              if (uploadController.isVideoUploading.value) {
                return Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey.shade100,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "جاري رفع الفيديو (${uploadController.uploadString.value})",
                            style: TextStyle(
                              color: primaryColor,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Janna LT Regular',
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              await uploadController.cancelUpload();
                            },
                            icon: Icon(
                              Icons.cancel_outlined,
                              color: Colors.red,
                              size: 24.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      LinearProgressIndicator(
                        value: uploadController.uploadValue.value / 100,
                        color: primaryColor,
                      ),
                    ],
                  ),
                );
              }

              return customElevatedButton(
                text: 'رفع',
                onPressed: () async {
                  if (_video == null) {
                    FlashHelper().errorBar(
                        duration: const Duration(seconds: 4),
                        message: "برجاء رفع محتوي فيديو");
                    return;
                  }
                  if (_formKey.currentState!.validate()) {
                    await uploadController.uploadVideo(
                      programId: widget.programId,
                      chapter: selectedChapter ?? 'الفصل الأول',
                      library_title: selectedLibraryName ?? 'المكتبة العامة',
                      description: descriptionController.text,
                      title: titleController.text,
                      context: context,
                      videoPath: _video?.path ?? 'video.mp4',
                    );
                    Get.back();
                  }
                },
              );
            }),
          ),
        ),
    );
  }

  Widget customLibrariesDropDown(BuildContext context) {
    return GetBuilder<UploadVideoController>(
      builder: (controller) {
        if (controller.islibLoading.value) {
          return const Center(child: GlobalLoading());
        }

        List<String> libNames = List.from(librariesList);
        try {
          if (controller.libraries != null && controller.libraries.isNotEmpty) {
            for (var lib in controller.libraries) {
              if (lib != null && lib.title != null && !libNames.contains(lib.title)) {
                libNames.add(lib.title!);
              }
            }
          }
        } catch (_) {}

        if (widget.libraries != null) {
          try {
            for (var item in widget.libraries!) {
              if (item != null) {
                if (item.title != null && !libNames.contains(item.title)) {
                  libNames.add(item.title!);
                }
              }
            }
          } catch (_) {}
        }

        if (selectedLibraryName == null || !libNames.contains(selectedLibraryName)) {
          selectedLibraryName = libNames.first;
          dropdownlibrariesController.text = selectedLibraryName!;
        }

        return DropdownButtonFormField<String>(
          value: selectedLibraryName,
          icon: const Icon(Icons.arrow_drop_down),
          iconSize: 24,
          elevation: 16,
          style: const TextStyle(color: Colors.black, fontFamily: 'Janna LT Regular'),
          decoration: InputDecoration(
            border: outlineInputBorder(),
            errorBorder: outlineInputBorder(),
            focusedBorder: outlineInputBorder(),
            enabledBorder: outlineInputBorder(),
          ),
          hint: const Text('يرجي اختيار المكتبة التي أنشأتها', style: TextStyle(fontFamily: 'Janna LT Regular')),
          onChanged: (String? newValue) {
            setState(() {
              selectedLibraryName = newValue;
              dropdownlibrariesController.text = newValue ?? '';
            });
          },
          items: libNames
              .map((name) => DropdownMenuItem<String>(
                    value: name,
                    child: Text(name, style: const TextStyle(fontFamily: 'Janna LT Regular')),
                  ))
              .toList(),
        );
      },
    );
  }

  OutlineInputBorder outlineInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.black.withOpacity(0.1), width: 0.5),
    );
  }

  Widget customChaptersDropDown(BuildContext context) {
    return GetBuilder<UploadVideoController>(
      builder: (controller) {
        if (controller.isChapterLoading.value == true) {
          return const Center(child: GlobalLoading());
        }
        try {
          if (controller.chapters != null && controller.chapters.isNotEmpty) {
            for (var c in controller.chapters) {
              if (c != null && c.title != null && !chaptersList.contains(c.title)) {
                chaptersList.add(c.title!);
              }
            }
          }
        } catch (_) {}

        if (selectedChapter == null || !chaptersList.contains(selectedChapter)) {
          selectedChapter = chaptersList.first;
          dropdownchaptersController.text = selectedChapter!;
        }

        return DropdownButtonFormField<String>(
          value: selectedChapter,
          icon: const Icon(Icons.arrow_drop_down),
          iconSize: 24,
          elevation: 16,
          style: const TextStyle(color: Colors.black, fontFamily: 'Janna LT Regular'),
          decoration: InputDecoration(
            border: outlineInputBorder(),
            errorBorder: outlineInputBorder(),
            focusedBorder: outlineInputBorder(),
            enabledBorder: outlineInputBorder(),
          ),
          hint: const Text('عنوان الفصل / اختر العنوان', style: TextStyle(fontFamily: 'Janna LT Regular')),
          onChanged: (String? newValue) {
            setState(() {
              selectedChapter = newValue;
              dropdownchaptersController.text = newValue ?? '';
            });
          },
          items: chaptersList
              .map((chap) => DropdownMenuItem<String>(
                    value: chap,
                    child: Text(chap, style: const TextStyle(fontFamily: 'Janna LT Regular')),
                  ))
              .toList(),
        );
      },
    );
  }
}
