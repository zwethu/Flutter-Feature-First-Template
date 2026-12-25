import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// The gray box with an icon, when an image is missing or can not load.
class AppImageError extends StatelessWidget {
  const AppImageError({
    this.width,
    this.height,
    this.icon = Icons.image_not_supported_outlined,
    super.key,
  });

  final double? width;
  final double? height;

  /// For example `Icons.person` for a profile photo.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.lightGray(context),
      alignment: Alignment.center,
      child: Icon(icon, color: AppColors.mediumGray(context)),
    );
  }
}
