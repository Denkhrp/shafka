import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/user_text.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/category.dart';
import '../../state/profile_provider.dart';
import '../../state/safe_notifier.dart';
import '../../state/wardrobe_provider.dart';
import 'item_details_screen.dart';
import 'item_form_screen.dart';

/// Вкладка «Гардероб» (екрани 02 та 05): пошук, фільтри за категорією,
/// сітка речей (CustomScrollView + SliverGrid), порожній стан, pull-to-refresh.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openItem(String id) {
    Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'item_details'),
      builder: (_) => ItemDetailsScreen(itemId: id),
    ));
  }

  void _addItem() {
    Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'item_new'),
      builder: (_) => const ItemFormScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final visible = wardrobe.visibleItems;
    final isReady = wardrobe.status == LoadStatus.ready;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: wardrobe.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Header(),
                    const SizedBox(height: 8),
                    AppSearchField(
                      hint: 'Пошук у гардеробі',
                      controller: _search,
                      onChanged: wardrobe.setQuery,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    AppFilterChip(
                      label: 'Усі',
                      selected: wardrobe.category == null,
                      onTap: () => wardrobe.setCategory(null),
                    ),
                    for (final c in Category.all) ...[
                      const SizedBox(width: 8),
                      AppFilterChip(
                        label: c.name,
                        selected: wardrobe.category == c,
                        onTap: () => wardrobe.setCategory(c),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (wardrobe.status == LoadStatus.loading ||
                wardrobe.status == LoadStatus.idle)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (wardrobe.status == LoadStatus.error)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.cloud_off,
                  title: 'Не вдалося завантажити',
                  message: wardrobe.error ?? 'Спробуйте ще раз.',
                  actionLabel: 'Повторити',
                  onAction: wardrobe.load,
                ),
              )
            else if (isReady && wardrobe.totalCount == 0)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.checkroom_outlined,
                  title: 'Гардероб порожній',
                  message: 'Додайте першу річ, щоб складати комплекти.',
                  actionLabel: 'Додати річ',
                  onAction: _addItem,
                ),
              )
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search,
                  title: 'Нічого не знайдено',
                  message: 'Спробуйте змінити запит або оберіть «Усі».',
                  actionLabel: 'Скинути пошук',
                  onAction: () {
                    _search.clear();
                    wardrobe.resetFilters();
                  },
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: SizedBox(
                    height: 24,
                    child: Row(
                      children: [
                        const Text('Останньо додані', style: AppText.section),
                        const Spacer(),
                        Text(pluralThings(visible.length), style: AppText.body),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 16,
                    childAspectRatio: 101 / 148,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final it = visible[i];
                      return ClothingCard(
                        name: it.name,
                        category: it.category.name,
                        type: it.silhouette,
                        imageBackground: it.silhouette.background,
                        photoUrl: it.photoUrl,
                        onTap: () => _openItem(it.id),
                      );
                    },
                    childCount: visible.length,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Привітання, лічильник речей та аватар (Consumer перебудовує лише шапку).
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Consumer<ProfileProvider>(
                  builder: (_, p, __) => Text('Привіт, ${p.firstName}!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                          height: 1.2)),
                ),
                const SizedBox(height: 2),
                Selector<WardrobeProvider, int>(
                  selector: (_, w) => w.totalCount,
                  builder: (_, count, __) => Text(
                      'У гардеробі ${pluralThings(count)}',
                      style: AppText.caption),
                ),
              ],
            ),
          ),
          Consumer<ProfileProvider>(
            builder: (_, p, __) => UserAvatar(
              initials: initialsOf(p.profile?.name ?? ''),
              imageUrl: p.profile?.photoUrl,
              size: 40,
              showOnlineDot: true,
            ),
          ),
        ],
      ),
    );
  }
}
