import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Serves the shapes the screens already expect, but reads them from
/// Firestore instead of the retired elbyazin.com API.
///
/// Each endpoint maps to one collection. Lists come back whole with
/// `Last: true`, because Firestore has no page cursor here; ids are converted
/// to ints because the app's models expect int ids while Firestore doc ids are
/// strings.
class FirestoreApi {
  const FirestoreApi._();

  static FirebaseFirestore? get _db {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  static int _asInt(dynamic value, {String? fallbackSeed}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    return (fallbackSeed ?? '').hashCode.abs();
  }

  static Map<String, dynamic> _normalize(Map<String, dynamic> raw, String docId) {
    final map = Map<String, dynamic>.from(raw);
    map['id'] = _asInt(map['id'], fallbackSeed: docId);
    map['docId'] = docId;
    map['title'] = map['title'] ?? map['name'] ?? '';
    map['name'] = map['name'] ?? map['title'] ?? '';
    return map;
  }

  static Future<List<Map<String, dynamic>>> _collection(
    String name, {
    Map<String, dynamic> filters = const {},
    String? orderBy,
  }) async {
    final db = _db;
    if (db == null) {
      throw StateError('Firestore is not available on this platform');
    }
    Query query = db.collection(name);
    filters.forEach((key, value) {
      if (value == null) return;
      query = query.where(key, isEqualTo: value);
    });
    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => _normalize(Map<String, dynamic>.from(doc.data() as Map), doc.id))
        .toList();
  }

  static Map<String, dynamic> _list(List<Map<String, dynamic>> items) => {
        'Last': true,
        'data': items,
      };

