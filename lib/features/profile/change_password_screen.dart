import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../state/auth_provider.dart';
import '../auth/data/auth_failure.dart';

/// Зміна пароля (ФВ-4): повторна автентифікація поточним паролем,
/// кнопка неактивна, поки дані некоректні.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();

  String? _currentError; // відповіді сервера
  String? _newError;

  bool get _loading => context.read<AuthProvider>().isBusy;

  late final _repeatValidator = Validators.confirm(() => _new.text);

  String? _newValidator(String? v) {
    final base = Validators.newPassword(v);
    if (base != null) return base;
    if (v == _current.text) return 'Новий пароль має відрізнятися від поточного';
    return null;
  }

  bool get _isValid =>
      Validators.requiredPassword(_current.text) == null &&
      _newValidator(_new.text) == null &&
      _repeatValidator(_repeat.text) == null;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _onChanged(String _) => setState(() {
        _currentError = null;
        _newError = null;
      });

  Future<void> _submit() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    try {
      await auth.changePassword(
        currentPassword: _current.text,
        newPassword: _new.text,
      );
      if (!mounted) return;
      AppSnackbar.show(context, 'Пароль змінено');
      Navigator.of(context).pop();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      switch (e.type) {
        case AuthErrorType.wrongCurrentPassword:
          setState(() => _currentError = e.message);
        case AuthErrorType.weakPassword:
          setState(() => _newError = e.message);
        case AuthErrorType.requiresRecentLogin:
          final relogin = await showConfirmDialog(
            context,
            title: 'Потрібен повторний вхід',
            message:
                'З міркувань безпеки для зміни пароля потрібно увійти в акаунт повторно. Вийти зараз?',
            confirmLabel: 'Вийти',
          );
          if (relogin) {
            await auth.signOut();
            if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
          }
        default:
          AppSnackbar.show(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    return AppScreenScaffold(
      title: 'Зміна пароля',
      footer: ActionFooter(
        primaryLabel: 'Змінити пароль',
        onPrimary: _isValid ? _submit : null,
        isLoading: _loading,
        secondaryLabel: 'Скасувати',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Поточний пароль *',
              controller: _current,
              enabled: !_loading,
              isPassword: true,
              validator: Validators.requiredPassword,
              errorText: _currentError,
              onChanged: _onChanged,
            ),
            AppTextField(
              label: 'Новий пароль *',
              controller: _new,
              enabled: !_loading,
              isPassword: true,
              validator: _newValidator,
              errorText: _newError,
              helper: _new.text.isEmpty
                  ? null
                  : PasswordStrengthHint(length: _new.text.length),
              helperText: 'Щонайменше 8 символів',
              onChanged: _onChanged,
            ),
            AppTextField(
              label: 'Повторіть новий пароль *',
              controller: _repeat,
              enabled: !_loading,
              isPassword: true,
              validator: _repeatValidator,
              onChanged: _onChanged,
            ),
            const SizedBox(height: 8),
            const Text('* — обов\u2019язкові поля', style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
