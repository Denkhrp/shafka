import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/widgets/clothing_silhouette.dart';
import 'category.dart';

/// Річ гардероба — документ колекції `items`.
/// Фото одне: [photoUrl] — публічне посилання Supabase Storage,
/// [photoPath] — шлях в bucket (потрібен для видалення файлу).
/// Якщо фото немає, показується силует [silhouette].
class Item {
  const Item({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.color,
    required this.ownerId,
    required this.createdAt,
    required this.silhouette,
    this.photoUrl,
    this.photoPath,
    this.seasons = const [],
    this.notes = '',
  });

  final String id;
  final String name;
  final String categoryId;
  final String color;
  final String ownerId;
  final DateTime createdAt;
  final ClothingType silhouette;
  final String? photoUrl;
  final String? photoPath;
  final List<String> seasons;
  final String notes;

  Category get category => Category.byId(categoryId);
  bool get hasPhoto => photoUrl != null && photoUrl!.isNotEmpty;

  Item copyWith({
    String? name,
    String? categoryId,
    String? color,
    ClothingType? silhouette,
    String? photoUrl,
    String? photoPath,
    bool clearPhoto = false,
    List<String>? seasons,
    String? notes,
  }) =>
      Item(
        id: id,
        ownerId: ownerId,
        createdAt: createdAt,
        name: name ?? this.name,
        categoryId: categoryId ?? this.categoryId,
        color: color ?? this.color,
        silhouette: silhouette ?? this.silhouette,
        photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
        photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
        seasons: seasons ?? this.seasons,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'categoryId': categoryId,
        'color': color,
        'ownerId': ownerId,
        'createdAt': Timestamp.fromDate(createdAt),
        'silhouette': silhouette.name,
        'photoUrl': photoUrl,
        'photoPath': photoPath,
        'seasons': seasons,
        'notes': notes,
      };

  factory Item.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final created = d['createdAt'];
    return Item(
      id: doc.id,
      name: d['name'] as String? ?? '',
      categoryId: d['categoryId'] as String? ?? Category.top.id,
      color: d['color'] as String? ?? '',
      ownerId: d['ownerId'] as String? ?? '',
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
      silhouette: ClothingType.values.firstWhere(
        (t) => t.name == d['silhouette'],
        orElse: () => ClothingType.sweater,
      ),
      photoUrl: d['photoUrl'] as String?,
      photoPath: d['photoPath'] as String?,
      seasons: List<String>.from(d['seasons'] as List? ?? const []),
      notes: d['notes'] as String? ?? '',
    );
  }
}