  /// Same contract as the old GET endpoints: a 200 with the keys the screens
  /// already read. A failure throws, so the caller can fall back or show an
  /// error instead of an empty list.
  static Future<Response> get(String endpoint, Map<String, dynamic> params) async {
    final Response<dynamic> ok;
    switch (endpoint) {
      case 'courses':
      case 'browse/courses':
        final items = await _collection('courses', filters: {
          if (params['categoryId'] != null) 'categoryId': params['categoryId'],
          if (params['programId'] != null) 'programId': params['programId'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'categories': items, 'courses': items},
        );
        break;
      case 'categories':
        final items = await _collection('categories');
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'categories': items},
        );
        break;
      case 'chapters':
      case 'browse/chapters':
        final items = await _collection('chapters', filters: {
          if (params['courseId'] != null) 'courseId': params['courseId'],
          if (params['programId'] != null) 'programId': params['programId'],
          if (params['libraryId'] != null) 'libraryId': params['libraryId'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'chapters': items},
        );
        break;
      case 'video/chapter-videos':
      case 'browse/videos':
        final items = await _collection('videos', filters: {
          if (params['chapterId'] != null) 'chapterId': params['chapterId'],
          if (params['celebId'] != null) 'celebId': params['celebId'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'videos': items},
        );
        break;
      case 'libraries':
        final items = await _collection('libraries', filters: {
          if (params['programId'] != null) 'programId': params['programId'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'libraries': items, 'categories': items},
        );
        break;
      case 'browse/stories':
        final items = await _collection('stories', filters: {
          if (params['celebId'] != null) 'celebId': params['celebId'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'stories': items},
        );
        break;
      case 'comments':
        final items = await _collection('comments', filters: {
          if (params['video_id'] != null) 'videoId': params['video_id'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'comments': items},
        );
        break;
      case 'comments/nested':
        final items = await _collection('comments', filters: {
          if (params['comment_id'] != null) 'parentId': params['comment_id'],
        });
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {..._list(items), 'comments': items},
        );
        break;
      case 'browse/celeb':
        final items = await _collection('celebs');
        final match = items.firstWhere(
          (c) => params['celebId'] == null || c['id'] == _asInt(params['celebId']),
          orElse: () => items.isEmpty ? <String, dynamic>{} : items.first,
        );
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: match,
        );
        break;
      case 'student/profile':
        final items = await _collection('students');
        final match = items.isEmpty ? <String, dynamic>{} : items.first;
        ok = Response(
          requestOptions: RequestOptions(path: endpoint),
          statusCode: 200,
          data: {'data': match},
        );
        break;
      default:
        throw StateError('No Firestore mapping for the "$endpoint" endpoint');
    }
    return ok;
  }

  /// Writes. Form data is flattened to a map; the collection is chosen by
  /// endpoint. Anything not mapped throws instead of pretending to succeed.
  static Future<Response> post(String endpoint, dynamic body) async {
    final db = _db;
    if (db == null) {
      throw StateError('Firestore is not available on this platform');
    }
    final fields = <String, dynamic>{};
    if (body is Map) {
      body.forEach((key, value) {
        if (value is! FormData) fields[key.toString()] = value;
      });
      final form = body.values.whereType<FormData>();
      for (final f in form) {
        for (final entry in f.fields) {
          fields[entry.key] = entry.value;
        }
      }
    }

    final collection = switch (endpoint) {
      'chapter/save' => 'chapters',
      'course/create' => 'courses',
      'stories/create' => 'stories',
      'library/modify' => 'libraries',
      'comments/store' => 'comments',
      'student/update/info' => 'students',
      'video/save' => 'videos',
      'savelibrary' => 'libraries',
      'modifylibrary' => 'libraries',
      'category/modify' => 'categories',
      'createcoursescategory' => 'categories',
      'modifycoursescategory' => 'categories',
      'modifycourse' => 'courses',
      'course/modify' => 'courses',
      'stories/modify' => 'stories',
      'postcomment' => 'comments',
      _ => null,
    };
    if (collection == null) {
      if (endpoint == 'savefile' || endpoint == 'upload') {
        // File uploads belong in Firebase Storage, which the project cannot
        // use while it is on the Spark plan. Fail with something readable
        // instead of silently writing nothing.
        throw StateError(
          'رفع الملفات يحتاج Firebase Storage، والمشروع على خطة Spark المجانية. '
          'فعّل خطة Blaze أو استخدم رابط ملف خارجي.',
        );
      }
      throw StateError('No Firestore mapping for the "$endpoint" endpoint');
    }

    fields['updatedAt'] = FieldValue.serverTimestamp();
    if (collection == 'students' && fields.containsKey('id')) {
      final id = fields.remove('id').toString();
      await db.collection(collection).doc(id).set(fields, SetOptions(merge: true));
    } else {
      await db.collection(collection).add(fields);
    }
    debugPrint('FirestoreApi: wrote to $collection via $endpoint');
    return Response(
      requestOptions: RequestOptions(path: endpoint),
      statusCode: 200,
      data: {'status': true, 'message': 'تم الحفظ'},
    );
  }

  /// The older controllers call the server with full paths such as
  /// `getvideos` or `video/save`. They go through the same Firestore mapping
  /// so nothing in the app still points at the retired host.
  static Future<Response> legacy(String path, {dynamic body}) async {
    final clean = path
        .replaceFirst(RegExp(r'^https?://[^/]+'), '')
        .replaceFirst(RegExp(r'^/?api/?'), '')
        .replaceAll(RegExp(r'^/+'), '')
        .replaceAll(RegExp(r'/+$'), '');

    const reads = <String, String>{
      'getvideos': 'videos',
      'getlibraryvideos': 'videos',
      'getcourses': 'courses',
      'getcomments': 'comments',
      'getlibraries': 'libraries',
      'getcategories': 'categories',
    };
    const writes = <String, String>{
      'video/save': 'videos',
      'savelibrary': 'libraries',
      'modifylibrary': 'libraries',
      'category/modify': 'categories',
      'createcoursescategory': 'categories',
      'modifycoursescategory': 'categories',
      'modifycourse': 'courses',
      'course/modify': 'courses',
      'stories/modify': 'stories',
      'postcomment': 'comments',
      'stories/create': 'stories',
    };

    final readCollection = reads[clean];
    if (readCollection != null) {
      final items = await _collection(readCollection);
      return Response(
        requestOptions: RequestOptions(path: clean),
        statusCode: 200,
        data: {
          'Last': true,
          'data': items,
          'videos': items,
          'courses': items,
          'comments': items,
          'libraries': items,
          'categories': items,
        },
      );
    }

    final writeCollection = writes[clean];
    if (writeCollection != null) {
      return post(clean, body);
    }

    throw StateError('No Firestore mapping for the "$clean" endpoint');
  }
}
