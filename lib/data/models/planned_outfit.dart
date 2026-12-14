import 'package:cloud_firestore/cloud_firestore.dart';

/// Запланований образ — документ колекції `plannedOutfits`.
/// Ідентифікатор `<uid>_<yyyy-MM-dd>` гарантує: на один день — один запис.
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

  Map<String, dynamic> toFirestore() => {
        'date': Timestamp.fromDate(date),
        'outfitId': outfitId,
        'ownerId': ownerId,
      };

  factory PlannedOutfit.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final ts = d['date'];
    final date = ts is Timestamp ? ts.toDate() : DateTime.now();
    return PlannedOutfit(
      id: doc.id,
      date: DateTime(date.year, date.month, date.day),
      outfitId: d['outfitId'] as String? ?? '',
      ownerId: d['ownerId'] as String? ?? '',
    );
  }
}
