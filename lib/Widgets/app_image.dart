import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AppImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return _buildPlaceholder();
    }

    final url = imageUrl!.trim();

    if (url.startsWith('data:image') || url.startsWith('data:application')) {
      try {
        final base64String = url.split(',').last;
        final bytes = base64Decode(base64String);
        return _clipIfNeeded(
          Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => _buildPlaceholder(),
          ),
        );
      } catch (_) {
        return _buildPlaceholder();
      }
    }

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return _clipIfNeeded(
        CachedNetworkImage(
          imageUrl: url,
          width: width,
          height: height,
          fit: fit,
          placeholder: (context, _) => Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).primaryColor),
            ),
          ),
          errorWidget: (context, _, __) => _buildPlaceholder(),
        ),
      );
    }

    try {
      final bytes = base64Decode(url);
      return _clipIfNeeded(
        Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
        ),
      );
    } catch (_) {
      return _buildPlaceholder();
    }
  }

  Widget _clipIfNeeded(Widget child) {
    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: child,
      );
    }
    return child;
  }

  Widget _buildPlaceholder() {
    return _clipIfNeeded(
      Container(
        width: width,
        height: height,
        color: Colors.grey.shade100,
        child: const Icon(
          Icons.image_outlined,
          color: Colors.grey,
        ),
      ),
    );
  }
}
