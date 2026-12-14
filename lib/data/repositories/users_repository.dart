import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import 'firestore_helpers.dart';

/// Профілі користувачів (колекція `users`, id документа = uid).
abstract class UsersRepository {
  /// null, якщо документа ще немає (наприклад, акаунт створено в ЛР4).
  Stream<UserProfile?> watchProfile(String uid);
  Future<void> saveProfile(UserProfile profile);
}

class FirestoreUsersRepository implements UsersRepository {
  FirestoreUsersRepository([FirebaseFirestore? db])
      : _col = (db ?? FirebaseFirestore.instance).collection('users');

  final CollectionReference<Map<String, dynamic>> _col;

  @override
  Stream<UserProfile?> watchProfile(String uid) => _col
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? UserProfile.fromFirestore(d) : null);

  @override
  Future<void> saveProfile(UserProfile profile) => offlineTolerant(
      _col.doc(profile.uid).set(profile.toFirestore(), SetOptions(merge: true)));
}
