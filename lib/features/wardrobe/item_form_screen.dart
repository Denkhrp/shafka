import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/photo_picker.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/category.dart';
import '../../data/models/item.dart';
import '../../data/repositories/items_repository.dart';
import '../../data/repositories/photo_storage_repository.dart';
import '../../state/auth_provider.dart';
import '../../state/editor_status.dart';
import '../../state/item_editor_provider.dart';
import '../../state/wardrobe_provider.dart';

/// Створення (екран 07) та редагування речі. [itemId] == null — нова річ.
/// Збереженням керує ItemEditorProvider, створений для цього екрана.
class ItemFormScreen extends StatelessWidget {
  const ItemFormScreen({super.key, this.itemId});

  final String? itemId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ItemEditorProvider(
        ctx.read<ItemsRepository>(),
        ctx.read<PhotoStorageRepository>(),
      ),
      child: _ItemFormView(itemId: itemId),
    );
  }
}

class _ItemFormView extends StatefulWidget {
  const _ItemFormView({this.itemId});

  final String? itemId;

  @override
  State<_ItemFormView> createState() => _ItemFormViewState();
}

class _ItemFormViewState extends State<_ItemFormView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _color = TextEditingController();
  final _notes = TextEditingController();

  bool _initialised = false;
  Item? _editing;
  Category? _category;
  List<String> _seasons = [];
  String? _categoryError;

  PickedPhoto? _newPhoto; // обране, але ще не завантажене фото
  bool _removePhoto = false;

  bool get _isEdit => widget.itemId != null;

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
    _name.dispose();
    _color.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final hasPhoto = _newPhoto != null || (_editing?.hasPhoto == true && !_removePhoto);
    final action = await showPhotoSourceSheet(context, canRemove: hasPhoto);
    if (action == null || !mounted) return;
    if (action == PhotoAction.remove) {
      setState(() {
        _newPhoto = null;
        _removePhoto = true;
      });
      return;
    }
    try {
      final photo = await pickPhoto(action);
      if (photo != null && mounted) {
        setState(() {
          _newPhoto = photo;
          _removePhoto = false;
        });
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.show(context, 'Не вдалося відкрити галерею або камеру.');
      }
    }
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
    final editor = context.read<ItemEditorProvider>();
    if (editor.isBusy) return;
    FocusScope.of(context).unfocus();
    final valid = _formKey.currentState!.validate();
    setState(() => _categoryError = _category == null ? 'Оберіть категорію' : null);
    if (!valid || _category == null) return;

    final ownerId = context.read<AuthProvider>().uid;
    if (ownerId == null) return;
    final messenger = ScaffoldMessenger.of(context);

    final ok = await editor.save(
      existing: _editing,
      ownerId: ownerId,
      name: _name.text.trim(),
      category: _category!,
      color: _color.text.trim(),
      seasons: _seasons,
      notes: _notes.text.trim(),
      newPhoto: _newPhoto,
      removePhoto: _removePhoto,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      AppSnackbar.showOn(
          messenger, _isEdit ? 'Зміни збережено' : 'Річ додано до гардероба');
    } else {
      AppSnackbar.show(
          context, editor.errorMessage ?? 'Не вдалося зберегти. Спробуйте ще раз.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<ItemEditorProvider>();
    final busy = editor.isBusy;
    final previewType = _category?.silhouetteFor(_editing?.silhouette) ??
        _editing?.silhouette ??
        Category.top.silhouettes.first;

    return AppScreenScaffold(
      title: _isEdit ? 'Редагування речі' : 'Нова річ',
      useCloseIcon: true,
      topPadding: 16,
      footer: ActionFooter(
        primaryLabel: _isEdit ? 'Зберегти' : 'Зберегти в гардероб',
        onPrimary: busy ? null : _save,
        isLoading: editor.status == EditorStatus.saving,
        secondaryLabel: 'Скасувати',
        onSecondary: busy ? null : () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PhotoArea(
              type: previewType,
              newPhoto: _newPhoto,
              existingUrl: _removePhoto ? null : _editing?.photoUrl,
              uploading: editor.status == EditorStatus.uploading,
              onChangePhoto: busy ? null : _changePhoto,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Назва *',
              controller: _name,
              enabled: !busy,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Введіть назву речі' : null,
            ),
            AppSelectField(
              label: 'Категорія *',
              value: _category?.name ?? '',
              errorText: _categoryError,
              enabled: !busy,
              onTap: _pickCategory,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Колір',
                    controller: _color,
                    enabled: !busy,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppSelectField(
                    label: 'Сезон',
                    value: _seasons.join(', '),
                    enabled: !busy,
                    onTap: _pickSeasons,
                  ),
                ),
              ],
            ),
            AppTextField(
              label: 'Нотатки',
              controller: _notes,
              enabled: !busy,
              multiline: true,
              fieldHeight: 80,
            ),
            const SizedBox(height: 8),
            const Text('* \u2014 обов\u2019язкові поля', style: AppText.caption),
          ],
        ),
      ),
    );
  }
}

/// Область фото: нове (з пам'яті), поточне (з хмари) або силует,
/// кнопка «Змінити фото» та індикатор завантаження у Supabase Storage.
class _PhotoArea extends StatelessWidget {
  const _PhotoArea({
    required this.type,
    required this.newPhoto,
    required this.existingUrl,
    required this.uploading,
    required this.onChangePhoto,
  });

  final ClothingType type;
  final PickedPhoto? newPhoto;
  final String? existingUrl;
  final bool uploading;
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final bg = type.background;
    final Widget content;
    if (newPhoto != null) {
      content = Image.memory(newPhoto!.bytes, fit: BoxFit.cover);
    } else if (existingUrl != null && existingUrl!.isNotEmpty) {
      content = Image.network(
        existingUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: ClothingSilhouette(type: type, background: bg),
        ),
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: ClothingSilhouette(type: type, background: bg),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 160,
        width: double.infinity,
        color: bg,
        child: Stack(
          children: [
            Positioned.fill(child: content),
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
            if (uploading)
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Завантаження фото\u2026',
                        style: TextStyle(fontSize: 11, color: AppColors.onSurface)),
                    const SizedBox(height: 4),
                    const LinearProgressIndicator(
                      minHeight: 3,
                      color: AppColors.primary,
                      backgroundColor: Color.fromRGBO(255, 255, 255, 0.6),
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
