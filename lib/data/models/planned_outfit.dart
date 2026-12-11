/// Запланований образ: на один день — один запис.
class PlannedOutfit {
  const PlannedOutfit({
    required this.id,
    required this.date,
    required this.outfitId,
    required this.ownerId,
  });

  final String id;
  final DateTime date; // лише дата, без часу
  final String outfitId;
  final String ownerId;

  PlannedOutfit copyWith({String? outfitId}) => PlannedOutfit(
        id: id,
        date: date,
        ownerId: ownerId,
        outfitId: outfitId ?? this.outfitId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'outfitId': outfitId,
        'ownerId': ownerId,
      };

  factory PlannedOutfit.fromJson(Map<String, dynamic> json) {
    final d = DateTime.parse(json['date'] as String);
    return PlannedOutfit(
      id: json['id'] as String,
      date: DateTime(d.year, d.month, d.day),
      outfitId: json['outfitId'] as String,
      ownerId: json['ownerId'] as String,
    );
  }
}
