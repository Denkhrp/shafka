import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../state/auth_provider.dart';
import 'data/auth_failure.dart';

/// Реєстрація (ФВ-1): Form + валідація; поки дані некоректні — кнопка неактивна.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _emailError; // відповіді сервера
  String? _passwordError;

  bool get _loading => context.read<AuthProvider>().isBusy;

  bool get _isValid =>
      Validators.name(_name.text) == null &&
      Validators.email(_email.text) == null &&
      Validators.newPassword(_password.text) == null;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onChanged(String _) => setState(() {
        _emailError = null;
        _passwordError = null;
      });

  Future<void> _register() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    try {
      await auth.signUp(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      // AuthGate уже показує головний екран — закриваємо екрани входу/реєстрації.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      switch (e.type) {
        case AuthErrorType.emailInUse:
        case AuthErrorType.invalidEmail:
          setState(() => _emailError = e.message);
        case AuthErrorType.weakPassword:
          setState(() => _passwordError = e.message);
        default:
          AppSnackbar.show(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    return AppScreenScaffold(
      title: 'Реєстрація',
      footer: ActionFooter(
        primaryLabel: 'Зареєструватися',
        onPrimary: _isValid ? _register : null,
        isLoading: _loading,
        secondaryLabel: 'Вже є акаунт? Увійти',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: "Ім'я *",
              controller: _name,
              enabled: !_loading,
              textInputAction: TextInputAction.next,
              validator: Validators.name,
              onChanged: _onChanged,
            ),
            AppTextField(
              label: 'Електронна пошта *',
              controller: _email,
              enabled: !_loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
              errorText: _emailError,
              onChanged: _onChanged,
            ),
            AppTextField(
              label: 'Пароль *',
              controller: _password,
              enabled: !_loading,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: Validators.newPassword,
              errorText: _passwordError,
              helperText: 'Щонайменше 8 символів',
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
