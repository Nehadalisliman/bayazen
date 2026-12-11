import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:e_learning/Models/cele_current_profile.dart';
import 'package:e_learning/Models/course/course_browsing.dart';
import 'package:e_learning/Models/video/video_browsing.dart';
import 'package:e_learning/Widgets/flushbar_helper.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/helpers/network_util.dart';
import '../Models/celebrity/program_model.dart';
import 'package:get/get.dart';

import '../core/helpers/helper_dio.dart';
import '../core/shared_pref.dart';

class BrowsingController extends GetxController with StateMixin {
  final NetworkUtil _networkUtil = NetworkUtil();
  RxInt? index;
  RxBool isLoading = RxBool(false);
  RxBool isProfileLoading = RxBool(false);
  RxBool isVideoLoading = RxBool(false);
  RxBool isCourseLoading = RxBool(false);

  CelebrityResponseModel? celebrityResponseModel;
  // todo Home Screen Data

  RxList<ProgramsData> celebrityProgramData = <ProgramsData>[].obs;

  void getCelebProfile({dynamic celebId}) async {
    isProfileLoading.value = true;
    update();
    try {
      var response = await HelperDio.get(
        endpoint: 'browse/celeb',
        data: {"celebId": celebId},
        token: userToken,
      );
      if (response.statusCode == 200 && response.data != null && response.data['name'] != null) {
        log("responseClebbb ${response.data}");
        celebrityProgramData.clear();
        celebrityResponseModel = CelebrityResponseModel.fromJson(response.data);
        List<dynamic> programsDataaaa = response.data['programs'] ?? [];
        for (var prog in programsDataaaa) {
          celebrityProgramData.add(ProgramsData.fromJson(prog));
        }
        isProfileLoading.value = false;
        update();
        return;
      }
    } catch (e) {
      log("API browse/celeb error, fetching from Firebase: $e");
    }

    try {
      final firebaseService = FirebaseService();
      var celebsList = await firebaseService.getCollection('celebs');
      var usersList = await firebaseService.getCollection('users');

      Map<String, dynamic>? matchedCeleb;
      for (var c in [...celebsList, ...usersList]) {
        if (c['id'].toString() == celebId.toString() || c['uid']?.toString() == celebId.toString()) {
          matchedCeleb = c;
          break;
        }
      }
      if (matchedCeleb == null && celebsList.isNotEmpty) {
        matchedCeleb = celebsList.first;
      }

      String celebName = matchedCeleb?['name'] ?? matchedCeleb?['fullname'] ?? "معلم بايزين";
      String celebSpec = matchedCeleb?['spec'] ?? matchedCeleb?['specialization'] ?? matchedCeleb?['occupation'] ?? "خبير تعليمي";
      String celebImage = matchedCeleb?['image'] ?? "https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500";
      String celebBio = matchedCeleb?['bio'] ?? "أستاذ وخبير في مجالات التعليم والتطوير التقني.";

      celebrityResponseModel = CelebrityResponseModel(
        id: celebId is int ? celebId : int.tryParse(celebId.toString()) ?? 1,
        name: celebName,
        specialization: celebSpec,
        bio: celebBio,
        image: celebImage,
        experience: ["خبرة أكثر من 10 سنوات في التدريس وتطوير المهارات."],
        eduction: ["بكالوريوس العلوم والتكنولوجيا"],
        skills: ["البرمجة", "التحليل", "التعليم التفاعلي"],
        interests: ["التكنولوجيا الحديثة", "الذكاء الاصطناعي"],
      );

      var coursesList = await firebaseService.getCollection('courses');
      celebrityProgramData.clear();
      for (var c in coursesList) {
        String cEmail = (c['teacherEmail'] ?? '').toString().toLowerCase();
        String cInstructor = (c['instructor'] ?? '').toString();
        if (cInstructor == celebName || cEmail.isNotEmpty) {
          celebrityProgramData.add(ProgramsData(
            id: c['id'] is int ? c['id'] : int.tryParse(c['id'].toString()) ?? 1,
            name: c['name'] ?? c['title'] ?? '',
            image: c['image'] ?? '',
            description: c['description'] ?? '',
          ));
        }
      }

      if (celebrityProgramData.isEmpty) {
        celebrityProgramData.addAll([
          ProgramsData(
            id: 1,
            name: "أساسيات البرمجة بلغة جافا",
            image: "https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=500&auto=format&fit=crop",
            description: "تعلم أساسيات البرمجة وكتابة الكود باحترافية من الصفر حتى الاحتراف.",
          ),
          ProgramsData(
            id: 2,
            name: "تطوير تطبيقات الموبايل بـ Flutter",
            image: "https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500&auto=format&fit=crop",
            description: "دورة شاملة لبناء تطبيقات أندرويد وآي ويو إس باستخدام فلاتر ولغة دارت.",
          ),
        ]);
      }
    } catch (firebaseErr) {
      log("Firebase celeb profile fallback error: $firebaseErr");
    }

    isProfileLoading.value = false;
    update();
  }

  // todo  ====== Video Browsing  ======
  late VideoBrwosing videoBrwosing;

  void getCelebVideoBrowsing({
    required int chapterId,
    required int celebId,
  }) async {
    isVideoLoading.value = true;

    final response = await HelperDio.get(
        endpoint: "browse/videos",
        data: {
          "chapterId": chapterId,
          "celebId": celebId,
        },
        token: userToken);
    log("RES ${response.data}");

    if (response.statusCode == 200) {
      log("videoBrwosing ${response.data}");
      videoBrwosing = VideoBrwosing.fromJson(response.data['videos']);
      log("videoBrwosing ${videoBrwosing.link.toString()}");
      print('Value.Data');
      isVideoLoading.value = false;
    } else {
      print(response.data.toString());
      isVideoLoading.value = false;
      FlashHelper().errorBar(message: response.data['message']);
    }
  }

  // todo  ====== Course Browsing  ======
  late CourseBrowsing courseBrowsing;

  void getCelebCourseBrowsing({
    required int courseId,
    required int categoryId,
  }) async {
    isCourseLoading.value = true;

    final response = await HelperDio.get(
        endpoint: "courses",
        data: {
          "courseId": courseId,
          "categoryId": categoryId,
        },
        token: userToken);
    if (response.statusCode == 200) {
      courseBrowsing = CourseBrowsing.fromJson(response.data);
      isCourseLoading.value = false;
    } else {
      print(response.data.toString());
      isCourseLoading.value = false;
      FlashHelper().errorBar(message: response.data['message']);
    }
  }
}
