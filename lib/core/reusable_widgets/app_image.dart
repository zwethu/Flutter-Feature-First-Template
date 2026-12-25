import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'app_image_error.dart';

/// An image from the internet. It is saved on the phone, so it also shows
/// without internet after the user saw it one time.
///
/// Shows a gray box while it loads, and [AppImageError] when there is no image.
class AppImage extends StatelessWidget {
  const AppImage({
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
    super.key,
  });

  /// Can be null, because the fields of a model can be null.
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Your own widget when there is no image, or it can not load:
  /// ```dart
  /// AppImage(
  ///   url: user.photoUrl,
  ///   errorBuilder: (context) => const AppImageError(icon: Icons.person),
  /// )
  /// ```
  final WidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final error = errorBuilder?.call(context) ??
        AppImageError(width: width, height: height);
    if (url == null || url.isEmpty) return error;

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) =>
          ColoredBox(color: AppColors.lightGray(context)),
      errorWidget: (context, url, _) => error,
    );
  }
}
