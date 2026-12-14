import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum PhotoAction { gallery, camera, remove }

/// Вибір джерела фото: галерея, камера (та «Видалити фото», якщо воно є).
Future<PhotoAction?> showPhotoSourceSheet(
  BuildContext context, {
  bool canRemove = false,
}) {
  Widget tile(BuildContext ctx, IconData icon, String label, PhotoAction a,
      {bool destructive = false}) {
    final color = destructive ? AppColors.error : AppColors.onSurface;
    return InkWell(
      onTap: () => Navigator.of(ctx).pop(a),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 16),
            Text(label, style: AppText.body.copyWith(fontSize: 16, color: color)),
          ],
        ),
      ),
    );
  }

  return showModalBottomSheet<PhotoAction>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Фото', style: AppText.title),
            const SizedBox(height: 8),
            tile(ctx, Icons.photo_library_outlined, 'Обрати з галереї',
                PhotoAction.gallery),
            tile(ctx, Icons.photo_camera_outlined, 'Зробити фото',
                PhotoAction.camera),
            if (canRemove)
              tile(ctx, Icons.delete_outline, 'Видалити фото', PhotoAction.remove,
                  destructive: true),
          ],
        ),
      ),
    ),
  );
}
