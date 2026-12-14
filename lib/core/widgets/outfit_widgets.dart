import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/item.dart';
import '../../data/models/outfit.dart';
import '../theme/app_colors.dart';
import 'clothing_silhouette.dart';

/// Фони мініатюри та великого прев'ю комплекту (з дизайну).
const kOutfitThumbBg = Color(0xFFE8DCC8);
const kOutfitPreviewBg = Color(0xFFEBE3D6);

/// Колаж із силуетів речей комплекту в одному ряду (колір залежить від типу).
class OutfitCollage extends StatelessWidget {
  const OutfitCollage({
    super.key,
    required this.items,
    required this.background,
    this.maxItems = 3,
  });

  final List<Item> items;
  final Color background;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final shown = items.take(maxItems).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, c) {
        final maxH = c.maxHeight.isFinite ? c.maxHeight : c.maxWidth;
        final side = math.min(maxH, c.maxWidth / shown.length);
        return Center(
          child: SizedBox(
            width: side * shown.length,
            height: side,
            child: Row(
              children: [
                for (final it in shown)
                  SizedBox(
                    width: side,
                    height: side,
                    child: it.hasPhoto
                        ? Padding(
                            padding: const EdgeInsets.all(3),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                it.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => ClothingSilhouette(
                                  type: it.silhouette,
                                  background: background,
                                  color: it.silhouette.previewColor,
                                ),
                              ),
                            ),
                          )
                        : ClothingSilhouette(
                            type: it.silhouette,
                            background: background,
                            color: it.silhouette.previewColor,
                          ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Рядок комплекту у списках: мініатюра, назва, «3 речі», шеврон
/// (у режимі вибору — позначка обраного).
class OutfitTile extends StatelessWidget {
  const OutfitTile({
    super.key,
    required this.outfit,
    required this.items,
    required this.onTap,
    this.selected = false,
    this.compact = false,
  });

  final Outfit outfit;
  final List<Item> items;
  final VoidCallback onTap;
  final bool selected;

  /// true — вужчий рядок (вибір комплекту для дня).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final thumbW = compact ? 56.0 : 80.0;
    final thumbH = compact ? 56.0 : 92.0;
    return Material(
      color: selected ? AppColors.surfaceContainer : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: thumbW,
                  height: thumbH,
                  color: kOutfitThumbBg,
                  padding: const EdgeInsets.all(4),
                  child: OutfitCollage(
                      items: items, background: kOutfitThumbBg, maxItems: 2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(outfit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface)),
                    const SizedBox(height: 4),
                    Text(pluralThings(outfit.itemIds.length),
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              if (selected) ...[
                const Icon(Icons.check_circle,
                    size: 24, color: AppColors.primary),
                const SizedBox(width: 8),
              ],
              const Icon(Icons.chevron_right,
                  size: 24, color: AppColors.onSurface),
            ],
          ),
        ),
      ),
    );
  }
}

/// Квадратна плитка речі (пастельний фон + силует) для прев'ю та вибору.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    this.label,
    this.selected = false,
    this.showBadge = false,
    this.onTap,
  });

  final Item item;
  final String? label; // підпис у лівому нижньому куті
  final bool selected;
  final bool showBadge; // позначка вибору у верхньому правому куті
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = item.silhouette.background;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: item.hasPhoto
                  ? Image.network(
                      item.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Padding(
                        padding: const EdgeInsets.all(12),
                        child: ClothingSilhouette(
                            type: item.silhouette, background: bg),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(12),
                      child: ClothingSilhouette(
                          type: item.silhouette, background: bg),
                    ),
            ),
            if (label != null)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(label!,
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface)),
                ),
              ),
            if (showBadge)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.check,
                      size: 14, color: AppColors.onPrimary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
