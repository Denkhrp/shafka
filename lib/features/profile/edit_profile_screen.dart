import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text.dart';
import '../../core/utils/photo_picker.dart';
import '../../core/utils/user_text.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../data/repositories/photo_storage_repository.dart';
import '../../state/profile_provider.dart';
import '../auth/data/auth_failure.dart';

/// Редагування профілю: ім'я та фото (галерея / камера → Supabase Storage).
/// Збереження виконує ProfileProvider.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();

  bool _initialised = false;
  String? _photoUrl;
  PickedPhoto? _newPhoto;
  bool _removePhoto = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final profile = context.read<ProfileProvider>().profile;
    _name.text = profile?.name ?? '';
    _email.text = profile?.email ?? '';
    _photoUrl = profile?.photoUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final hasPhoto = _newPhoto != null ||
        (!_removePhoto && _photoUrl != null && _photoUrl!.isNotEmpty);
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

  Future<void> _save() async {
    final profile = context.read<ProfileProvider>();
    if (profile.isSaving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    try {
      await profile.updateProfile(
        name: _name.text,
        newPhoto: _newPhoto,
        removePhoto: _removePhoto,
      );
      if (!mounted) return;
      setState(() {
        _photoUrl = profile.profile?.photoUrl;
        _newPhoto = null;
        _removePhoto = false;
      });
      AppSnackbar.show(context, 'Зміни збережено');
    } on AuthFailure catch (e) {
      if (mounted) AppSnackbar.show(context, e.message);
    } on PhotoStorageException catch (e) {
      if (mounted) AppSnackbar.show(context, e.message);
    } catch (_) {
      if (mounted) {
        AppSnackbar.show(context, 'Не вдалося зберегти. Спробуйте ще раз.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<ProfileProvider>().isSaving;
    return AppScreenScaffold(
      title: 'Редагування профілю',
      footer: ActionFooter(
        primaryLabel: 'Зберегти',
        onPrimary: _save,
        isLoading: saving,
        secondaryLabel: 'Скасувати',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            UserAvatar(
              initials: initialsOf(_name.text),
              imageBytes: _newPhoto?.bytes,
              imageUrl: _removePhoto ? null : _photoUrl,
              size: 88,
              showCameraBadge: true,
            ),
            const SizedBox(height: 8),
            AppTextButton(
                label: 'Змінити фото', onPressed: saving ? null : _pickPhoto),
            if (saving && _newPhoto != null)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text('Завантаження фото\u2026', style: AppText.caption),
              ),
            const SizedBox(height: 8),
            AppTextField(
              label: "Ім'я *",
              controller: _name,
              enabled: !saving,
              validator: Validators.name,
              onChanged: (_) => setState(() {}),
            ),
            AppTextField(
              label: 'Електронна пошта',
              controller: _email,
              readOnly: true,
              helperText: 'Адресу пошти змінити не можна',
            ),
          ],
        ),
      ),
    );
  }
}
