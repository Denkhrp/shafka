import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../state/auth_provider.dart';
import 'data/auth_failure.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

/// Вхід (ФВ-2): Form + валідація, стан завантаження, помилка біля поля пароля.
/// Після успіху AuthGate сам відкриває головний екран.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _passwordError;

  /// Стан «запит триває» живе в AuthProvider.
  bool get _loading => context.read<AuthProvider>().isBusy;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    setState(() => _passwordError = null);
    try {
      await auth.signIn(email: _email.text, password: _password.text);
      // Успіх: AuthGate замінить цей екран на головний.
    } on AuthFailure catch (e) {
      if (!mounted) return;
      if (e.type == AuthErrorType.invalidCredentials) {
        setState(() => _passwordError = e.message);
      } else {
        AppSnackbar.show(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>(); // перебудова при зміні isBusy
    return AppScreenScaffold(
      topPadding: 24,
      footer: ActionFooter(
        primaryLabel: 'Увійти',
        onPrimary: _login,
        isLoading: _loading,
        secondaryLabel: 'Немає акаунту? Зареєструватися',
        onSecondary: () => Navigator.of(context).push(
          MaterialPageRoute(
            settings: const RouteSettings(name: 'register'),
            builder: (_) => const RegisterScreen(),
          ),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 64),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.checkroom_outlined,
                  size: 38, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            const Text('Шафка',
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    height: 1.25)),
            const SizedBox(height: 4),
            const Text('Плануй образи легко',
                style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 42),
            AppTextField(
              label: 'Електронна пошта',
              controller: _email,
              enabled: !_loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
              onChanged: (_) {
                if (_passwordError != null) setState(() => _passwordError = null);
              },
            ),
            AppTextField(
              label: 'Пароль',
              controller: _password,
              enabled: !_loading,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: Validators.requiredPassword,
              errorText: _passwordError,
              onChanged: (_) {
                if (_passwordError != null) setState(() => _passwordError = null);
              },
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: GestureDetector(
                  onTap: _loading
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(
                            settings: const RouteSettings(name: 'forgot_password'),
                            builder: (_) => const ForgotPasswordScreen(),
                          )),
                  child: Text('Забули пароль?',
                      style: AppText.button.copyWith(color: AppColors.primary)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
