import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Snackbar: x 20–340, нижній край на y = 692 (відступ знизу 108), фон #322F35.
class AppSnackbar {
  AppSnackbar._();

  static void show(BuildContext context, String message,
      {String? actionLabel,
      VoidCallback? onAction,
      double bottomMargin = 108}) {
    showOn(ScaffoldMessenger.of(context), message,
        actionLabel: actionLabel,
        onAction: onAction,
        bottomMargin: bottomMargin);
  }

  /// Те саме, але через вже отриманий messenger (після закриття екрана).
  static void showOn(ScaffoldMessengerState messenger, String message,
      {String? actionLabel,
      VoidCallback? onAction,
      double bottomMargin = 108}) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(20, 0, 20, bottomMargin),
        backgroundColor: AppColors.snackbar,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        content: Text(message,
            style: const TextStyle(fontSize: 14, color: Colors.white)),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: AppColors.snackbarAction,
                onPressed: onAction ?? () {},
              ),
      ),
    );
  }
}
