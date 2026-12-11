import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/Widgets/flushbar_helper.dart';

class PaymentController extends GetxController {
  final FirebaseService _firebaseService = FirebaseService();

  RxBool isLoading = false.obs;
  RxString selectedPaymentMethod = 'credit_card'.obs;
  RxList<Map<String, dynamic>> paymentHistory = <Map<String, dynamic>>[].obs;
  RxDouble totalPaidAmount = 0.0.obs;
  RxString subscriptionStatus = 'active'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPaymentHistory();
  }

  Future<void> fetchPaymentHistory({String? userId}) async {
    isLoading.value = true;
    try {
      var payments = await _firebaseService.getCollection('payments');
      if (payments.isEmpty) {
        payments = [
          {
            'id': 'pay_001',
            'amount': 150.0,
            'currency': 'EGP',
            'courseName': 'دورة Flutter الشاملة',
            'date': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
            'status': 'completed',
            'method': 'بطاقة إئتمان',
          },
          {
            'id': 'pay_002',
            'amount': 200.0,
            'currency': 'EGP',
            'courseName': 'مقدمة في علوم البيانات',
            'date': DateTime.now().subtract(const Duration(days: 15)).toIso8601String(),
            'status': 'completed',
            'method': 'فودافون كاش',
          },
        ];
      }

      if (userId != null && userId.isNotEmpty) {
        paymentHistory.assignAll(
          payments.where((p) => p['userId']?.toString() == userId).toList(),
        );
      } else {
        paymentHistory.assignAll(payments);
      }

      double total = 0.0;
      for (var p in paymentHistory) {
        if (p['amount'] != null) {
          total += (p['amount'] is num) ? (p['amount'] as num).toDouble() : 0.0;
        }
      }
      totalPaidAmount.value = total;
    } catch (e) {
      print("Error fetching payment history: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> processPayment({
    required double amount,
    required String studentId,
    required String courseName,
    required String paymentMethod,
  }) async {
    isLoading.value = true;
    try {
      await Future.delayed(const Duration(seconds: 1)); // Simulate Gateway processing
      final paymentData = {
        'userId': studentId,
        'amount': amount,
        'currency': 'EGP',
        'courseName': courseName,
        'date': DateTime.now().toIso8601String(),
        'status': 'completed',
        'method': paymentMethod,
      };

      await _firebaseService.addDocument('payments', paymentData);
      paymentHistory.add(paymentData);
      totalPaidAmount.value += amount;

      FlashHelper().successBar(message: "تمت عملية الدفع بنجاح! شكرًا لك.");
      return true;
    } catch (e) {
      FlashHelper().errorBar(message: "فشلت عملية الدفع: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleStudentPaymentStatus({
    required String studentId,
    required bool isPaid,
  }) async {
    try {
      await _firebaseService.updateDocument('students', studentId, {
        'isPaid': isPaid,
        'lastPaymentDate': DateTime.now().toIso8601String(),
      });
      FlashHelper().successBar(
        message: isPaid ? "تم تسديد الاشتراك بنجاح" : "تم إلغاء حالة السداد",
      );
    } catch (e) {
      FlashHelper().errorBar(message: "حدث خطأ أثناء تحديث حالة السداد: $e");
    }
  }

  void selectPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }
}
