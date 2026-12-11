import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/helpers/network_util.dart';
import 'package:get/get.dart';
import '../../Models/celebrity/program_model.dart';

class StudentHomeController extends GetxController {
  final _networkUtil = NetworkUtil();
  RxBool isProgramsLoading = RxBool(false);
  late ProgramModel programModel;
  RxString fullName = RxString('الطالب المميز');
  List<ProgramsData> progData = [];
  RxInt currentTab = 0.obs;

  void changeTab(int index) {
    currentTab.value = index;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    getPrograms();
    listenToCourses();
  }

  void listenToCourses() {
    try {
      FirebaseFirestore.instance.collection('courses').snapshots().listen((snapshot) {
        List<ProgramsData> list = [];
        for (var doc in snapshot.docs) {
          final c = doc.data();
          if (c['name'] != null || c['title'] != null) {
            list.add(ProgramsData(
              id: c['id'] is int ? c['id'] : int.tryParse(c['id'].toString()) ?? 1,
              name: c['name'] ?? c['title'] ?? '',
              image: c['image'] ?? '',
              description: c['description'] ?? '',
            ));
          }
        }
        progData = list;
        update();
      });
    } catch (e) {
      log("Listen to courses error: $e");
    }
  }

  Future<void> getPrograms() async {
    isProgramsLoading.value = true;
    update();

    try {
      final firebaseService = FirebaseService();
      var coursesList = await firebaseService.getCollection('courses');
      List<ProgramsData> list = [];
      if (coursesList.isNotEmpty) {
        for (var c in coursesList) {
          if (c['name'] != null || c['title'] != null) {
            list.add(ProgramsData(
              id: c['id'] is int ? c['id'] : int.tryParse(c['id'].toString()) ?? 1,
              name: c['name'] ?? c['title'] ?? '',
              image: c['image'] != null && c['image'].toString().isNotEmpty ? c['image'] : 'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500',
              description: c['description'] ?? 'دورة تعليمية تفاعلية',
            ));
          }
        }
      }

      if (list.isEmpty) {
        list = [
          ProgramsData(
            id: 1,
            name: 'دورة Flutter & Dart الشاملة',
            image: 'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500',
            description: 'دورة تعليمية احترافية في برمجة وتطوير تطبيقات الموبايل',
          ),
          ProgramsData(
            id: 2,
            name: 'مقدمة في علوم البيانات والذكاء الاصطناعي',
            image: 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=500',
            description: 'تعلم أساسيات تحليل البيانات وخوارزميات الذكاء الاصطناعي',
          ),
        ];
      }
      progData = list;

      var currentUser = firebaseService.currentUser;
      if (currentUser != null) {
        var userDoc = await firebaseService.getDocument('users', currentUser.uid);
        if (userDoc == null) {
          userDoc = await firebaseService.getDocument('students', currentUser.uid);
        }
        if (userDoc != null && (userDoc['fullname'] != null || userDoc['name'] != null)) {
          fullName.value = userDoc['fullname'] ?? userDoc['name'];
        } else if (currentUser.displayName != null && currentUser.displayName!.isNotEmpty) {
          fullName.value = currentUser.displayName!;
        } else if (currentUser.email != null) {
          fullName.value = currentUser.email!.split('@')[0];
        }
      } else {
        fullName.value = "طالب بايزين";
      }
    } catch (e) {
      log("Firebase fetch error in StudentHomeController: $e");
      progData = [
        ProgramsData(
          id: 1,
          name: 'دورة Flutter & Dart الشاملة',
          image: 'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500',
          description: 'دورة تعليمية احترافية في برمجة وتطوير تطبيقات الموبايل',
        ),
      ];
    }

    isProgramsLoading.value = false;
    update();
  }

  String progDialogTitle(int index) {
    if (progData.isNotEmpty && index < progData.length) {
      return progData[index].name ?? "";
    }
    return "";
  }
}
