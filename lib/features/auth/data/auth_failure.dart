enum AuthErrorType {
  invalidCredentials,
  wrongCurrentPassword,
  emailInUse,
  weakPassword,
  invalidEmail,
  userDisabled,
  tooManyRequests,
  network,
  requiresRecentLogin,
  unknown,
}

/// Помилка авторизації з готовим повідомленням для користувача.
class AuthFailure implements Exception {
  const AuthFailure(this.type, this.message);

  final AuthErrorType type;
  final String message;

  factory AuthFailure.fromCode(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'wrong-password':
      case 'user-not-found':
        return const AuthFailure(AuthErrorType.invalidCredentials,
            'Невірна пошта або пароль. Спробуйте ще раз.');
      case 'email-already-in-use':
        return const AuthFailure(AuthErrorType.emailInUse,
            'Ця електронна адреса вже використовується.');
      case 'weak-password':
        return const AuthFailure(AuthErrorType.weakPassword,
            'Занадто слабкий пароль. Використайте щонайменше 8 символів.');
      case 'invalid-email':
        return const AuthFailure(
            AuthErrorType.invalidEmail, 'Некоректна адреса електронної пошти.');
      case 'user-disabled':
        return const AuthFailure(
            AuthErrorType.userDisabled, 'Цей обліковий запис заблоковано.');
      case 'too-many-requests':
        return const AuthFailure(AuthErrorType.tooManyRequests,
            'Забагато спроб. Спробуйте пізніше.');
      case 'network-request-failed':
        return const AuthFailure(AuthErrorType.network,
            'Немає з’єднання з мережею. Перевірте інтернет і спробуйте ще раз.');
      case 'requires-recent-login':
        return const AuthFailure(AuthErrorType.requiresRecentLogin,
            'З міркувань безпеки потрібно увійти в акаунт повторно.');
      default:
        return const AuthFailure(
            AuthErrorType.unknown, 'Сталася помилка. Спробуйте ще раз.');
    }
  }

  @override
  String toString() => 'AuthFailure($type): $message';
}
