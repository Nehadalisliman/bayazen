import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:e_learning/core/Services/firebase_service.dart';
import 'package:e_learning/Widgets/custom_text_field.dart';
import 'package:e_learning/Widgets/flushbar_helper.dart';

class UpdateVideoScreen extends StatefulWidget {
  final String? videoId;
  final String? initialTitle;
  final String? initialDescription;
  final String? initialUrl;

  const UpdateVideoScreen({
    Key? key,
    this.videoId,
    this.initialTitle,
    this.initialDescription,
    this.initialUrl,
  }) : super(key: key);

  @override
  State<UpdateVideoScreen> createState() => _UpdateVideoScreenState();
}

class _UpdateVideoScreenState extends State<UpdateVideoScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _urlController;
  bool _isLoading = false;

  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _descriptionController = TextEditingController(text: widget.initialDescription ?? '');
    _urlController = TextEditingController(text: widget.initialUrl ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _updateVideo() async {
    if (_titleController.text.trim().isEmpty) {
      FlashHelper().errorBar(message: 'يرجى إدخال عنوان الفيديو');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.videoId != null && widget.videoId!.isNotEmpty) {
        await _firebaseService.updateDocument('videos', widget.videoId!, {
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'link': _urlController.text.trim(),
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }

      FlashHelper().successBar(message: 'تم تحديث بيانات الفيديو بنجاح');
      Get.back(result: true);
    } catch (e) {
      FlashHelper().errorBar(message: 'حدث خطأ أثناء تحديث الفيديو: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل الفيديو'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'تعديل تفاصيل الفيديو',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان الفيديو',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.video_label),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'وصف الفيديو',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'رابط الفيديو',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _updateVideo,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('حفظ التعديلات', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
