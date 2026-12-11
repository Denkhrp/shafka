/// Комплект: перелік посилань на речі гардероба.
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'itemIds': itemIds,
        'ownerId': ownerId,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Outfit.fromJson(Map<String, dynamic> json) => Outfit(
        id: json['id'] as String,
        name: json['name'] as String,
        itemIds: List<String>.from(json['itemIds'] as List? ?? const []),
        ownerId: json['ownerId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
