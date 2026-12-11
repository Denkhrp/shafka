import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/category.dart';
import '../../data/models/item.dart';
import '../../state/auth_provider.dart';
import '../../state/wardrobe_provider.dart';

/// Створення (екран 07) та редагування речі. [itemId] == null — нова річ.
/// Завантаження фото поки імітується (прогрес 0–100 %); реальне — Firebase Storage.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.itemId});

  final String? itemId;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _color = TextEditingController();
  final _notes = TextEditingController();

  bool _initialised = false;
  bool _saving = false;
  Item? _editing;
  Category? _category;
  List<String> _seasons = [];
  String? _categoryError;

  Timer? _uploadTimer;
  double? _uploadProgress; // null — завантаження не триває

  bool get _isEdit => widget.itemId != null;
  bool get _uploading => _uploadProgress != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    if (_isEdit) {
      final item = context.read<WardrobeProvider>().byId(widget.itemId);
      _editing = item;
      if (item != null) {
        _name.text = item.name;
        _color.text = item.color;
        _notes.text = item.notes;
        _category = item.category;
        _seasons = [...item.seasons];
      }
    }
  }

  @override
  void dispose() {
    _uploadTimer?.cancel();
    _name.dispose();
    _color.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _startUpload() {
    if (_uploading) return;
    setState(() => _uploadProgress = 0);
    _uploadTimer = Timer.periodic(const Duration(milliseconds: 150), (t) {
      if (!mounted) return t.cancel();
      final next = (_uploadProgress ?? 0) + 0.1;
      if (next >= 1) {
        t.cancel();
        setState(() => _uploadProgress = null);
      } else {
        setState(() => _uploadProgress = next);
      }
    });
  }

  Future<void> _pickCategory() async {
    final picked = await showChoiceSheet<Category>(
      context,
      title: 'Категорія',
      options: Category.all,
      labelOf: (c) => c.name,
      selected: _category,
    );
    if (picked != null) {
      setState(() {
        _category = picked;
        _categoryError = null;
      });
    }
  }

  Future<void> _pickSeasons() async {
    final picked = await showMultiChoiceSheet(
      context,
      title: 'Сезон',
      options: kSeasons,
      selected: _seasons,
    );
    if (picked != null) setState(() => _seasons = picked);
  }

  Future<void> _save() async {
    if (_saving || _uploading) return;
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState!.validate();
    setState(() => _categoryError = _category == null ? 'Оберіть категорію' : null);
    if (!valid || _category == null) return;

    final wardrobe = context.read<WardrobeProvider>();
    final ownerId = context.read<AuthProvider>().uid ?? 'local';
    final messenger = ScaffoldMessenger.of(context);
    final category = _category!;

    setState(() => _saving = true);
    try {
      final base = _editing;
      if (base != null) {
        await wardrobe.update(base.copyWith(
          name: _name.text.trim(),
          categoryId: category.id,
          color: _color.text.trim(),
          seasons: _seasons,
          notes: _notes.text.trim(),
          silhouette: category.silhouetteFor(base.silhouette),
        ));
      } else {
        await wardrobe.add(Item(
          id: IdGenerator.next(),
          name: _name.text.trim(),
          categoryId: category.id,
          color: _color.text.trim(),
          seasons: _seasons,
          notes: _notes.text.trim(),
          ownerId: ownerId,
          createdAt: DateTime.now(),
          silhouette: category.silhouetteFor(),
        ));
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackbar.showOn(
          messenger, _isEdit ? 'Зміни збережено' : 'Річ додано до гардероба');
    } catch (_) {
      if (mounted) {
        AppSnackbar.show(context, 'Не вдалося зберегти. Спробуйте ще раз.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final previewType = _category?.silhouetteFor(_editing?.silhouette) ??
        _editing?.silhouette ??
        Category.top.silhouettes.first;
    final previewBg = previewType.background;

    return AppScreenScaffold(
      title: _isEdit ? 'Редагування речі' : 'Нова річ',
      useCloseIcon: true,
      topPadding: 16,
      footer: ActionFooter(
        primaryLabel: _isEdit ? 'Зберегти' : 'Зберегти в гардероб',
        onPrimary: _uploading ? null : _save,
        isLoading: _saving,
        secondaryLabel: 'Скасувати',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PhotoArea(
              background: previewBg,
              type: previewType,
              progress: _uploadProgress,
              onChangePhoto: _saving ? null : _startUpload,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Назва *',
              controller: _name,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Введіть назву речі' : null,
            ),
            AppSelectField(
              label: 'Категорія *',
              value: _category?.name ?? '',
              errorText: _categoryError,
              enabled: !_saving,
              onTap: _pickCategory,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Колір',
                    controller: _color,
                    enabled: !_saving,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppSelectField(
                    label: 'Сезон',
                    value: _seasons.join(', '),
                    enabled: !_saving,
                    onTap: _pickSeasons,
                  ),
                ),
              ],
            ),
            AppTextField(
              label: 'Нотатки',
              controller: _notes,
              enabled: !_saving,
              multiline: true,
              fieldHeight: 80,
            ),
            const SizedBox(height: 8),
            const Text('* — обов\u2019язкові поля', style: AppText.caption),
          ],
        ),
      ),
    );
  }
}

/// Область фото: пастельний фон із силуетом, «Змінити фото» та прогрес завантаження.
class _PhotoArea extends StatelessWidget {
  const _PhotoArea({
    required this.background,
    required this.type,
    required this.progress,
    required this.onChangePhoto,
  });

  final Color background;
  final ClothingType type;
  final double? progress;
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 160,
        width: double.infinity,
        color: background,
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: ClothingSilhouette(type: type, background: background),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onChangePhoto,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Text('Змінити фото',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurface)),
                  ),
                ),
              ),
            ),
            if (progress != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        'Завантаження фото\u2026 ${(progress! * 100).round()}%',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.onSurface)),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      color: AppColors.primary,
                      backgroundColor: const Color.fromRGBO(255, 255, 255, 0.6),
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
