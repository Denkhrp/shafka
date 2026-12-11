import 'package:firebase_auth/firebase_auth.dart';

import 'auth_failure.dart';

/// Уся взаємодія з Firebase Auth зосереджена тут.
/// Методи кидають [AuthFailure] із зрозумілим користувачу повідомленням.
class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Потік користувача: вхід, вихід, відновлення сеансу та оновлення профілю.
  Stream<User?> userChanges() => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Надсилає лист для скидання пароля. «user-not-found» не розкриваємо
  /// користувачу (захист від перебору адрес) — показуємо однаковий успіх.
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return;
      throw AuthFailure.fromCode(e.code);
    }
  }

  /// Зміна пароля з повторною автентифікацією поточним паролем.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthFailure(AuthErrorType.requiresRecentLogin,
          'З міркувань безпеки потрібно увійти в акаунт повторно.');
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'invalid-login-credentials') {
        throw const AuthFailure(
            AuthErrorType.wrongCurrentPassword, 'Невірний поточний пароль.');
      }
      throw AuthFailure.fromCode(e.code);
    }
    try {
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }

  /// Оновлення імені та/або фото (HTTPS-посилання). Порожній рядок/null для фото = прибрати.
  Future<void> updateProfile({
    required String displayName,
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(AuthErrorType.requiresRecentLogin,
          'З міркувань безпеки потрібно увійти в акаунт повторно.');
    }
    try {
      await user.updateDisplayName(displayName.trim());
      await user.updatePhotoURL(photoUrl);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }
}
