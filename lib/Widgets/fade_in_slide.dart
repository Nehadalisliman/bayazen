import 'dart:async';

import 'package:flutter/material.dart';

class FadeInSlide extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double verticalOffset;

  const FadeInSlide({
    Key? key,
    required this.child,
    this.duration = const Duration(milliseconds: 400),
    this.verticalOffset = 15.0,
  }) : super(key: key);

  @override
  State<FadeInSlide> createState() => _FadeInSlideState();
}

class _FadeInSlideState extends State<FadeInSlide> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnim;
  late Animation<Offset> _slideAnim;
  Timer? _failVisibleTimer;
  bool _forceVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slideAnim = Tween<Offset>(begin: Offset(0, widget.verticalOffset / 100), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();

    // Safety net: if the animation never gets a frame (a background tab, a
    // throttled browser, a test harness), the content would stay at opacity 0
    // and the screen would look empty. Show it after the expected duration
    // regardless of the animation state.
    _failVisibleTimer = Timer(widget.duration + const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() => _forceVisible = true);
    });
  }

  @override
  void dispose() {
    _failVisibleTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_forceVisible) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacityAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: widget.child,
      ),
    );
  }
}
