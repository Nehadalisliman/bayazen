import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/Controllers/celeb/celeb_controller.dart';
import 'package:e_learning/Widgets/app_image.dart';
import 'package:e_learning/constants.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

// ─── Teacher → Student real-time chat screen ────────────────────────────────

class TeacherChatScreen extends StatefulWidget {
  final String studentId;
  final String studentName;
  final String? studentImage;

  const TeacherChatScreen({
    Key? key,
    required this.studentId,
    required this.studentName,
    this.studentImage,
  }) : super(key: key);

  @override
  State<TeacherChatScreen> createState() => _TeacherChatScreenState();
}

class _TeacherChatScreenState extends State<TeacherChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FirebaseService _fb = FirebaseService();

  String get myId =>
      _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';
  String get myName =>
      SharedPrefHelper.getPref('fullname') ?? 'المعلم';

  void _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    await _fb.sendMessage(
      senderId: myId,
      senderName: myName,
      senderType: 'teacher',
      receiverId: widget.studentId,
      receiverName: widget.studentName,
      text: text,
    );
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _fmt(dynamic ts) {
    if (ts == null) return '';
    if (ts is Timestamp) {
      final dt = ts.toDate().toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundImage: NetworkImage(
                widget.studentImage ??
                    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500',
              ),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.studentName,
                    style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.black87)),
                Text('طالب',
                    style: TextStyle(
                        fontSize: 9.5.sp,
                        fontFamily: 'Janna LT Regular',
                        color: Colors.green)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _fb.streamMessages(myId, widget.studentId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final msgs = snapshot.data ?? [];
                if (msgs.isEmpty) {
                  return Center(
                    child: Text('ابدأ المحادثة مع الطالب',
                        style: TextStyle(
                            fontFamily: 'Janna LT Regular',
                            fontSize: 13.sp,
                            color: Colors.grey.shade500)),
                  );
                }
                WidgetsBinding.instance
                    .addPostFrameCallback((_) => _scrollToBottom());
                return ListView.builder(
                  controller: _scroll,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                      horizontal: 16.w, vertical: 12.h),
                  itemCount: msgs.length,
                  itemBuilder: (context, index) {
                    final msg = msgs[index];
                    final isMe = msg['senderId'] == myId;
                    return Align(
                      alignment: isMe
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        margin: EdgeInsets.only(bottom: 10.h),
                        padding: EdgeInsets.symmetric(
                            horizontal: 14.w, vertical: 10.h),
                        constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context).size.width * 0.75),
                        decoration: BoxDecoration(
                          color: isMe ? primaryColor : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16.r),
                            topRight: Radius.circular(16.r),
                            bottomLeft: isMe
                                ? Radius.circular(4.r)
                                : Radius.circular(16.r),
                            bottomRight: isMe
                                ? Radius.circular(16.r)
                                : Radius.circular(4.r),
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6)
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: isMe
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.end,
                          children: [
                            Text(msg['text'] ?? '',
                                style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: 'Janna LT Regular',
                                    color: isMe
                                        ? Colors.white
                                        : Colors.black87)),
                            SizedBox(height: 3.h),
                            Text(_fmt(msg['timestamp']),
                                style: TextStyle(
                                    fontSize: 9.sp,
                                    color: isMe
                                        ? Colors.white.withOpacity(0.7)
                                        : Colors.grey.shade400)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          _inputBar(),
        ],
      ),
    );
  }

  Widget _inputBar() {
    return SafeArea(
      child: Container(
        color: Colors.white,
        padding:
            EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                    fontFamily: 'Janna LT Regular', fontSize: 13.sp),
                decoration: InputDecoration(
                  hintText: "اكتب رسالة للطالب...",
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

// ─── Conversations list for teacher ─────────────────────────────────────────

class CelebMessagesScreen extends StatefulWidget {
  const CelebMessagesScreen({Key? key}) : super(key: key);

  @override
  State<CelebMessagesScreen> createState() => _CelebMessagesScreenState();
}

class _CelebMessagesScreenState extends State<CelebMessagesScreen> {
  late CelebController celebController;
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  final FirebaseService _fb = FirebaseService();

  String get myId =>
      _fb.currentUser?.uid ?? SharedPrefHelper.getPref('email') ?? 'teacher';

  @override
  void initState() {
    super.initState();
    celebController = Get.isRegistered<CelebController>()
        ? Get.find<CelebController>()
        : Get.put(CelebController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "رسائل الطلاب",
          style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular',
              color: Colors.black87),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: EdgeInsets.all(14.w),
              child: TextField(
                controller: searchController,
                textDirection: TextDirection.rtl,
                onChanged: (q) => setState(() => searchQuery = q),
                decoration: InputDecoration(
                  hintText: "بحث في المحادثات...",
                  hintStyle: TextStyle(
                      fontFamily: 'Janna LT Regular',
                      fontSize: 12.sp,
                      color: Colors.grey.shade400),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: Colors.grey.shade400, size: 20.sp),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w, vertical: 10.h),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _fb.streamUserChats(myId),
                builder: (ctx, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  List<Map<String, dynamic>> chats = snap.data ?? [];
                  if (searchQuery.isNotEmpty) {
                    chats = chats.where((c) {
                      final names = c['participantNames'] as Map? ?? {};
                      final otherName = names.entries
                          .where((e) => e.key != myId)
                          .map((e) => e.value.toString())
                          .join();
                      return otherName
                          .toLowerCase()
                          .contains(searchQuery.toLowerCase());
                    }).toList();
                  }

                  if (chats.isEmpty) {
                    return _buildStudentsFallback();
                  }

                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                        horizontal: 14.w, vertical: 6.h),
                    itemCount: chats.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: Colors.grey.shade100),
                    itemBuilder: (context, i) {
                      final chat = chats[i];
                      final names =
                          chat['participantNames'] as Map? ?? {};
                      final otherEntry = names.entries
                          .where((e) => e.key != myId)
                          .toList();
                      final otherName = otherEntry.isNotEmpty
                          ? otherEntry.first.value.toString()
                          : 'طالب';
                      final otherId = otherEntry.isNotEmpty
                          ? otherEntry.first.key.toString()
                          : '';
                      final unread =
                          chat['unread_$myId'] ?? 0;
                      return _buildChatTile(
                        name: otherName,
                        otherId: otherId,
                        lastMessage:
                            chat['lastMessage']?.toString() ?? '',
                        unread: (unread is int) ? unread : 0,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTile({
    required String name,
    required String otherId,
    required String lastMessage,
    required int unread,
  }) {
    return ListTile(
      contentPadding:
          EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      leading: CircleAvatar(
        radius: 22.r,
        backgroundColor: primaryColor.withOpacity(0.12),
        child: Text(
          name.isNotEmpty ? name[0] : 'ط',
          style: TextStyle(
              fontSize: 16.sp,
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontFamily: 'Janna LT Regular'),
        ),
      ),
      title: Text(name,
          style: TextStyle(
              fontFamily: 'Janna LT Regular',
              fontSize: 13.sp,
              fontWeight:
                  unread > 0 ? FontWeight.bold : FontWeight.normal,
              color: Colors.black87)),
      subtitle: Text(
        lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontFamily: 'Janna LT Regular',
            fontSize: 11.sp,
            color: Colors.grey.shade500),
      ),
      trailing: unread > 0
          ? Container(
              padding: EdgeInsets.all(6.w),
              decoration: const BoxDecoration(
                  color: primaryColor, shape: BoxShape.circle),
              child: Text(
                unread.toString(),
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 9.sp,
                    fontWeight: FontWeight.bold),
              ),
            )
          : null,
      onTap: () {
        Get.to(() => TeacherChatScreen(
              studentId: otherId,
              studentName: name,
            ));
      },
    );
  }

  // Fallback: list students from Firestore when no chats exist yet
  Widget _buildStudentsFallback() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fb.getCollection('students'),
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final students = snap.data ?? [];
        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline_rounded,
                    size: 48.sp, color: Colors.grey.shade300),
                SizedBox(height: 10.h),
                Text("لا توجد محادثات بعد",
                    style: TextStyle(
                        fontFamily: 'Janna LT Regular',
                        fontSize: 13.sp,
                        color: Colors.grey.shade500)),
                SizedBox(height: 6.h),
                Text("ابدأ بمراسلة طلابك من قائمة الطلاب",
                    style: TextStyle(
                        fontFamily: 'Janna LT Regular',
                        fontSize: 11.sp,
                        color: Colors.grey.shade400)),
              ],
            ),
          );
        }
        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding:
              EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          itemCount: students.length,
          separatorBuilder: (_, __) =>
              Divider(height: 1, color: Colors.grey.shade100),
          itemBuilder: (context, i) {
            final s = students[i];
            final name =
                s['fullname'] ?? s['name'] ?? 'طالب';
            final sid = s['uid'] ?? s['id'] ?? s['email'] ?? '';
            return ListTile(
              leading: CircleAvatar(
                radius: 22.r,
                backgroundColor: primaryColor.withOpacity(0.12),
                child: Text(
                  name.toString().isNotEmpty ? name.toString()[0] : 'ط',
                  style: TextStyle(
                      fontSize: 16.sp,
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Janna LT Regular'),
                ),
              ),
              title: Text(name.toString(),
                  style: TextStyle(
                      fontFamily: 'Janna LT Regular',
                      fontSize: 13.sp,
                      color: Colors.black87)),
              subtitle: Text("ابدأ محادثة",
                  style: TextStyle(
                      fontFamily: 'Janna LT Regular',
                      fontSize: 11.sp,
                      color: Colors.grey.shade500)),
              onTap: () {
                Get.to(() => TeacherChatScreen(
                      studentId: sid.toString(),
                      studentName: name.toString(),
                    ));
              },
            );
          },
        );
      },
    );
  }
}
