import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/Widgets/custom_text_field.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../Widgets/custom_back_button.dart';

class StudentChatScreen extends StatefulWidget {
  final String teacherId;
  final String teacherName;
  final String? teacherImage;
  final String? teacherSpecialization;

  const StudentChatScreen({
    Key? key,
    this.teacherId = "teacher_01",
    this.teacherName = "د. أحمد الشريف",
    this.teacherImage,
    this.teacherSpecialization = "خبير تطوير وبرمجة التطبيقات",
  }) : super(key: key);

  @override
  State<StudentChatScreen> createState() => _StudentChatScreenState();
}

class _StudentChatScreenState extends State<StudentChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FirebaseService _fb = FirebaseService();
  final GlobalKey<FormFieldState> _fieldKey = GlobalKey();

  String get myId =>
      _fb.currentUser?.uid ??
      SharedPrefHelper.getPref('email') ??
      'student_anonymous';
  String get myName =>
      SharedPrefHelper.getPref('fullname') ?? 'طالب';

  void _send() async {
    final text = messageController.text.trim();
    if (text.isEmpty) return;
    messageController.clear();
    await _fb.sendMessage(
      senderId: myId,
      senderName: myName,
      senderType: 'student',
      receiverId: widget.teacherId,
      receiverName: widget.teacherName,
      text: text,
    );
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatTime(dynamic ts) {
    if (ts == null) return '';
    if (ts is Timestamp) {
      final dt = ts.toDate().toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    _fb.markMessagesRead(myId, widget.teacherId, myId);
  }

  @override
  void dispose() {
    messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundImage: NetworkImage(
                widget.teacherImage ??
                    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500',
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.teacherName,
                  style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.black87),
                ),
                Text(
                  widget.teacherSpecialization ?? '',
                  style: TextStyle(
                      fontSize: 9.5.sp,
                      fontFamily: 'Janna LT Regular',
                      color: Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _fb.streamMessages(myId, widget.teacherId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final msgs = snapshot.data ?? [];
                if (msgs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded,
                            size: 48.sp, color: Colors.grey.shade300),
                        SizedBox(height: 10.h),
                        Text("ابدأ محادثة مع معلمك!",
                            style: TextStyle(
                                fontFamily: 'Janna LT Regular',
                                fontSize: 13.sp,
                                color: Colors.grey.shade500)),
                      ],
                    ),
                  );
                }
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                return ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  itemCount: msgs.length,
                  itemBuilder: (context, index) {
                    final msg = msgs[index];
                    final bool isMe = msg['senderId'] == myId;
                    return _buildBubble(msg, isMe);
                  },
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildBubble(Map<String, dynamic> msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? primaryColor : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            topRight: Radius.circular(16.r),
            bottomLeft: isMe ? Radius.circular(4.r) : Radius.circular(16.r),
            bottomRight: isMe ? Radius.circular(16.r) : Radius.circular(4.r),
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              msg['text'] ?? '',
              style: TextStyle(
                  fontSize: 13.sp,
                  fontFamily: 'Janna LT Regular',
                  color: isMe ? Colors.white : Colors.black87),
            ),
            SizedBox(height: 4.h),
            Text(
              _formatTime(msg['timestamp']),
              style: TextStyle(
                  fontSize: 9.sp,
                  fontFamily: 'Janna LT Regular',
                  color: isMe
                      ? Colors.white.withOpacity(0.7)
                      : Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: messageController,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Janna LT Regular', fontSize: 13.sp),
                decoration: InputDecoration(
                  hintText: "اكتب رسالة...",
                  hintStyle: TextStyle(
                      fontFamily: 'Janna LT Regular',
                      fontSize: 12.sp,
                      color: Colors.grey.shade400),
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w, vertical: 10.h),
                  filled: true,
                  fillColor: const Color(0xFFF4F6F9),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24.r),
                      borderSide: BorderSide.none),
                ),
                onSubmitted: (_) => _send(),
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: _send,
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3))
                  ],
                ),
                child: Icon(Icons.send_rounded,
                    color: Colors.white, size: 18.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
