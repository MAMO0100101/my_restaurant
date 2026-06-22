import 'dart:io';

import 'package:flutter/material.dart';

import '../config/api_config.dart';

class FoodImage extends StatelessWidget {
  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const FoodImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  String get _resolvedPath => ApiConfig.resolveImageUrl(imagePath);

  bool get _isNetwork =>
      _resolvedPath.startsWith('http://') || _resolvedPath.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    Widget image;

    if (_isNetwork) {
      image = Image.network(
        _resolvedPath,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _loadingBox();
        },
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    } else if (!_isNetwork) {
      image = Image.file(
        File(imagePath),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    } else {
      image = _placeholder();
    }

    Widget result = width == null && height == null
        ? SizedBox.expand(child: image)
        : image;

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: result);
    }
    return result;
  }

  Widget _loadingBox() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(Icons.restaurant, color: Colors.grey.shade400, size: 32),
    );
  }
}
