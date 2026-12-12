import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Fills an empty database with one complete, consistent course so the app
/// never opens on empty screens.
///
/// It only writes into collections that are completely empty, so running it
/// again changes nothing and it can never overwrite her real content.
class SeedService {
  const SeedService._();

  static const String _demoCourseId = 'course_flutter_basics';

  static Future<void> seedIfEmpty() async {
    try {
      final db = FirebaseFirestore.instance;

      if ((await db.collection('categories').limit(1).get()).docs.isEmpty) {
        await _seedCategories(db);
      }
      if ((await db.collection('courses').limit(1).get()).docs.isEmpty) {
        await _seedCourse(db);
      }
      if ((await db.collection('chapters').limit(1).get()).docs.isEmpty) {
        await _seedChapters(db);
      }
      if ((await db.collection('videos').limit(1).get()).docs.isEmpty) {
        await _seedVideos(db);
      }
      if ((await db.collection('libraries').limit(1).get()).docs.isEmpty) {
        await _seedLibraries(db);
      }
    } catch (e) {
      // Seeding is a convenience; never block the app on it.
      debugPrint('SeedService: skipped ($e)');
    }
  }

  static Future<void> _seedCategories(FirebaseFirestore db) async {
    final batch = db.batch();
    for (final category in const [
      {'id': 1, 'name': 'برمجة وتطوير التطبيقات', 'title': 'برمجة وتطوير التطبيقات'},
      {'id': 2, 'name': 'علوم البيانات والذكاء الاصطناعي', 'title': 'علوم البيانات والذكاء الاصطناعي'},
      {'id': 3, 'name': 'التصميم وتجربة المستخدم', 'title': 'التصميم وتجربة المستخدم'},
    ]) {
      batch.set(db.collection('categories').doc('category_${category['id']}'), {
        ...category,
        'created_at': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  static Future<void> _seedCourse(FirebaseFirestore db) async {
    await db.collection('courses').doc(_demoCourseId).set({
      'id': 1,
      'name': 'دورة Flutter & Dart الشاملة',
      'title': 'دورة Flutter & Dart الشاملة',
      'description':
          'من أول سطر كود لحد نشر التطبيق: الواجهات، الحالة، Firebase، والاختبار.',
      'categoryId': 1,
      'celeb_id': 1,
      'teacher': 'معلم',
      'instructor': 'معلم',
      'studentsCount': 0,
      'lessonsCount': 3,
      'image': '',
      'price': 0,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> _seedChapters(FirebaseFirestore db) async {
    final batch = db.batch();
    final chapters = const [
      {'id': 1, 'title': 'البداية مع Dart', 'description': 'المتغيرات، الدوال، والكائنات.'},
      {'id': 2, 'title': 'بناء الواجهات', 'description': 'الودجات، التخطيط، والتنقل.'},
      {'id': 3, 'title': 'الربط بقاعدة البيانات', 'description': 'Firebase والقراءة والكتابة.'},
    ];
    for (final chapter in chapters) {
      batch.set(db.collection('chapters').doc('chapter_${chapter['id']}'), {
        ...chapter,
        'courseId': _demoCourseId,
        'programId': _demoCourseId,
        'celeb_id': 1,
        'library_id': 0,
        'created_at': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  static Future<void> _seedVideos(FirebaseFirestore db) async {
    final batch = db.batch();
    final videos = const [
      {'id': 1, 'title': 'مقدمة الدورة', 'description': 'نظرة على ما سنبنيه.', 'chapterId': 1},
      {'id': 2, 'title': 'أساسيات Dart', 'description': 'الأنواع والمتغيرات.', 'chapterId': 1},
      {'id': 3, 'title': 'أول واجهة', 'description': 'أول شاشة في التطبيق.', 'chapterId': 2},
      {'id': 4, 'title': 'قراءة البيانات', 'description': 'قراءة مجموعة من Firestore.', 'chapterId': 3},
    ];
    for (final video in videos) {
      batch.set(db.collection('videos').doc('video_${video['id']}'), {
        ...video,
        'courseId': _demoCourseId,
        'celeb_id': 1,
        'link': '',
        'created_at': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  static Future<void> _seedLibraries(FirebaseFirestore db) async {
    final batch = db.batch();
    final libraries = const [
      {'id': 1, 'title': 'ملفات الدورة', 'description': 'ملفات ومراجع الدورة.'},
      {'id': 2, 'title': 'مكتبة المراجع', 'description': 'مذكرات ومستندات مساعدة.'},
    ];
    for (final library in libraries) {
      batch.set(db.collection('libraries').doc('library_${library['id']}'), {
        ...library,
        'programId': _demoCourseId,
        'celeb_id': 1,
        'created_at': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
}
