import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item.dart';
import 'firestore_helpers.dart';

/// Речі гардероба (колекція `items`).
abstract class ItemsRepository {
  /// Потік речей власника; оновлюється в реальному часі.
  Stream<List<Item>> watchItems(String ownerId);

  Future<List<Item>> getItems(String ownerId);

  /// Новий ідентифікатор документа (щоб знати id до запису).
  String newId();

  Future<void> addItem(Item item);
  Future<void> updateItem(Item item);
  Future<void> deleteItem(String id);
}

class FirestoreItemsRepository implements ItemsRepository {
  FirestoreItemsRepository([FirebaseFirestore? db])
      : _col = (db ?? FirebaseFirestore.instance).collection('items');

  final CollectionReference<Map<String, dynamic>> _col;

  Query<Map<String, dynamic>> _mine(String ownerId) =>
      _col.where('ownerId', isEqualTo: ownerId);

  // Сортуємо на клієнті: where + orderBy вимагали б складеного індексу.
  List<Item> _toItems(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map(Item.fromFirestore).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<Item>> watchItems(String ownerId) =>
      _mine(ownerId).snapshots().map(_toItems);

  @override
  Future<List<Item>> getItems(String ownerId) async =>
      _toItems(await _mine(ownerId).get());

  @override
  String newId() => _col.doc().id;

  @override
  Future<void> addItem(Item item) =>
      offlineTolerant(_col.doc(item.id).set(item.toFirestore()));

  @override
  Future<void> updateItem(Item item) =>
      offlineTolerant(_col.doc(item.id).set(item.toFirestore()));

  @override
  Future<void> deleteItem(String id) => offlineTolerant(_col.doc(id).delete());
}
