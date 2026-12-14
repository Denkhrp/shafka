import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../core/services/analytics_service.dart';
import '../core/utils/user_text.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/photo_storage_repository.dart';
import '../data/repositories/users_repository.dart';
import '../features/auth/data/auth_repository.dart';
import 'safe_notifier.dart';

/// Завантаження та редагування профілю: дані з Firebase Authentication
/// доповнюються документом `users/{uid}` (Firestore); фото — Supabase Storage.
class ProfileProvider extends SafeNotifier {
  ProfileProvider(this._auth, this._users, this._photos) {
    _authUser = _auth.currentUser;
    _watch(_authUser);
    _rebuild();
    _isLoading = _authUser == null;
    _userSub = _auth.userChanges().listen((user) {
      _authUser = user;
      _watch(user);
      _isLoading = false;
      _rebuild();
    });
  }

  final AuthRepository _auth;
  final UsersRepository _users;
  final PhotoStorageRepository _photos;

  StreamSubscription<User?>? _userSub;
  StreamSubscription<UserProfile?>? _docSub;
  User? _authUser;
  UserProfile? _doc;
  String? _watchedUid;

  UserProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  /// Перше слово імені для привітання: «Привіт, Олено!».
  String get firstName => (_profile?.name ?? '').split(' ').first;

  void _watch(User? user) {
    if (user?.uid == _watchedUid) return;
    _docSub?.cancel();
    _docSub = null;
    _doc = null;
    _watchedUid = user?.uid;
    if (user == null) return;
    _docSub = _users.watchProfile(user.uid).listen((doc) {
      _doc = doc;
      _rebuild();
    }, onError: (Object _) {});
  }

  void _rebuild() {
    final user = _authUser;
    if (user == null) {
      _profile = null;
    } else {
      final doc = _doc;
      _profile = UserProfile(
        uid: user.uid,
        name: (doc != null && doc.name.isNotEmpty) ? doc.name : displayNameOf(user),
        email: user.email ?? doc?.email ?? '',
        photoUrl: doc?.photoUrl ?? user.photoURL,
        photoPath: doc?.photoPath,
        createdAt: doc?.createdAt ?? user.metadata.creationTime,
      );
    }
    notifyListeners();
  }

  /// Оновлює ім'я та фото. Кидає [AuthFailure] або [PhotoStorageException].
  Future<void> updateProfile({
    required String name,
    PickedPhoto? newPhoto,
    bool removePhoto = false,
  }) async {
    final current = _profile;
    if (current == null || _isSaving) return;
    _isSaving = true;
    notifyListeners();
    UploadedPhoto? uploaded;
    try {
      var url = current.photoUrl;
      var path = current.photoPath;
      if (newPhoto != null) {
        uploaded = await _photos.upload(
            ownerId: current.uid, folder: 'avatars', photo: newPhoto);
        url = uploaded.url;
        path = uploaded.path;
      } else if (removePhoto) {
        url = null;
        path = null;
      }

      await _auth.updateProfile(displayName: name, photoUrl: url);
      await _users.saveProfile(UserProfile(
        uid: current.uid,
        name: name.trim(),
        email: current.email,
        photoUrl: url,
        photoPath: path,
        createdAt: current.createdAt,
      ));

      final oldPath = current.photoPath;
      if (oldPath != null && oldPath != path) {
        try {
          await _photos.delete(oldPath);
        } catch (_) {}
      }
      await AnalyticsService.logProfileUpdated();
    } catch (_) {
      if (uploaded != null) {
        try {
          await _photos.delete(uploaded.path);
        } catch (_) {}
      }
      rethrow;
    } finally {
      _isSaving = false;
      _rebuild();
    }
  }

  @override
  void dispose() {
    _userSub?.cancel();
    _docSub?.cancel();
    super.dispose();
  }
}
