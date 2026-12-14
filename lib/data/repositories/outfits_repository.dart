import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/outfit.dart';
import 'firestore_helpers.dart';

/// Комплекти (колекція `outfits`).
abstract class OutfitsRepository {
  Stream<List<Outfit>> watchOutfits(String ownerId);
  String newId();
  Future<void> addOutfit(Outfit outfit);
  Future<void> updateOutfit(Outfit outfit);

  /// Атомарне оновлення кількох комплектів (видалення речі з усіх комплектів).
  Future<void> updateMany(List<Outfit> outfits);

  Future<void> deleteOutfit(String id);
}

class FirestoreOutfitsRepository implements OutfitsRepository {
  FirestoreOutfitsRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('outfits');

  @override
  Stream<List<Outfit>> watchOutfits(String ownerId) => _col
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map((s) => s.docs.map(Outfit.fromFirestore).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  String newId() => _col.doc().id;

  @override
  Future<void> addOutfit(Outfit outfit) =>
      offlineTolerant(_col.doc(outfit.id).set(outfit.toFirestore()));

  @override
  Future<void> updateOutfit(Outfit outfit) =>
      offlineTolerant(_col.doc(outfit.id).set(outfit.toFirestore()));

  @override
  Future<void> updateMany(List<Outfit> outfits) {
    final batch = _db.batch();
    for (final o in outfits) {
      batch.set(_col.doc(o.id), o.toFirestore());
    }
    return offlineTolerant(batch.commit());
  }

  @override
  Future<void> deleteOutfit(String id) => offlineTolerant(_col.doc(id).delete());
}
