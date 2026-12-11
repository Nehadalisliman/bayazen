import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StudentQuizScreen extends StatefulWidget {
  final String quizTitle;
  final String courseId;
  final List<Map<String, dynamic>>? questions;

  const StudentQuizScreen({
    Key? key,
    required this.quizTitle,
    required this.courseId,
    this.questions,
  }) : super(key: key);

  @override
  State<StudentQuizScreen> createState() => _StudentQuizScreenState();
}

class _StudentQuizScreenState extends State<StudentQuizScreen> {
  final FirebaseService _fb = FirebaseService();
  int currentQuestionIndex = 0;
  int? selectedAnswerIndex;
  int score = 0;
  bool isFinished = false;
  List<int?> userAnswers = [];

  late List<Map<String, dynamic>> quizQuestions;

  @override
  void initState() {
    super.initState();
    quizQuestions = widget.questions ?? [
      {
        'question': 'ما هي اللغة الأساسية المستخدمة في تطوير تطبيقات Flutter؟',
        'options': ['Java', 'Dart', 'Kotlin', 'Swift'],
        'correctIndex': 1,
        'explanation': 'تستخدم فلاتر لغة Dart كمحرك أساسي لبناء التطبيقات عالية الأداء.'
      },
      {
        'question': 'ما هو العنصر الرئيسي الوظيفي لتصميم الواجهات في Flutter؟',
        'options': ['Widget', 'Activity', 'ViewController', 'Component'],
        'correctIndex': 0,
        'explanation': 'في فلاتر Everything is a Widget.'
      },
      {
        'question': 'أي نوع من الـ Widgets يُستخدم للحالات غير المتغيرة؟',
        'options': ['StatefulWidget', 'StatelessWidget', 'InheritedWidget', 'Provider'],
        'correctIndex': 1,
        'explanation': 'StatelessWidget لا يعيد بناء نفسه مع تغيير الحالة الداخلية.'
      },
    ];
    userAnswers = List<int?>.filled(quizQuestions.length, null);
  }

  void _nextQuestion() {
    if (selectedAnswerIndex == null) {
      Get.snackbar("تنبيه", "يرجى اختيار إجابة أولاً", backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    userAnswers[currentQuestionIndex] = selectedAnswerIndex;
    if (selectedAnswerIndex == quizQuestions[currentQuestionIndex]['correctIndex']) {
      score += 10;
    }

    if (currentQuestionIndex < quizQuestions.length - 1) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswerIndex = userAnswers[currentQuestionIndex];
      });
    } else {
      _finishQuiz();
    }
  }

  void _finishQuiz() async {
    setState(() => isFinished = true);
    final myId = _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'student';
    final myName = SharedPrefHelper.getPref('fullname') ?? 'طالب';
    final totalPossibleScore = quizQuestions.length * 10;

    await _fb.saveQuizResult(
      studentId: myId,
      studentName: myName,
      quizId: widget.quizTitle,
      quizTitle: widget.quizTitle,
      courseId: widget.courseId,
      score: score,
      totalScore: totalPossibleScore,
      correctAnswers: (score / 10).round(),
      totalQuestions: quizQuestions.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          widget.quizTitle,
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
        ),
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
      ),
      body: isFinished ? _buildResultsView() : _buildQuizView(),
    );
  }

  Widget _buildQuizView() {
    final q = quizQuestions[currentQuestionIndex];
    final options = List<String>.from(q['options']);

    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "السؤال ${currentQuestionIndex + 1} من ${quizQuestions.length}",
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10.r)),
                child: Text(
                  "${((currentQuestionIndex + 1) / quizQuestions.length * 100).round()}%",
                  style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: primaryColor),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: (currentQuestionIndex + 1) / quizQuestions.length,
              minHeight: 6.h,
              color: primaryColor,
              backgroundColor: Colors.grey.shade200,
            ),
          ),
          SizedBox(height: 24.h),

          // Question card
          Container(
            padding: EdgeInsets.all(18.w),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Text(
              q['question'],
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87, height: 1.5),
            ),
          ),
          SizedBox(height: 20.h),

          // Options list
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, idx) {
                final isSelected = selectedAnswerIndex == idx;
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor.withOpacity(0.08) : Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: isSelected ? primaryColor : Colors.grey.shade300, width: isSelected ? 2 : 1),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                    onTap: () {
                      setState(() => selectedAnswerIndex = idx);
                    },
                    leading: CircleAvatar(
                      radius: 14.r,
                      backgroundColor: isSelected ? primaryColor : Colors.grey.shade200,
                      child: Text(
                        String.fromCharCode(65 + idx),
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade700),
                      ),
                    ),
                    title: Text(
                      options[idx],
                      style: TextStyle(fontSize: 13.sp, fontFamily: 'Janna LT Regular', color: isSelected ? primaryColor : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                    ),
                  ),
                );
              },
            ),
          ),

          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                padding: EdgeInsets.symmetric(vertical: 14.h),
              ),
              onPressed: _nextQuestion,
              child: Text(
                currentQuestionIndex == quizQuestions.length - 1 ? "إنهاء الاختبار وعرض النتيجة" : "السؤال التالي ➔",
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsView() {
    final totalPossible = quizQuestions.length * 10;
    final percentage = (score / totalPossible * 100).round();
    final isPassed = percentage >= 60;

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(24.w),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(
              children: [
                Icon(
                  isPassed ? Icons.emoji_events_rounded : Icons.sentiment_dissatisfied_rounded,
                  size: 64.sp,
                  color: isPassed ? Colors.amber : Colors.redAccent,
                ),
                SizedBox(height: 12.h),
                Text(
                  isPassed ? "مبروك! لقد اجتزت الاختبار 🎉" : "حاول مرة أخرى 📝",
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87),
                ),
                SizedBox(height: 6.h),
                Text(
                  "حصلت على $score من $totalPossible درجة ($percentage%)",
                  style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600),
                ),
                SizedBox(height: 20.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                  ),
                  onPressed: () => Get.back(),
                  child: Text("العودة للدرس", style: TextStyle(fontSize: 12.sp, fontFamily: 'Janna LT Regular', color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),

          // Answers review
          Align(
            alignment: Alignment.centerRight,
            child: Text("مراجعة الإجابات والتفسيرات:", style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular', color: Colors.black87)),
          ),
          SizedBox(height: 10.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quizQuestions.length,
            itemBuilder: (context, i) {
              final q = quizQuestions[i];
              final userAns = userAnswers[i];
              final correctAns = q['correctIndex'];
              final isCorrect = userAns == correctAns;

              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: isCorrect ? Colors.green.shade300 : Colors.red.shade300, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded, color: isCorrect ? Colors.green : Colors.red, size: 20.sp),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text("${i + 1}. ${q['question']}", style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, fontFamily: 'Janna LT Regular')),
                        ),
                      ],
                    ),
                    if (q['explanation'] != null) ...[
                      SizedBox(height: 6.h),
                      Text("تفسير: ${q['explanation']}", style: TextStyle(fontSize: 11.sp, fontFamily: 'Janna LT Regular', color: Colors.grey.shade600)),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
