import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/formatters.dart';
import '../models/planned_outfit.dart';
import 'firestore_helpers.dart';

/// Заплановані образи (колекція `plannedOutfits`), на день — один документ.
abstract class PlannedOutfitsRepository {
  Stream<List<PlannedOutfit>> watchPlanned(String ownerId);
  Future<void> setPlan(PlannedOutfit plan);
  Future<void> deletePlan(String id);
  Future<void> deleteMany(List<String> ids);
}

class FirestorePlannedOutfitsRepository implements PlannedOutfitsRepository {
  FirestorePlannedOutfitsRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('plannedOutfits');

  /// Ідентифікатор документа: `<uid>_<yyyy-MM-dd>`.
  static String idFor(String ownerId, DateTime date) =>
      '${ownerId}_${dateKey(date)}';

  @override
  Stream<List<PlannedOutfit>> watchPlanned(String ownerId) => _col
      .where('ownerId', isEqualTo: ownerId)
      .snapshots()
      .map((s) => s.docs.map(PlannedOutfit.fromFirestore).toList());

  @override
  Future<void> setPlan(PlannedOutfit plan) =>
      offlineTolerant(_col.doc(plan.id).set(plan.toFirestore()));

  @override
  Future<void> deletePlan(String id) => offlineTolerant(_col.doc(id).delete());

  @override
  Future<void> deleteMany(List<String> ids) {
    final batch = _db.batch();
    for (final id in ids) {
      batch.delete(_col.doc(id));
    }
    return offlineTolerant(batch.commit());
  }
}
