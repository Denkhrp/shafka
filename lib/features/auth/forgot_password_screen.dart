import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/widgets.dart';
import '../../state/auth_provider.dart';
import 'data/auth_failure.dart';

/// Відновлення пароля (ФВ-3): лист надсилає Firebase Auth.
/// Повторне надсилання заблоковано на 30 с.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _cooldownSeconds = 30;

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  Timer? _timer;
  bool _sent = false;
  int _secondsLeft = 0;
  String? _emailError;

  bool get _loading => context.read<AuthProvider>().isBusy;

  bool get _isValid => Validators.email(_email.text) == null;

  @override
  void dispose() {
    _timer?.cancel();
    _email.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _send() async {
    if (_loading || _secondsLeft > 0) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    setState(() => _emailError = null);
    try {
      await auth.sendPasswordReset(_email.text);
      if (!mounted) return;
      setState(() => _sent = true);
      _startCooldown();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      if (e.type == AuthErrorType.invalidEmail) {
        setState(() => _emailError = e.message);
      } else {
        AppSnackbar.show(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AuthProvider>();
    final blocked = _secondsLeft > 0;
    final label = !_sent
        ? 'Надіслати посилання'
        : blocked
            ? 'Надіслати ще раз ($_secondsLeft с)'
            : 'Надіслати ще раз';

    return AppScreenScaffold(
      title: 'Відновлення пароля',
      footer: ActionFooter(
        primaryLabel: label,
        onPrimary: (_isValid && !blocked) ? _send : null,
        isLoading: _loading,
        secondaryLabel: 'Повернутися до входу',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                  color: AppColors.primaryContainer, shape: BoxShape.circle),
              child: const Icon(Icons.lock, size: 30, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text('Забули пароль?', style: AppText.title),
            const SizedBox(height: 12),
            const Text(
              'Введіть адресу електронної пошти. Ми надішлемо посилання для створення нового пароля.',
              textAlign: TextAlign.center,
              style: AppText.body,
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Електронна пошта *',
              controller: _email,
              enabled: !_loading,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              errorText: _emailError,
              onChanged: (_) => setState(() => _emailError = null),
            ),
            const SizedBox(height: 8),
            if (_sent)
              const InfoBanner(
                title: 'Лист надіслано.',
                message: 'Перевірте також папку «Спам».',
              ),
          ],
        ),
      ),
    );
  }
}
