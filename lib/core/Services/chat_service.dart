import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:get/get.dart';

/// Wraps FirebaseService chat helpers and exposes reactive state.
class ChatService extends GetxService {
  final _fb = FirebaseService();

  RxList<Map<String, dynamic>> messages =
      <Map<String, dynamic>>[].obs;
  RxBool isSending = false.obs;

  String? _currentRoomUserId1;
  String? _currentRoomUserId2;

  void listenToRoom(String uid1, String uid2) {
    _currentRoomUserId1 = uid1;
    _currentRoomUserId2 = uid2;
    _fb.streamMessages(uid1, uid2).listen((msgs) {
      messages.assignAll(msgs);
    });
  }

  Future<void> sendMessage({
    required String senderId,
    required String senderName,
    required String senderType,
    required String receiverId,
    required String receiverName,
    required String text,
  }) async {
    isSending.value = true;
    await _fb.sendMessage(
      senderId: senderId,
      senderName: senderName,
      senderType: senderType,
      receiverId: receiverId,
      receiverName: receiverName,
      text: text,
    );
    isSending.value = false;
  }

  Future<void> markRead(String uid1, String uid2, String me) =>
      _fb.markMessagesRead(uid1, uid2, me);
}
