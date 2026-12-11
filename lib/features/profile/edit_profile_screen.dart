import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/user_text.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../state/profile_provider.dart';
import '../auth/data/auth_failure.dart';
import 'avatar_picker_sheet.dart';

/// Редагування профілю: ім'я + фото з набору готових HTTPS-зображень.
/// Зберігання виконує ProfileProvider.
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
  late String _originalName;
  String? _originalPhoto;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final profile = context.read<ProfileProvider>().profile;
    _originalName = profile?.name ?? '';
    _originalPhoto = profile?.photoUrl;
    _name.text = _originalName;
    _email.text = profile?.email ?? '';
    _photoUrl = _originalPhoto;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  bool get _saving => context.read<ProfileProvider>().isSaving;

  Future<void> _pickPhoto() async {
    final result = await showAvatarPicker(
      context,
      initials: initialsOf(_name.text),
      selectedUrl: _photoUrl,
    );
    if (result == null) return;
    setState(() => _photoUrl = result.isEmpty ? null : result);
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final profile = context.read<ProfileProvider>();
    final previousName = _originalName;
    final previousPhoto = _originalPhoto;
    try {
      await profile.updateProfile(name: _name.text, photoUrl: _photoUrl);
      if (!mounted) return;
      _originalName = _name.text.trim();
      _originalPhoto = _photoUrl;
      AppSnackbar.show(
        context,
        'Зміни збережено',
        actionLabel: 'Скасувати',
        onAction: () async {
          // «Скасувати» повертає попередні значення.
          try {
            await profile.updateProfile(name: previousName, photoUrl: previousPhoto);
            if (!mounted) return;
            setState(() {
              _name.text = previousName;
              _photoUrl = previousPhoto;
              _originalName = previousName;
              _originalPhoto = previousPhoto;
            });
          } on AuthFailure catch (_) {}
        },
      );
    } on AuthFailure catch (e) {
      if (mounted) AppSnackbar.show(context, e.message);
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
              imageUrl: _photoUrl,
              size: 88,
              showCameraBadge: true,
            ),
            const SizedBox(height: 8),
            AppTextButton(
                label: 'Змінити фото', onPressed: saving ? null : _pickPhoto),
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
