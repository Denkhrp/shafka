import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../core/services/analytics_service.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/users_repository.dart';
import '../features/auth/data/auth_repository.dart';
import 'safe_notifier.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Стан реєстрації та входу (ЛР5, п. 3.1).
/// Методи кидають [AuthFailure] — екрани показують помилку біля поля чи у snackbar.
/// Поки триває запит, [isBusy] == true (кнопки показують спінер).
class AuthProvider extends SafeNotifier {
  AuthProvider(this._repo, this._users) {
    _user = _repo.currentUser;
    _status = _user == null ? AuthStatus.unknown : AuthStatus.authenticated;
    _sub = _repo.userChanges().listen((user) {
      _user = user;
      _status =
          user == null ? AuthStatus.unauthenticated : AuthStatus.authenticated;
      notifyListeners();
    });
  }

  final AuthRepository _repo;
  final UsersRepository _users;
  StreamSubscription<User?>? _sub;

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _busy = false;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get uid => _user?.uid;
  bool get isBusy => _busy;

  Future<T> _guard<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        await _repo.signIn(email: email, password: password);
        await AnalyticsService.logLogin(_repo.currentUser?.uid);
      });

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard(() async {
        await _repo.signUp(name: name, email: email, password: password);
        final user = _repo.currentUser;
        if (user != null) {
          // Профіль у Firestore (колекція users). Збій запису не скасовує реєстрацію:
          // ProfileProvider тимчасово покаже дані з Firebase Authentication.
          try {
            await _users.saveProfile(UserProfile(
              uid: user.uid,
              name: name.trim(),
              email: email.trim(),
              createdAt: user.metadata.creationTime ?? DateTime.now(),
            ));
          } catch (_) {}
        }
        await AnalyticsService.logSignUp(user?.uid);
      });

  Future<void> sendPasswordReset(String email) => _guard(() async {
        await _repo.sendPasswordResetEmail(email: email);
        await AnalyticsService.logPasswordResetRequested();
      });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _guard(() async {
        await _repo.changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
        await AnalyticsService.logPasswordChanged();
      });

  Future<void> signOut() async {
    await AnalyticsService.logLogout();
    await _repo.signOut(); // потік userChanges переведе стан у unauthenticated
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
