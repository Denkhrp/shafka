import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/outfit.dart';
import '../../state/outfits_provider.dart';
import '../../state/planner_provider.dart';
import '../../state/wardrobe_provider.dart';
import '../wardrobe/item_details_screen.dart';
import 'outfit_builder_screen.dart';

/// Картка комплекту (екран 10): колаж, склад комплекту, «Видалити» / «Редагувати».
class OutfitDetailsScreen extends StatelessWidget {
  const OutfitDetailsScreen({super.key, required this.outfitId});

  final String outfitId;

  Future<void> _delete(BuildContext context, Outfit outfit) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити комплект?',
      message:
          'Комплект «${outfit.name}» буде видалено та знято з календаря. Самі речі залишаться в гардеробі.',
      confirmLabel: 'Видалити',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final outfits = context.read<OutfitsProvider>();
    final planner = context.read<PlannerProvider>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    try {
      await outfits.delete(outfit.id);
      await planner.removeByOutfit(outfit.id);
      AppSnackbar.showOn(messenger, 'Комплект видалено');
    } catch (_) {
      AppSnackbar.showOn(
          messenger, 'Не вдалося видалити комплект. Спробуйте ще раз.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final outfit =
        context.select<OutfitsProvider, Outfit?>((o) => o.byId(outfitId));
    final wardrobe = context.watch<WardrobeProvider>();

    if (outfit == null) {
      return const Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              AppTopBar(title: ''),
              Expanded(
                child: EmptyState(
                  icon: Icons.auto_awesome,
                  title: 'Комплект не знайдено',
                  message: 'Можливо, його вже видалено.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final items = wardrobe.itemsByIds(outfit.itemIds);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(title: outfit.name),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 200,
                        width: double.infinity,
                        color: kOutfitPreviewBg,
                        padding: const EdgeInsets.all(16),
                        child: OutfitCollage(
                            items: items, background: kOutfitPreviewBg),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Склад комплекту \u00B7 ${pluralThings(items.length)}',
                        style: AppText.section),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      const Text('У комплекті не залишилось речей.',
                          style: AppText.body),
                    for (final it in items)
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            settings: const RouteSettings(name: 'item_details'),
                            builder: (_) => ItemDetailsScreen(itemId: it.id),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  color: it.silhouette.background,
                                  padding: EdgeInsets.all(it.hasPhoto ? 0 : 6),
                                  child: it.hasPhoto
                                      ? Image.network(it.photoUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              ClothingSilhouette(
                                                  type: it.silhouette,
                                                  background:
                                                      it.silhouette.background))
                                      : ClothingSilhouette(
                                          type: it.silhouette,
                                          background: it.silhouette.background),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(it.name,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface)),
                                    const SizedBox(height: 2),
                                    Text(it.category.name,
                                        style: AppText.caption),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
                      onPressed: () => _delete(context, outfit),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Редагувати',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          settings: const RouteSettings(name: 'outfit_edit'),
                          builder: (_) =>
                              OutfitBuilderScreen(outfitId: outfit.id),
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
