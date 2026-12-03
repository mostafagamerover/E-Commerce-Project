import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Displays a show cover image from a remote URL, a local file path, or a
/// clean stadium-themed placeholder when no image is available.
class ShowImageView extends StatelessWidget {
  const ShowImageView({
    super.key,
    required this.imageUrlOrPath,
    this.height,
    this.width,
    this.borderRadius = BorderRadius.zero,
  });

  final String imageUrlOrPath;
  final double? height;
  final double? width;
  final BorderRadius borderRadius;

  bool get _isNetworkUrl {
    final trimmed = imageUrlOrPath.trim().toLowerCase();
    return trimmed.startsWith('http://') || trimmed.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrlOrPath.trim();

    Widget child;
    if (trimmed.isEmpty) {
      child = _Placeholder(height: height, width: width);
    } else if (_isNetworkUrl) {
      child = Image.network(
        trimmed,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _Placeholder(height: height, width: width),
      );
    } else {
      final file = File(trimmed);
      child = file.existsSync()
          ? Image.file(
              file,
              height: height,
              width: width,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _Placeholder(height: height, width: width),
            )
          : _Placeholder(height: height, width: width);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.height, this.width});

  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.stadium_rounded,
          color: Colors.white70,
          size: 36,
        ),
      ),
    );
  }
}
