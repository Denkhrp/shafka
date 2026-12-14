import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/item.dart';
import '../../state/outfits_provider.dart';
import '../../state/wardrobe_provider.dart';
import 'item_form_screen.dart';

/// Картка речі (екран 06): фото, параметри, «Видалити» / «Редагувати».
class ItemDetailsScreen extends StatelessWidget {
  const ItemDetailsScreen({super.key, required this.itemId});

  final String itemId;

  Future<void> _delete(BuildContext context, Item item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити річ?',
      message:
          'Річ «${item.name}» і її фото буде видалено назавжди та прибрано з усіх комплектів. Цю дію не можна скасувати.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final wardrobe = context.read<WardrobeProvider>();
    final outfits = context.read<OutfitsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(); // спершу закриваємо картку, щоб не мигала «не знайдено»
    try {
      await wardrobe.delete(item); // документ Firestore + файл у Supabase Storage
      await outfits.removeItemEverywhere(item.id);
      AppSnackbar.showOn(messenger, 'Річ видалено');
    } catch (_) {
      AppSnackbar.showOn(messenger, 'Не вдалося видалити річ. Спробуйте ще раз.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = context.select<WardrobeProvider, Item?>((w) => w.byId(itemId));

    if (item == null) {
      return const Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppTopBar(title: ''),
              Expanded(
                child: EmptyState(
                  icon: Icons.checkroom_outlined,
                  title: 'Річ не знайдено',
                  message: 'Можливо, її вже видалено.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final bg = item.silhouette.background;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(title: item.name),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 240,
                        width: double.infinity,
                        color: bg,
                        padding: EdgeInsets.all(item.hasPhoto ? 0 : 40),
                        child: item.hasPhoto
                            ? Image.network(
                                item.photoUrl!,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) =>
                                    progress == null
                                        ? child
                                        : const Center(
                                            child: CircularProgressIndicator(
                                                color: AppColors.primary)),
                                errorBuilder: (_, __, ___) => Padding(
                                  padding: const EdgeInsets.all(40),
                                  child: ClothingSilhouette(
                                      type: item.silhouette, background: bg),
                                ),
                              )
                            : ClothingSilhouette(
                                type: item.silhouette, background: bg),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _InfoCard(rows: [
                      ('Категорія', item.category.name),
                      ('Колір', item.color.isEmpty ? '—' : item.color),
                      (
                        'Сезон',
                        item.seasons.isEmpty ? '—' : item.seasons.join(', ')
                      ),
                      if (item.notes.trim().isNotEmpty) ('Нотатки', item.notes),
                    ]),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Row(
                children: [
                  Expanded(
                    child: AppOutlinedButton(
                      label: 'Видалити',
                      destructive: true,
                      onPressed: () => _delete(context, item),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Редагувати',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          settings: const RouteSettings(name: 'item_edit'),
                          builder: (_) => ItemFormScreen(itemId: item.id),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(
                  height: 1, thickness: 1, color: AppColors.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rows[i].$1,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.onSurfaceVariant)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(rows[i].$2,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
