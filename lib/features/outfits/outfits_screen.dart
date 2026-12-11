import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import '../../state/outfits_provider.dart';
import '../../state/safe_notifier.dart';
import '../../state/wardrobe_provider.dart';
import '../calendar/outfit_suggestion_screen.dart';
import 'outfit_builder_screen.dart';
import 'outfit_details_screen.dart';

/// Вкладка «Комплекти» (екран 09): банер підбору + список збережених комплектів.
class OutfitsScreen extends StatelessWidget {
  const OutfitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const AppTopBar(title: 'Мої комплекти', showBack: false),
          Expanded(
            child: Consumer2<OutfitsProvider, WardrobeProvider>(
              builder: (context, outfitsState, wardrobe, _) {
                final status = outfitsState.status;
                if (status == LoadStatus.loading || status == LoadStatus.idle) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (status == LoadStatus.error) {
                  return EmptyState(
                    icon: Icons.cloud_off,
                    title: 'Не вдалося завантажити',
                    message: outfitsState.error ?? 'Спробуйте ще раз.',
                    actionLabel: 'Повторити',
                    onAction: outfitsState.load,
                  );
                }

                final outfits = outfitsState.outfits;
                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: outfitsState.load,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                    itemCount: outfits.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return ActionBanner(
                          title: 'Не знаєте, що вдягнути?',
                          subtitle: 'За погодою або випадково',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              settings: const RouteSettings(name: 'suggestion'),
                              builder: (_) => OutfitSuggestionScreen(
                                  date: DateTime.now()),
                            ),
                          ),
                        );
                      }
                      final outfit = outfits[index - 1];
                      return OutfitTile(
                        outfit: outfit,
                        items: wardrobe.itemsByIds(outfit.itemIds),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            settings: const RouteSettings(name: 'outfit_details'),
                            builder: (_) =>
                                OutfitDetailsScreen(outfitId: outfit.id),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Відкриває конструктор нового комплекту (викликається з FAB оболонки).
  static void openBuilder(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'outfit_new'),
      builder: (_) => const OutfitBuilderScreen(),
    ));
  }
}
