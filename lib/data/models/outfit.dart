import 'package:cloud_firestore/cloud_firestore.dart';

/// Комплект — документ колекції `outfits` (посилання на речі — масив id).
class Outfit {
  const Outfit({
    required this.id,
    required this.name,
    required this.itemIds,
    required this.ownerId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final List<String> itemIds;
  final String ownerId;
  final DateTime createdAt;

  Outfit copyWith({String? name, List<String>? itemIds}) => Outfit(
        id: id,
        ownerId: ownerId,
        createdAt: createdAt,
        name: name ?? this.name,
        itemIds: itemIds ?? this.itemIds,
      );

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'itemIds': itemIds,
        'ownerId': ownerId,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory Outfit.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final created = d['createdAt'];
    return Outfit(
      id: doc.id,
      name: d['name'] as String? ?? '',
      itemIds: List<String>.from(d['itemIds'] as List? ?? const []),
      ownerId: d['ownerId'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}
