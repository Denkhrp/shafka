import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Типографіка: title 20/600, section 16/700, body 14/400, caption 12/400, button 14/700.
class AppText {
  AppText._();

  static const title = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: AppColors.onSurface,
      height: 1.2);
  static const section = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.onSurface,
      height: 1.25);
  static const body = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.onSurface,
      height: 1.4);
  static const caption = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.onSurfaceVariant,
      height: 1.3);
  static const button = TextStyle(
      fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.1);
}
