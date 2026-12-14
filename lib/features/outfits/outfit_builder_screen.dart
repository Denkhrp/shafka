import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/category.dart';
import '../../data/models/outfit.dart';
import '../../data/repositories/outfits_repository.dart';
import '../../state/auth_provider.dart';
import '../../state/outfit_editor_provider.dart';
import '../../state/outfits_provider.dart';
import '../../state/wardrobe_provider.dart';

/// Конструктор комплекту (екран 11): прев'ю «Ваш образ», вибір речей
/// (фільтр за категорією + сітка), назва. [outfitId] == null — новий комплект.
class OutfitBuilderScreen extends StatelessWidget {
  const OutfitBuilderScreen({super.key, this.outfitId});

  final String? outfitId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => OutfitEditorProvider(ctx.read<OutfitsRepository>()),
      child: _OutfitBuilderView(outfitId: outfitId),
    );
  }
}

class _OutfitBuilderView extends StatefulWidget {
  const _OutfitBuilderView({this.outfitId});

  final String? outfitId;

  @override
  State<_OutfitBuilderView> createState() => _OutfitBuilderViewState();
}

class _OutfitBuilderViewState extends State<_OutfitBuilderView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  bool _initialised = false;
  Outfit? _editing;
  final List<String> _selectedIds = [];
  Category? _filter; // null = «Усі»

  bool get _isEdit => widget.outfitId != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    if (_isEdit) {
      final outfit = context.read<OutfitsProvider>().byId(widget.outfitId);
      _editing = outfit;
      if (outfit != null) {
        _name.text = outfit.name;
        _selectedIds.addAll(outfit.itemIds);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    setState(() {
      if (!_selectedIds.remove(id)) _selectedIds.add(id);
    });
  }

  Future<void> _save() async {
    final editor = context.read<OutfitEditorProvider>();
    if (editor.isBusy) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_selectedIds.isEmpty) {
      AppSnackbar.show(context, 'Оберіть хоча б одну річ');
      return;
    }
    final ownerId = context.read<AuthProvider>().uid;
    if (ownerId == null) return;
    final messenger = ScaffoldMessenger.of(context);

    final saved = await editor.save(
      existing: _editing,
      ownerId: ownerId,
      name: _name.text.trim(),
      itemIds: [..._selectedIds],
    );
    if (!mounted) return;
    if (saved != null) {
      Navigator.of(context).pop();
      AppSnackbar.showOn(
          messenger, _isEdit ? 'Зміни збережено' : 'Комплект збережено');
    } else {
      AppSnackbar.show(context,
          editor.errorMessage ?? 'Не вдалося зберегти. Спробуйте ще раз.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final saving = context.watch<OutfitEditorProvider>().isBusy;
    final selectedItems = wardrobe.itemsByIds(_selectedIds);
    final available = wardrobe.items
        .where((i) => _filter == null || i.categoryId == _filter!.id)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return AppScreenScaffold(
      title: 'Комплект',
      useCloseIcon: true,
      topPadding: 16,
      footer: ActionFooter(
        primaryLabel: 'Зберегти комплект',
        onPrimary: _save,
        isLoading: saving,
        secondaryLabel: 'Скасувати',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Ваш образ ----
            Container(
              height: 200,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('Ваш образ',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.outlineVariant),
                        ),
                        child: Text('Обрано: ${selectedItems.length}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.onSurface)),
                      ),
                    ],
                  ),
                  Expanded(
                    child: selectedItems.isEmpty
                        ? const Center(
                            child: Text('Оберіть речі нижче',
                                style: AppText.caption))
                        : Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OutfitCollage(
                              items: selectedItems,
                              background: AppColors.surfaceContainer,
                              maxItems: 4,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // ---- Вибір речей ----
            const Text('Оберіть речі',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurface)),
            const SizedBox(height: 2),
            const Text('Торкніться речі, щоб додати або прибрати',
                style: AppText.caption),
            const SizedBox(height: 12),
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  AppFilterChip(
                    label: 'Усі',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final c in Category.all) ...[
                    const SizedBox(width: 8),
                    AppFilterChip(
                      label: c.name,
                      selected: _filter == c,
                      onTap: () => setState(() => _filter = c),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (available.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                    child: Text('У цій категорії ще немає речей',
                        style: AppText.caption)),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: available.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (_, i) {
                  final it = available[i];
                  final selected = _selectedIds.contains(it.id);
                  return ItemTile(
                    item: it,
                    selected: selected,
                    showBadge: selected,
                    onTap: () => _toggle(it.id),
                  );
                },
              ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Назва комплекту *',
              controller: _name,
              enabled: !saving,
              textInputAction: TextInputAction.done,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Введіть назву комплекту'
                  : null,
            ),
            const SizedBox(height: 8),
            const Text('* \u2014 обов\u2019язкові поля', style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
