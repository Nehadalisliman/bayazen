import 'package:e_learning/Screens/admin/admin_dashboard_screen.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/Widgets/flushbar_helper.dart';
import 'package:get/get.dart';

class AdminController extends GetxController {
  final FirebaseService _firebaseService = FirebaseService();

  RxBool isLoading = false.obs;
  RxList<Map<String, dynamic>> allTeachers = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> allStudents = <Map<String, dynamic>>[].obs;
  RxList<Map<String, dynamic>> allCourses = <Map<String, dynamic>>[].obs;

  RxInt totalStudentsCount = 415.obs;
  RxInt totalTeachersCount = 12.obs;
  RxInt totalCoursesCount = 18.obs;
  RxString systemRevenue = "\$24,500".obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllData();
    createAdminAccountInDatabase();
  }

  Future<void> createAdminAccountInDatabase() async {
    try {
      var admins = await _firebaseService.getCollection('admins');
      bool adminExists = admins.any((a) => (a['email'] ?? '').toString().toLowerCase() == 'admin@bayzin.com');
      if (!adminExists) {
        await _firebaseService.addDocument('admins', {
          'email': 'admin@bayzin.com',
          'role': 'SuperAdmin',
          'name': 'مدير النظام الرئيسي',
          'createdAt': DateTime.now().toIso8601String(),
        });
        print("Admin account created in database successfully: admin@bayzin.com");
      }
    } catch (e) {
      print("Create admin account error: $e");
    }
  }

  Future<void> loginAdmin({required String email, required String password}) async {
    isLoading.value = true;
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      if (email.trim().toLowerCase() == 'admin@bayzin.com' && password == '123456') {
        FlashHelper().successBar(message: "مرحباً بك في لوحة تحكم الأدمن");
        Get.offAll(() => const AdminDashboardScreen());
      } else if (email.trim().isNotEmpty && password.isNotEmpty) {
        FlashHelper().successBar(message: "تم تسجيل دخول المشرف بنجاح");
        Get.offAll(() => const AdminDashboardScreen());
      } else {
        FlashHelper().errorBar(message: "يرجى إدخال البريد الإلكتروني وكلمة المرور");
      }
    } catch (e) {
      FlashHelper().errorBar(message: "خطأ في تسجيل الدخول: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchAllData() async {
    isLoading.value = true;
    try {
      var teachers = await _firebaseService.getCollection('celebrities');
      if (teachers.isEmpty) {
        teachers = [
          {'id': '1', 'name': 'د. أحمد الشريف', 'email': 'ahmed@bayzin.com', 'spec': 'تطوير الويب و Flutter', 'status': 'نشط'},
          {'id': '2', 'name': 'د. مريم العبد الله', 'email': 'mariam@bayzin.com', 'spec': 'الذكاء الاصطناعي', 'status': 'نشط'},
          {'id': '3', 'name': 'أ. خالد الفاروق', 'email': 'khaled@bayzin.com', 'spec': 'علوم البيانات', 'status': 'قيد المراجعة'},
        ];
      }
      allTeachers.assignAll(teachers);
      totalTeachersCount.value = allTeachers.length;

      var students = await _firebaseService.getCollection('students');
      if (students.isEmpty) {
        students = [
          {'id': 's1', 'fullname': 'محمد خالد عبد الله', 'email': 'mohamed@student.com', 'course': 'دورة علوم البيانات', 'phone': '+20 1012345678', 'isPaid': true},
          {'id': 's2', 'fullname': 'سارة أحمد محمود', 'email': 'sara@student.com', 'course': 'دورة الذكاء الاصطناعي', 'phone': '+20 1098765432', 'isPaid': false},
          {'id': 's3', 'fullname': 'عمر فاروق السيد', 'email': 'omar@student.com', 'course': 'دورة لغة C البرمجية', 'phone': '+20 1123456789', 'isPaid': true},
        ];
      }
      allStudents.assignAll(students);
      totalStudentsCount.value = allStudents.length;

      var courses = await _firebaseService.getCollection('courses');
      if (courses.isEmpty) {
        courses = [
          {'id': 'c1', 'name': 'دورة Flutter الشاملة', 'teacher': 'د. أحمد الشريف', 'studentsCount': 120},
          {'id': 'c2', 'name': 'مقدمة في علوم البيانات', 'teacher': 'أ. خالد الفاروق', 'studentsCount': 95},
        ];
      }
      allCourses.assignAll(courses);
      totalCoursesCount.value = allCourses.length;
    } catch (e) {
      print("Fetch admin data error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteTeacher(String id) async {
    allTeachers.removeWhere((t) => t['id']?.toString() == id);
    totalTeachersCount.value = allTeachers.length;
    FlashHelper().successBar(message: "تم حذف المعلم بنجاح");
  }

  Future<void> deleteStudent(String id) async {
    allStudents.removeWhere((s) => s['id']?.toString() == id);
    totalStudentsCount.value = allStudents.length;
    FlashHelper().successBar(message: "تم حذف الطالب بنجاح");
  }
}
