import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_learning/core/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FirebaseService extends GetxService {
  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  // Get current user safely
  User? get currentUser {
    try {
      return _auth?.currentUser;
    } catch (_) {
      return null;
    }
  }

  // Unified current user ID (uid -> email -> fallback)
  String getCurrentUserId({String fallback = 'guest_user'}) {
    final uid = currentUser?.uid;
    if (uid != null && uid.isNotEmpty) return uid;
    final prefUid = SharedPrefHelper.getPref('uid')?.toString();
    if (prefUid != null && prefUid.isNotEmpty) return prefUid;
    final email = SharedPrefHelper.getPref('email')?.toString();
    if (email != null && email.isNotEmpty) return email.toLowerCase();
    return fallback;
  }

  String getCurrentUserName({String fallback = 'مستخدم بيازين'}) {
    final name = SharedPrefHelper.getPref('fullname')?.toString();
    if (name != null && name.isNotEmpty) return name;
    final disp = currentUser?.displayName;
    if (disp != null && disp.isNotEmpty) return disp;
    return fallback;
  }

  static int _tsMillis(dynamic ts) {
    if (ts is Timestamp) return ts.millisecondsSinceEpoch;
    if (ts is String) return DateTime.tryParse(ts)?.millisecondsSinceEpoch ?? 0;
    return 0;
  }

  // Sign in with email and password safely
  Future<User?> signIn(String email, String password) async {
    try {
      if (_auth == null) return null;
      UserCredential credential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } catch (e) {
      try {
        if (_auth == null || _firestore == null) return null;
        UserCredential credential = await _auth!.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        String userType =
            (email.contains('teacher') || email.contains('celeb'))
                ? 'celeb'
                : 'student';
        String collection = userType == 'celeb' ? 'celebs' : 'students';
        Map<String, dynamic> userData = {
          'uid': credential.user!.uid,
          'email': email,
          'password': password,
          'type': userType,
          'fullname': userType == 'celeb'
              ? 'د. أحمد الشريف (معلم)'
              : 'أحمد محمد',
          'createdAt': FieldValue.serverTimestamp(),
        };
        await _firestore!
            .collection(collection)
            .doc(credential.user!.uid)
            .set(userData, SetOptions(merge: true));
        await _firestore!
            .collection('users')
            .doc(credential.user!.uid)
            .set(userData, SetOptions(merge: true));
        return credential.user;
      } catch (createErr) {
        debugPrint("Auto-create user error: $createErr");
      }
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth?.signOut();
    } catch (_) {}
  }

  // Firestore generic getter for collection safely
  Future<List<Map<String, dynamic>>> getCollection(
      String collectionName) async {
    try {
      if (_firestore == null) return [];
      QuerySnapshot snapshot =
          await _firestore!.collection(collectionName).get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      debugPrint("Error getting collection $collectionName: $e");
      return [];
    }
  }

  // Static stream for real-time collection updates
  static Stream<List<Map<String, dynamic>>> streamCollection(
      String collectionName) {
    try {
      final fs = FirebaseFirestore.instance;
      return fs.collection(collectionName).snapshots().map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList(),
      ).handleError((err) {
        debugPrint("Error in streamCollection $collectionName: $err");
        return <Map<String, dynamic>>[];
      });
    } catch (e) {
      debugPrint("Error streaming collection $collectionName: $e");
      return Stream.value(<Map<String, dynamic>>[]);
    }
  }

  // Static stream for real-time collection updates with filter
  static Stream<List<Map<String, dynamic>>> streamCollectionWhere(
      String collectionName, String field, dynamic value) {
    try {
      final fs = FirebaseFirestore.instance;
      return fs
          .collection(collectionName)
          .where(field, isEqualTo: value)
          .snapshots()
          .map(
        (snapshot) => snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList(),
      ).handleError((err) {
        debugPrint("Error in streamCollectionWhere $collectionName: $err");
        return <Map<String, dynamic>>[];
      });
    } catch (e) {
      debugPrint("Error streaming collection $collectionName: $e");
      return Stream.value(<Map<String, dynamic>>[]);
    }
  }

  // Firestore get single document safely
  Future<Map<String, dynamic>?> getDocument(
      String collectionName, String docId) async {
    try {
      if (_firestore == null) return null;
      DocumentSnapshot doc =
          await _firestore!.collection(collectionName).doc(docId).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      debugPrint("Error getting document $docId from $collectionName: $e");
      return null;
    }
  }

  // Firestore save/set document with specific ID safely
  Future<void> saveDocument(String collectionName, String docId,
      Map<String, dynamic> data) async {
    try {
      if (_firestore == null) return;
      await _firestore!.collection(collectionName).doc(docId).set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error saving document in $collectionName: $e");
    }
  }

  // Firestore add document with auto-generated ID safely
  Future<String?> addDocument(
      String collectionName, Map<String, dynamic> data) async {
    try {
      if (_firestore == null) return null;
      DocumentReference docRef = await _firestore!.collection(collectionName).add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      debugPrint("Error adding document to $collectionName: $e");
      return null;
    }
  }

  // Firestore update document safely
  Future<void> updateDocument(String collectionName, String docId,
      Map<String, dynamic> data) async {
    try {
      if (_firestore == null) return;
      await _firestore!.collection(collectionName).doc(docId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error updating document $docId in $collectionName: $e");
    }
  }

  // Firestore delete document safely
  Future<void> deleteDocument(
      String collectionName, String docId) async {
    try {
      if (_firestore == null) return;
      await _firestore!.collection(collectionName).doc(docId).delete();
    } catch (e) {
      debugPrint("Error deleting document $docId from $collectionName: $e");
    }
  }

  // Register / sign up with email, password, collection and extra data safely
  Future<User?> register(String email, String password, String collection,
      Map<String, dynamic> extraData) async {
    try {
      if (_auth == null || _firestore == null) return null;
      UserCredential credential =
          await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      Map<String, dynamic> userData = {
        'uid': credential.user!.uid,
        'email': email,
        'password': password,
        ...extraData,
        'createdAt': FieldValue.serverTimestamp(),
      };
      await _firestore!
          .collection(collection)
          .doc(credential.user!.uid)
          .set(userData, SetOptions(merge: true));
      await _firestore!
          .collection('users')
          .doc(credential.user!.uid)
          .set(userData, SetOptions(merge: true));
      return credential.user;
    } catch (e) {
      debugPrint("Error registering user: $e");
      Get.snackbar("خطأ في التسجيل", e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
      return null;
    }
  }

  // ─── MESSAGING ──────────────────────────────────────────────────────────────

  Future<void> sendMessage({
    required String senderId,
    required String senderName,
    required String senderType, // 'teacher' or 'student'
    required String receiverId,
    required String receiverName,
    required String text,
  }) async {
    try {
      if (_firestore == null) return;
      final ids = [senderId, receiverId]..sort();
      final roomId = ids.join('_');
      final msgData = {
        'senderId': senderId,
        'senderName': senderName,
        'senderType': senderType,
        'receiverId': receiverId,
        'receiverName': receiverName,
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
      };
      await _firestore!
          .collection('chats')
          .doc(roomId)
          .collection('messages')
          .add(msgData);
      await _firestore!.collection('chats').doc(roomId).set({
        'participants': ids,
        'participantNames': {senderId: senderName, receiverId: receiverName},
        'lastMessage': text,
        'lastSenderId': senderId,
        'lastTimestamp': FieldValue.serverTimestamp(),
        'unread_$receiverId': FieldValue.increment(1),
      }, SetOptions(merge: true));

      await sendNotification(
        toUserId: receiverId,
        title: 'رسالة جديدة من $senderName 💬',
        body: text,
        type: 'chat',
        data: {'senderId': senderId, 'senderName': senderName},
      );
    } catch (e) {
      debugPrint("Error sending message: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamMessages(
      String userId1, String userId2) {
    try {
      if (_firestore == null) return Stream.value([]);
      final ids = [userId1, userId2]..sort();
      final roomId = ids.join('_');
      return _firestore!
          .collection('chats')
          .doc(roomId)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .snapshots()
          .map((snap) => snap.docs.map((d) {
                final data = d.data();
                data['id'] = d.id;
                return data;
              }).toList());
    } catch (e) {
      debugPrint("Error streaming messages: $e");
      return Stream.value([]);
    }
  }

  Future<void> markMessagesRead(
      String userId1, String userId2, String currentUserId) async {
    try {
      if (_firestore == null) return;
      final ids = [userId1, userId2]..sort();
      final roomId = ids.join('_');
      await _firestore!.collection('chats').doc(roomId).update({
        'unread_$currentUserId': 0,
      });
    } catch (e) {
      debugPrint("Error marking messages read: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamUserChats(String userId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('chats')
          .where('participants', arrayContains: userId)
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['roomId'] = d.id;
              return data;
            }).toList();
            list.sort((a, b) =>
                FirebaseService._tsMillis(b['lastTimestamp']).compareTo(FirebaseService._tsMillis(a['lastTimestamp'])));
            return list;
          });
    } catch (e) {
      debugPrint("Error streaming user chats: $e");
      return Stream.value([]);
    }
  }

  // ─── NOTIFICATIONS ───────────────────────────────────────────────────────────

  Future<void> sendNotification({
    required String toUserId,
    required String title,
    required String body,
    required String type,
    Map<String, dynamic>? data,
  }) async {
    try {
      if (_firestore == null || toUserId.isEmpty) return;
      await _firestore!.collection('notifications').add({
        'toUserId': toUserId,
        'title': title,
        'body': body,
        'type': type,
        'data': data ?? {},
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error sending notification: $e");
    }
  }

  static Stream<List<Map<String, dynamic>>> streamNotifications(String userId) {
    try {
      final fs = FirebaseFirestore.instance;
      final email = SharedPrefHelper.getPref('email') ?? '';
      return fs
          .collection('notifications')
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).where((n) {
              final to = (n['toUserId'] ?? n['teacherId'] ?? n['userId'] ?? '').toString();
              if (to.isEmpty || to == 'all' || to == 'teacher' || to == 'all_teachers' || to == 'student' || to == 'all_students') {
                return true;
              }
              if (to == userId || (email.isNotEmpty && to == email)) {
                return true;
              }
              return false;
            }).toList();
            list.sort((a, b) =>
                FirebaseService._tsMillis(b['createdAt']).compareTo(FirebaseService._tsMillis(a['createdAt'])));
            return list;
          }).handleError((err) {
            debugPrint("Error streaming notifications: $err");
            return <Map<String, dynamic>>[];
          });
    } catch (e) {
      return Stream.value(<Map<String, dynamic>>[]);
    }
  }

  Future<void> markNotificationRead(String notifId) async {
    try {
      if (_firestore == null) return;
      await _firestore!
          .collection('notifications')
          .doc(notifId)
          .update({'isRead': true});
    } catch (e) {
      debugPrint("Error marking notification read: $e");
    }
  }

  // ─── ENROLLMENT ──────────────────────────────────────────────────────────────

  Future<bool> isStudentEnrolled(String studentId, String courseId) async {
    try {
      if (_firestore == null) return false;
      final snap = await _firestore!
          .collection('enrollments')
          .where('studentId', isEqualTo: studentId)
          .where('courseId', isEqualTo: courseId)
          .limit(1)
          .get();
      return snap.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<String?> enrollStudent({
    required String studentId,
    required String studentName,
    String? studentEmail,
    String? studentPhone,
    required String courseId,
    required String courseName,
    String? courseImage,
    required String teacherId,
    required String teacherName,
  }) async {
    try {
      if (_firestore == null) return null;
      // Avoid duplicate enrollment
      final existing = await _firestore!
          .collection('enrollments')
          .where('studentId', isEqualTo: studentId)
          .where('courseId', isEqualTo: courseId)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        return existing.docs.first.id;
      }

      final docRef = await _firestore!.collection('enrollments').add({
        'studentId': studentId,
        'studentName': studentName,
        'studentEmail': studentEmail ?? '',
        'studentPhone': studentPhone ?? '',
        'courseId': courseId,
        'courseName': courseName,
        'courseImage': courseImage ?? '',
        'teacherId': teacherId,
        'teacherName': teacherName,
        'progress': 0,
        'isPaid': true,
        'completedLessons': <String>[],
        'enrolledAt': FieldValue.serverTimestamp(),
      });

      // Notify teacher
      await sendNotification(
        toUserId: teacherId,
        title: 'اشتراك طالب جديد 🎉',
        body: '$studentName انضم إلى دورة "$courseName"',
        type: 'enrollment',
        data: {'courseId': courseId, 'studentId': studentId},
      );
      return docRef.id;
    } catch (e) {
      debugPrint("Error enrolling student: $e");
      return null;
    }
  }

  Stream<List<Map<String, dynamic>>> streamStudentEnrollments(
      String studentId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('enrollments')
          .where('studentId', isEqualTo: studentId)
          .snapshots()
          .map((snap) => snap.docs.map((d) {
                final data = d.data();
                data['id'] = d.id;
                return data;
              }).toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<List<Map<String, dynamic>>> getTeacherEnrollments(
      String teacherId) async {
    try {
      if (_firestore == null) return [];
      final snap = await _firestore!
          .collection('enrollments')
          .where('teacherId', isEqualTo: teacherId)
          .get();
      return snap.docs.map((d) {
        final data = d.data();
        data['id'] = d.id;
        return data;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getCourseEnrollments(
      String courseId, {String? courseTitle}) async {
    try {
      if (_firestore == null) return [];
      final all = await getCollection('enrollments');
      return all.where((e) {
        final cid = e['courseId']?.toString() ?? '';
        final cname = e['courseName']?.toString() ?? '';
        return cid == courseId ||
            (courseTitle != null && courseTitle.isNotEmpty && cname == courseTitle);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // ─── EXAM SUBMISSIONS & ASSIGNMENTS ──────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> streamCourseAssignments(String courseId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!.collection('assignments').snapshots().map((snap) {
        final list = snap.docs.map((d) {
          final data = d.data();
          data['id'] = d.id;
          return data;
        }).where((a) {
          final pId = a['programId']?.toString() ?? '';
          final cId = a['courseId']?.toString() ?? '';
          return pId == courseId || cId == courseId;
        }).toList();
        list.sort((a, b) =>
            _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
        return list;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<String?> submitExam({
    required String studentId,
    required String studentName,
    required String teacherId,
    required String examId,
    required String examTitle,
    required String courseId,
    required String solutionImage,
  }) async {
    try {
      if (_firestore == null) return null;
      final docId = await addDocument('exam_submissions', {
        'studentId': studentId,
        'studentName': studentName,
        'teacherId': teacherId,
        'examId': examId,
        'examTitle': examTitle,
        'courseId': courseId,
        'solutionImage': solutionImage,
        'status': 'pending_review',
        'grade': null,
        'teacherComment': null,
      });
      // Notify teacher
      await sendNotification(
        toUserId: teacherId,
        title: 'تم استلام إجابة امتحان 📝',
        body: '$studentName سلّم إجابة "$examTitle"',
        type: 'assignment',
        data: {'submissionId': docId, 'examId': examId},
      );
      return docId;
    } catch (e) {
      debugPrint("Error submitting exam: $e");
      return null;
    }
  }

  Future<void> gradeExamSubmission({
    required String submissionId,
    required String studentId,
    required String grade,
    required String comment,
    required String examTitle,
  }) async {
    try {
      if (_firestore == null) return;
      await updateDocument('exam_submissions', submissionId, {
        'grade': grade,
        'teacherComment': comment,
        'status': 'graded',
        'gradedAt': FieldValue.serverTimestamp(),
      });
      await sendNotification(
        toUserId: studentId,
        title: 'تم تصحيح امتحانك ✅',
        body: 'حصلت على درجة $grade في "$examTitle"',
        type: 'grade',
        data: {'submissionId': submissionId, 'grade': grade},
      );
    } catch (e) {
      debugPrint("Error grading submission: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamTeacherSubmissions(
      String teacherId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('exam_submissions')
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).where((s) {
              final tid = (s['teacherId'] ?? '').toString();
              return tid.isEmpty ||
                  tid == teacherId ||
                  teacherId == 'teacher' ||
                  teacherId == 'teacher_01';
            }).toList();
            list.sort((a, b) =>
                _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
            return list;
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  Stream<List<Map<String, dynamic>>> streamStudentSubmissions(
      String studentId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('exam_submissions')
          .where('studentId', isEqualTo: studentId)
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList();
            list.sort((a, b) =>
                _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
            return list;
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // ─── PROGRESS TRACKING ───────────────────────────────────────────────────────

  Future<void> updateLessonProgress({
    required String enrollmentId,
    required String lessonId,
    required String courseId,
    required String studentId,
    required int totalLessons,
    required List<String> completedLessons,
  }) async {
    try {
      if (_firestore == null) return;
      final progress =
          totalLessons > 0 ? (completedLessons.length / totalLessons * 100).round().clamp(0, 100) : 100;
      await _firestore!
          .collection('enrollments')
          .doc(enrollmentId)
          .update({
        'completedLessons': completedLessons,
        'progress': progress,
        'lastActivity': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("Error updating progress: $e");
    }
  }

  Future<void> markLessonCompletedByCourse({
    required String studentId,
    required String studentName,
    required String courseId,
    required String courseName,
    required String teacherId,
    required String teacherName,
    required String lessonTitle,
    int totalLessons = 5,
  }) async {
    try {
      if (_firestore == null) return;
      var snap = await _firestore!
          .collection('enrollments')
          .where('studentId', isEqualTo: studentId)
          .where('courseId', isEqualTo: courseId)
          .limit(1)
          .get();

      String enrollmentId;
      List<String> completed = [];
      if (snap.docs.isEmpty) {
        final newId = await enrollStudent(
          studentId: studentId,
          studentName: studentName,
          courseId: courseId,
          courseName: courseName,
          teacherId: teacherId,
          teacherName: teacherName,
        );
        if (newId == null) return;
        enrollmentId = newId;
      } else {
        enrollmentId = snap.docs.first.id;
        completed = List<String>.from(snap.docs.first.data()['completedLessons'] ?? []);
      }

      if (!completed.contains(lessonTitle)) {
        completed.add(lessonTitle);
      }

      final effectiveTotal = totalLessons < completed.length ? completed.length : totalLessons;
      await updateLessonProgress(
        enrollmentId: enrollmentId,
        lessonId: lessonTitle,
        courseId: courseId,
        studentId: studentId,
        totalLessons: effectiveTotal,
        completedLessons: completed,
      );

      // Award certificate if 100%
      if (completed.length >= effectiveTotal) {
        await generateCertificate(
          studentId: studentId,
          studentName: studentName,
          courseId: courseId,
          courseName: courseName,
          teacherName: teacherName,
        );
        await sendNotification(
          toUserId: studentId,
          title: 'مبروك! حصلت على شهادة إتمام 🎓',
          body: 'أتممت دورة "$courseName" بنجاح وحصلت على شهادة معتمدة.',
          type: 'grade',
          data: {'courseId': courseId},
        );
      }
    } catch (e) {
      debugPrint("Error marking lesson complete: $e");
    }
  }

  // ─── RATING (Course & Student) ───────────────────────────────────────────────

  Future<void> rateCourse({
    required String studentId,
    required String studentName,
    required String courseId,
    required double rating,
    required String review,
  }) async {
    try {
      if (_firestore == null) return;
      await _firestore!.collection('ratings').doc('${studentId}_$courseId').set({
        'studentId': studentId,
        'studentName': studentName,
        'courseId': courseId,
        'rating': rating,
        'review': review,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error rating course: $e");
    }
  }

  Future<double> getCourseAverageRating(String courseId) async {
    try {
      if (_firestore == null) return 0;
      final snap = await _firestore!
          .collection('ratings')
          .where('courseId', isEqualTo: courseId)
          .get();
      if (snap.docs.isEmpty) return 0;
      double total = 0;
      for (var doc in snap.docs) {
        total += (doc.data()['rating'] ?? 0).toDouble();
      }
      return total / snap.docs.length;
    } catch (e) {
      return 0;
    }
  }

  Stream<List<Map<String, dynamic>>> streamCourseRatings(String courseId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('ratings')
          .where('courseId', isEqualTo: courseId)
          .snapshots()
          .map((snap) => snap.docs.map((d) {
                final data = d.data();
                data['id'] = d.id;
                return data;
              }).toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<void> sendStudentRating({
    required String studentId,
    required String studentName,
    required String teacherId,
    required String teacherName,
    required String courseTitle,
    required double rating,
    required String comment,
  }) async {
    try {
      if (_firestore == null) return;
      await addDocument('student_ratings', {
        'studentId': studentId,
        'studentName': studentName,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'courseTitle': courseTitle,
        'rating': rating,
        'comment': comment,
      });
      await sendNotification(
        toUserId: studentId,
        title: 'تقدير جديد من $teacherName ⭐',
        body: 'حصلت على تقييم ${rating.toStringAsFixed(1)} في "$courseTitle": $comment',
        type: 'rating',
        data: {'courseTitle': courseTitle, 'rating': rating},
      );
    } catch (e) {
      debugPrint("Error sending student rating: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamStudentRatings(String studentId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('student_ratings')
          .where('studentId', isEqualTo: studentId)
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList();
            list.sort((a, b) =>
                _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
            return list;
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // ─── QUIZZES & MCQS ─────────────────────────────────────────────────────────

  Future<String?> createQuiz({
    required String courseId,
    String? courseTitle,
    required String teacherId,
    required String quizTitle,
    required String quizDescription,
    required int durationMinutes,
    required List<Map<String, dynamic>> questions,
  }) async {
    try {
      if (_firestore == null) return null;
      final docId = await addDocument('quizzes', {
        'courseId': courseId,
        'courseTitle': courseTitle ?? '',
        'teacherId': teacherId,
        'title': quizTitle,
        'description': quizDescription,
        'durationMinutes': durationMinutes,
        'questions': questions,
        'questionsCount': questions.length,
      });

      // Notify enrolled students
      final enrollments = await _firestore!
          .collection('enrollments')
          .where('courseId', isEqualTo: courseId)
          .get();
      for (var doc in enrollments.docs) {
        final sid = doc.data()['studentId'];
        if (sid != null) {
          await sendNotification(
            toUserId: sid,
            title: 'اختبار تفاعلي جديد 📝',
            body: 'تم إضافة اختبار "$quizTitle" (${questions.length} أسئلة)',
            type: 'assignment',
            data: {'quizId': docId, 'courseId': courseId},
          );
        }
      }
      return docId;
    } catch (e) {
      debugPrint("Error creating quiz: $e");
      return null;
    }
  }

  Stream<List<Map<String, dynamic>>> streamCourseQuizzes(String courseId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('quizzes')
          .where('courseId', isEqualTo: courseId)
          .snapshots()
          .map((snap) => snap.docs.map((d) {
                final data = d.data();
                data['id'] = d.id;
                return data;
              }).toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  Future<void> saveQuizResult({
    required String studentId,
    required String studentName,
    required String quizId,
    required String quizTitle,
    required String courseId,
    required int score,
    required int totalScore,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    try {
      if (_firestore == null) return;
      await _firestore!
          .collection('quiz_results')
          .doc('${studentId}_$quizId')
          .set({
        'studentId': studentId,
        'studentName': studentName,
        'quizId': quizId,
        'quizTitle': quizTitle,
        'courseId': courseId,
        'score': score,
        'totalScore': totalScore,
        'correctAnswers': correctAnswers,
        'totalQuestions': totalQuestions,
        'percentage': totalScore > 0 ? (score / totalScore * 100).round() : 0,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error saving quiz result: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamStudentQuizResults(
      String studentId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('quiz_results')
          .where('studentId', isEqualTo: studentId)
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList();
            list.sort((a, b) =>
                _tsMillis(b['completedAt']).compareTo(_tsMillis(a['completedAt'])));
            return list;
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // ─── ANNOUNCEMENTS ──────────────────────────────────────────────────────────

  Future<void> publishAnnouncement({
    required String teacherId,
    required String teacherName,
    required String courseId,
    required String courseName,
    required String title,
    required String content,
  }) async {
    try {
      if (_firestore == null) return;
      final docId = await addDocument('announcements', {
        'teacherId': teacherId,
        'teacherName': teacherName,
        'courseId': courseId,
        'courseName': courseName,
        'title': title,
        'content': content,
      });
      final enrollments = await _firestore!
          .collection('enrollments')
          .where('courseId', isEqualTo: courseId)
          .get();
      for (var doc in enrollments.docs) {
        final studentId = doc.data()['studentId'];
        if (studentId != null) {
          await sendNotification(
            toUserId: studentId,
            title: 'إعلان جديد في دورة "$courseName" 📢',
            body: title,
            type: 'announcement',
            data: {'announcementId': docId, 'courseId': courseId},
          );
        }
      }
    } catch (e) {
      debugPrint("Error publishing announcement: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamCourseAnnouncements(String courseId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('announcements')
          .where('courseId', isEqualTo: courseId)
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList();
            list.sort((a, b) =>
                _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
            return list;
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // ─── CERTIFICATES ───────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> generateCertificate({
    required String studentId,
    required String studentName,
    required String courseId,
    required String courseName,
    required String teacherName,
  }) async {
    try {
      if (_firestore == null) return null;
      final docId = '${studentId}_$courseId';
      final certData = {
        'certificateId': 'CERT-${DateTime.now().millisecondsSinceEpoch}',
        'studentId': studentId,
        'studentName': studentName,
        'courseId': courseId,
        'courseName': courseName,
        'teacherName': teacherName,
        'issuedAt': FieldValue.serverTimestamp(),
      };
      await _firestore!
          .collection('certificates')
          .doc(docId)
          .set(certData, SetOptions(merge: true));
      return certData;
    } catch (e) {
      debugPrint("Error generating certificate: $e");
      return null;
    }
  }

  Stream<List<Map<String, dynamic>>> streamStudentCertificates(String studentId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('certificates')
          .where('studentId', isEqualTo: studentId)
          .snapshots()
          .map((snap) => snap.docs.map((d) {
                final data = d.data();
                data['id'] = d.id;
                return data;
              }).toList());
    } catch (e) {
      return Stream.value([]);
    }
  }

  // ─── LESSON DISCUSSIONS ─────────────────────────────────────────────────────

  Future<void> addLessonQuestion({
    required String lessonId,
    required String studentId,
    required String studentName,
    required String question,
    String? teacherId,
  }) async {
    try {
      if (_firestore == null) return;
      await addDocument('lesson_discussions', {
        'lessonId': lessonId,
        'studentId': studentId,
        'studentName': studentName,
        'question': question,
        'answers': <Map<String, dynamic>>[],
        'likes': 0,
      });
      if (teacherId != null && teacherId.isNotEmpty) {
        await sendNotification(
          toUserId: teacherId,
          title: 'سؤال جديد في الدرس ❓',
          body: '$studentName: $question',
          type: 'question',
          data: {'lessonId': lessonId},
        );
      }
    } catch (e) {
      debugPrint("Error adding lesson question: $e");
    }
  }

  Future<void> replyToLessonQuestion({
    required String questionDocId,
    required String responderName,
    required String responderRole,
    required String replyText,
    String? studentId,
  }) async {
    try {
      if (_firestore == null) return;
      await _firestore!.collection('lesson_discussions').doc(questionDocId).update({
        'answers': FieldValue.arrayUnion([
          {
            'responderName': responderName,
            'responderRole': responderRole,
            'text': replyText,
            'timestamp': DateTime.now().toIso8601String(),
          }
        ]),
      });
      if (studentId != null && studentId.isNotEmpty) {
        await sendNotification(
          toUserId: studentId,
          title: 'تم الرد على سؤالك 💬',
          body: '$responderName: $replyText',
          type: 'question',
        );
      }
    } catch (e) {
      debugPrint("Error replying to question: $e");
    }
  }

  Stream<List<Map<String, dynamic>>> streamLessonDiscussions(String lessonId) {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!
          .collection('lesson_discussions')
          .where('lessonId', isEqualTo: lessonId)
          .snapshots()
          .map((snap) {
            final list = snap.docs.map((d) {
              final data = d.data();
              data['id'] = d.id;
              return data;
            }).toList();
            list.sort((a, b) =>
                _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
            return list;
          });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // ─── LIVE SESSIONS ──────────────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> streamLiveSessions() {
    try {
      if (_firestore == null) return Stream.value([]);
      return _firestore!.collection('live_sessions').snapshots().map((snap) {
        final list = snap.docs.map((d) {
          final data = d.data();
          data['id'] = d.id;
          return data;
        }).toList();
        list.sort((a, b) =>
            _tsMillis(b['createdAt']).compareTo(_tsMillis(a['createdAt'])));
        return list;
      });
    } catch (e) {
      return Stream.value([]);
    }
  }

  // Initialize all required collections in Firestore safely
  Future<void> initializeCollections() async {
    try {
      if (_firestore == null) return;

      var celebsQuery =
          await _firestore!.collection('celebs').limit(1).get();
      if (celebsQuery.docs.isEmpty) {
        List<Map<String, dynamic>> initialCelebs = [
          {
            'id': 1,
            'name': 'د. أحمد الشريف',
            'fullname': 'د. أحمد الشريف',
            'email': 'teacher@gmail.com',
            'password': '123456',
            'phone': '01099887766',
            'type': 'celeb',
            'specialization': 'هندسة البرمجيات وعلوم الحاسب',
            'occupation': 'خبير البرمجة وتطوير الويب',
            'bio':
                'أستاذ علوم الحاسب وتطوير البرمجيات بخبرة أكثر من 10 سنوات.',
            'image':
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=500',
            'createdAt': FieldValue.serverTimestamp(),
          },
          {
            'id': 2,
            'name': 'م. ساره علي',
            'fullname': 'م. ساره علي',
            'email': 'sara@gmail.com',
            'password': '123456',
            'phone': '01011223344',
            'type': 'celeb',
            'specialization': 'تصميم وتجربة المستخدم',
            'occupation': 'مهندسة واجهات المستخدم UI/UX',
            'bio':
                'متخصصة في تصميم التجارب الرقمية وتطبيقات الموبايل الحديثة.',
            'image':
                'https://images.unsplash.com/photo-1517841905240-472988babdf9?q=80&w=500',
            'createdAt': FieldValue.serverTimestamp(),
          },
        ];
        for (var celeb in initialCelebs) {
          await _firestore!.collection('celebs').add(celeb);
          await _firestore!.collection('users').add(celeb);
        }
      }

      var studentsQuery =
          await _firestore!.collection('students').limit(1).get();
      if (studentsQuery.docs.isEmpty) {
        List<Map<String, dynamic>> initialStudents = [
          {
            'id': 1,
            'fullname': 'أحمد محمد',
            'email': 'student@gmail.com',
            'password': '123456',
            'phone': '01021426699',
            'type': 'student',
            'occupation': 'طالب علم وتكنولوجيا',
            'bio':
                'مهتم بالتعلم وتطوير المهارات البرمجية وتصميم التطبيقات.',
            'image':
                'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?q=80&w=500',
            'createdAt': FieldValue.serverTimestamp(),
          },
        ];
        for (var student in initialStudents) {
          await _firestore!.collection('students').add(student);
          await _firestore!.collection('users').add(student);
        }
      }

      var coursesQuery =
          await _firestore!.collection('courses').limit(1).get();
      if (coursesQuery.docs.isEmpty) {
        List<Map<String, dynamic>> initialCourses = [
          {
            'id': 1,
            'name': 'أساسيات البرمجة بلغة جافا',
            'title': 'أساسيات البرمجة بلغة جافا',
            'category': 'برمجة',
            'description':
                'تعلم أساسيات البرمجة وكتابة الكود باحترافية من الصفر حتى الاحتراف.',
            'image':
                'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?q=80&w=500',
            'instructor': 'د. أحمد الشريف',
            'teacherEmail': 'teacher@gmail.com',
            'teacherId': 'teacher@gmail.com',
            'studentsCount': 0,
            'price': 'مجاني',
            'level': 'مبتدئ إلى الاحتراف',
            'createdAt': FieldValue.serverTimestamp(),
          },
          {
            'id': 2,
            'name': 'تطوير تطبيقات الموبايل بـ Flutter',
            'title': 'تطوير تطبيقات الموبايل بـ Flutter',
            'category': 'تطوير الموبايل',
            'description':
                'دورة شاملة لبناء تطبيقات أندرويد وآي ويو إس باستخدام فلاتر ولغة دارت.',
            'image':
                'https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?q=80&w=500',
            'instructor': 'د. أحمد الشريف',
            'teacherEmail': 'teacher@gmail.com',
            'teacherId': 'teacher@gmail.com',
            'studentsCount': 0,
            'price': 'مجاني',
            'level': 'متوسط',
            'createdAt': FieldValue.serverTimestamp(),
          },
        ];
        for (var course in initialCourses) {
          await _firestore!.collection('courses').add(course);
        }
      }
    } catch (e) {
      debugPrint("Error initializing collections: $e");
    }
  }
}
