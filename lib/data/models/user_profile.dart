import 'package:cloud_firestore/cloud_firestore.dart';

/// Профіль користувача — документ `users/{uid}`.
/// Пароль зберігає Firebase Authentication (хеш), у Firestore його немає.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.photoPath,
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String? photoPath; // шлях файлу в Supabase Storage
  final DateTime? createdAt; // дата реєстрації

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'email': email,
        'photoUrl': photoUrl,
        'photoPath': photoPath,
        'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
      };

  factory UserProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final created = d['createdAt'];
    return UserProfile(
      uid: doc.id,
      name: d['name'] as String? ?? '',
      email: d['email'] as String? ?? '',
      photoUrl: d['photoUrl'] as String?,
      photoPath: d['photoPath'] as String?,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }
}
