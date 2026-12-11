/// Валідатори для FormField / AppTextField. Повертають текст помилки або null.
class Validators {
  Validators._();

  static final _emailRegExp = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  static String? name(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return "Введіть ім'я";
    if (s.length < 2) return "Ім'я має містити щонайменше 2 символи";
    if (s.length > 50) return "Ім'я має містити не більше 50 символів";
    return null;
  }

  static String? email(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Введіть електронну пошту';
    if (!_emailRegExp.hasMatch(s)) {
      return 'Некоректна адреса. Приклад: name@example.com';
    }
    return null;
  }

  /// Для реєстрації та нового пароля.
  static String? newPassword(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Введіть пароль';
    if (s.length < 8) return 'Пароль має містити щонайменше 8 символів';
    return null;
  }

  /// Для входу: лише обов'язковість (формат перевіряє Firebase).
  static String? requiredPassword(String? v) =>
      (v == null || v.isEmpty) ? 'Введіть пароль' : null;

  static String? Function(String?) confirm(String Function() original) {
    return (v) {
      if (v == null || v.isEmpty) return 'Повторіть новий пароль';
      if (v != original()) return 'Паролі не збігаються. Введіть той самий пароль';
      return null;
    };
  }
}
