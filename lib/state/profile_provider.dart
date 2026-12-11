import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../core/services/analytics_service.dart';
import '../core/utils/user_text.dart';
import '../data/models/user_profile.dart';
import '../features/auth/data/auth_repository.dart';
import 'safe_notifier.dart';

/// Завантаження та редагування даних профілю (ЛР5, п. 3.2).
/// Профіль береться з Firebase Auth; зміни приходять через потік userChanges.
class ProfileProvider extends SafeNotifier {
  ProfileProvider(this._repo) {
    _profile = _map(_repo.currentUser);
    _isLoading = _profile == null; // чекаємо перший елемент потоку
    _sub = _repo.userChanges().listen((user) {
      _profile = _map(user);
      _isLoading = false;
      notifyListeners();
    });
  }

  final AuthRepository _repo;
  StreamSubscription<User?>? _sub;

  UserProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  /// Перше слово імені для привітання: «Привіт, Олено!».
  String get firstName => (_profile?.name ?? '').split(' ').first;

  static UserProfile? _map(User? user) {
    if (user == null) return null;
    return UserProfile(
      uid: user.uid,
      name: displayNameOf(user),
      email: user.email ?? '',
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime,
    );
  }

  /// Оновлює ім'я та фото. Кидає [AuthFailure] при помилці.
  Future<void> updateProfile({required String name, String? photoUrl}) async {
    _isSaving = true;
    notifyListeners();
    try {
      await _repo.updateProfile(displayName: name, photoUrl: photoUrl);
      _profile = _map(_repo.currentUser);
      await AnalyticsService.logProfileUpdated();
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
