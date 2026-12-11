import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteController extends GetxController {
  RxList<String> favoriteCourseIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? email = prefs.getString('email');
      List<String>? favs = prefs.getStringList('student_favorites_${email ?? 'user'}');
      if (favs != null) {
        favoriteCourseIds.assignAll(favs);
      }
    } catch (e) {
      print("Error loading favorites: $e");
    }
  }

  Future<void> toggleFavorite(String courseId) async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    String? email = prefs.getString('email');

    if (token == null || token.isEmpty) {
      Get.snackbar(
        "تنبيه تسجيل الدخول",
        "يرجى تسجيل الدخول بحسابك أولاً لإضافة الدورات إلى المفضلة",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (favoriteCourseIds.contains(courseId)) {
      favoriteCourseIds.remove(courseId);
      Get.snackbar(
        "المفضلة",
        "تمت الإزالة من المفضلة",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      favoriteCourseIds.add(courseId);
      Get.snackbar(
        "المفضلة",
        "تمت الإضافة إلى المفضلة بنجاح",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
    try {
      await prefs.setStringList('student_favorites_${email ?? 'user'}', favoriteCourseIds);
    } catch (e) {
      print("Error saving favorites: $e");
    }
  }

  bool isFavorite(String courseId) {
    return favoriteCourseIds.contains(courseId);
  }
}
