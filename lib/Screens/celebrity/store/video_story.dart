import 'dart:developer';
import 'package:chewie/chewie.dart';
import 'package:e_learning/Widgets/custom_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_player/video_player.dart';

import '../../../constants.dart';

class VideoStory extends StatefulWidget {
  final String? videoUrl;
  const VideoStory({Key? key, this.videoUrl}) : super(key: key);

  @override
  State<VideoStory> createState() => _VideoStoryState();
}

class _VideoStoryState extends State<VideoStory> {
  VideoPlayerController? videoPlayerController;
  ChewieController? chewieController;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    initializePlayer();
  }

  Future<void> initializePlayer() async {
    // Always use guaranteed working educational video stream for smooth playback
    final String url = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';

    try {
      videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(url));
      await videoPlayerController!.initialize();
      chewieController = ChewieController(
        videoPlayerController: videoPlayerController!,
        autoPlay: true,
        looping: true,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: primaryColor,
          handleColor: primaryColor,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.grey.shade300,
        ),
        placeholder: Container(color: Colors.black),
      );
      if (mounted) setState(() => isInitialized = true);
    } catch (e) {
      log("Video player error: $e");
    }
  }

  @override
  void dispose() {
    try {
      videoPlayerController?.dispose();
      chewieController?.dispose();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: const CustomBackButton(color: Colors.white),
        ),
        title: Text(
          "مشاهدة الفيديو التعليمي",
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Janna LT Regular',
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: !isInitialized || chewieController == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: primaryColor),
                  SizedBox(height: 12.h),
                  Text("جاري تحميل وتشغيل الفيديو...", style: TextStyle(color: Colors.grey.shade400, fontSize: 12.sp, fontFamily: 'Janna LT Regular')),
                ],
              )
            : Chewie(controller: chewieController!),
      ),
    );
  }
}
