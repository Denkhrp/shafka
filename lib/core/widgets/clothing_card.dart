import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'clothing_silhouette.dart';

/// Картка речі: рамка 1 dp #CAC4D0, радіус 8, квадратне зображення
/// (пастельний фон + силует), нижче назва 12/700 і категорія 11 сіра.
/// Розмір у дизайні: 101 × 148 (сітка 3 колонки, проміжки 8 / 16).
class ClothingCard extends StatelessWidget {
  const ClothingCard({
    super.key,
    required this.name,
    required this.category,
    required this.type,
    required this.imageBackground,
    this.photoUrl,
    this.onTap,
  });

  final String name;
  final String category;
  final ClothingType type;
  final Color imageBackground;
  final String? photoUrl; // фото з хмарного сховища; без нього — силует
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ColoredBox(
                color: imageBackground,
                child: (photoUrl != null && photoUrl!.isNotEmpty)
                    ? Image.network(
                        photoUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ClothingSilhouette(
                            type: type, background: imageBackground),
                      )
                    : ClothingSilhouette(type: type, background: imageBackground),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface)),
                    const SizedBox(height: 2),
                    Text(category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
