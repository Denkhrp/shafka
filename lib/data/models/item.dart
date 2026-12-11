import '../../core/widgets/clothing_silhouette.dart';
import 'category.dart';

/// Річ гардероба. Фото — одне (Firebase Storage); до інтеграції зі сховищем
/// використовується силует [silhouette] на пастельному фоні.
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
  final List<String> seasons;
  final String notes;

  Category get category => Category.byId(categoryId);

  Item copyWith({
    String? name,
    String? categoryId,
    String? color,
    ClothingType? silhouette,
    String? photoUrl,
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
        photoUrl: photoUrl ?? this.photoUrl,
        seasons: seasons ?? this.seasons,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'color': color,
        'ownerId': ownerId,
        'createdAt': createdAt.toIso8601String(),
        'silhouette': silhouette.name,
        'photoUrl': photoUrl,
        'seasons': seasons,
        'notes': notes,
      };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json['id'] as String,
        name: json['name'] as String,
        categoryId: json['categoryId'] as String,
        color: json['color'] as String? ?? '',
        ownerId: json['ownerId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        silhouette: ClothingType.values.firstWhere(
          (t) => t.name == json['silhouette'],
          orElse: () => ClothingType.sweater,
        ),
        photoUrl: json['photoUrl'] as String?,
        seasons: List<String>.from(json['seasons'] as List? ?? const []),
        notes: json['notes'] as String? ?? '',
      );
}
