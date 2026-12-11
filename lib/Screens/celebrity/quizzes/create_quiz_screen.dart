import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class CreateQuizScreen extends StatefulWidget {
  final String courseId;
  const CreateQuizScreen({Key? key, this.courseId = "1"}) : super(key: key);

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _durationController = TextEditingController(text: "15");
  final FirebaseService _fb = FirebaseService();

  final List<Map<String, dynamic>> _questions = [];

  void _addQuestionDialog() {
    final qCtrl = TextEditingController();
    final opt1 = TextEditingController();
    final opt2 = TextEditingController();
    final opt3 = TextEditingController();
    final opt4 = TextEditingController();
    final expCtrl = TextEditingController();
    int correctIdx = 0;

    Get.dialog(
      StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          title: Text("إضافة سؤال خيارات متعددة MCQ", style: TextStyle(fontFamily: 'Janna LT Regular', fontSize: 14.sp, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qCtrl,
                  decoration: const InputDecoration(labelText: "السؤال", hintText: "اكتب نص السؤال هنا"),
                ),
                SizedBox(height: 8.h),
                TextField(controller: opt1, decoration: const InputDecoration(labelText: "الخيار أ")),
                TextField(controller: opt2, decoration: const InputDecoration(labelText: "الخيار ب")),
                TextField(controller: opt3, decoration: const InputDecoration(labelText: "الخيار ج")),
                TextField(controller: opt4, decoration: const InputDecoration(labelText: "الخيار د")),
                SizedBox(height: 12.h),
                DropdownButtonFormField<int>(
                  value: correctIdx,
                  decoration: const InputDecoration(labelText: "الإجابة الصحيحة"),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text("الخيار أ")),
                    DropdownMenuItem(value: 1, child: Text("الخيار ب")),
                    DropdownMenuItem(value: 2, child: Text("الخيار ج")),
                    DropdownMenuItem(value: 3, child: Text("الخيار د")),
                  ],
                  onChanged: (val) => setDialogState(() => correctIdx = val ?? 0),
                ),
                SizedBox(height: 8.h),
                TextField(controller: expCtrl, decoration: const InputDecoration(labelText: "تفسير/شرح الإجابة (اختياري)")),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text("إلغاء")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
              onPressed: () {
                if (qCtrl.text.trim().isEmpty || opt1.text.trim().isEmpty || opt2.text.trim().isEmpty) {
                  Get.snackbar("تنبيه", "يرجى ملء السؤال وعلى الأقل الخيار الأول والثاني", backgroundColor: Colors.orange, colorText: Colors.white);
                  return;
                }
                setState(() {
                  _questions.add({
                    'question': qCtrl.text.trim(),
                    'options': [opt1.text.trim(), opt2.text.trim(), opt3.text.trim(), opt4.text.trim()],
                    'correctIndex': correctIdx,
                    'explanation': expCtrl.text.trim(),
                  });
                });
                Get.back();
              },
              child: const Text("إضافة", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _saveQuiz() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      Get.snackbar("تنبيه", "يرجى إدخال عنوان الاختبار", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }
    if (_questions.isEmpty) {
      Get.snackbar("تنبيه", "يرجى إضافة سؤال واحد على الأقل", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    final myId = _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';
    await _fb.createQuiz(
      courseId: widget.courseId,
      teacherId: myId,
      quizTitle: title,
      quizDescription: _descController.text.trim(),
      durationMinutes: int.tryParse(_durationController.text) ?? 15,
      questions: _questions,
    );

    Get.snackbar("نجاح ✅", "تم حفظ وتفعيل الاختبار التفاعلي للطلاب", backgroundColor: Colors.green, colorText: Colors.white);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text("منشئ الاختبارات التفاعلية (MCQs)", style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
        leading: Padding(padding: EdgeInsets.symmetric(horizontal: 8.w), child: const CustomBackButton()),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18.r), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)]),
              child: Column(
                children: [
                  TextField(controller: _titleController, decoration: const InputDecoration(labelText: "عنوان الاختبار (مثال: اختبار الفحص السريع 1)")),
                  SizedBox(height: 10.h),
                  TextField(controller: _descController, decoration: const InputDecoration(labelText: "وصف الاختبار")),
                  SizedBox(height: 10.h),
                  TextField(controller: _durationController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "المدة الزمنية (بالدقائق)")),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("الأسئلة المُضافة (${_questions.length}):", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r))),
                  onPressed: _addQuestionDialog,
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  label: Text("إضافة سؤال", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.white)),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _questions.length,
              itemBuilder: (context, i) {
                final q = _questions[i];
                return Container(
                  margin: EdgeInsets.only(bottom: 10.h),
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r)),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 12.r, backgroundColor: primaryColor.withOpacity(0.1), child: Text("${i + 1}", style: TextStyle(fontSize: 10.sp, color: primaryColor, fontWeight: FontWeight.bold))),
                      SizedBox(width: 10.w),
                      Expanded(child: Text(q['question'], style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', fontWeight: FontWeight.bold))),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 18), onPressed: () => setState(() => _questions.removeAt(i))),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor, padding: EdgeInsets.symmetric(vertical: 14.h), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r))),
                onPressed: _saveQuiz,
                child: Text("حفظ ونشر الاختبار للطلاب 🚀", style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
