import '../local/local_collection.dart';
import '../local/local_storage.dart';
import '../models/planned_outfit.dart';
import '../seed_data.dart';

/// Заплановані образи: локальний кеш + hardcoded seed.
class PlannedOutfitRepository {
  PlannedOutfitRepository(LocalStorage storage)
      : _local = LocalCollection<PlannedOutfit>(
          storage: storage,
          name: 'planned',
          fromJson: PlannedOutfit.fromJson,
          toJson: (p) => p.toJson(),
        );

  final LocalCollection<PlannedOutfit> _local;

  Future<List<PlannedOutfit>> fetchAll(String ownerId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final cached = _local.read(ownerId);
    if (cached != null) return cached;
    final seed = SeedData.planned(ownerId);
    await _local.write(ownerId, seed);
    return seed;
  }

  Future<void> saveAll(String ownerId, List<PlannedOutfit> planned) =>
      _local.write(ownerId, planned);
}
