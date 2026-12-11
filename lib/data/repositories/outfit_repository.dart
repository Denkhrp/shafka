import '../local/local_collection.dart';
import '../local/local_storage.dart';
import '../models/outfit.dart';
import '../seed_data.dart';

/// Комплекти: локальний кеш + hardcoded seed.
class OutfitRepository {
  OutfitRepository(LocalStorage storage)
      : _local = LocalCollection<Outfit>(
          storage: storage,
          name: 'outfits',
          fromJson: Outfit.fromJson,
          toJson: (o) => o.toJson(),
        );

  final LocalCollection<Outfit> _local;

  Future<List<Outfit>> fetchAll(String ownerId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final cached = _local.read(ownerId);
    if (cached != null) return cached;
    final seed = SeedData.outfits(ownerId);
    await _local.write(ownerId, seed);
    return seed;
  }

  Future<void> saveAll(String ownerId, List<Outfit> outfits) =>
      _local.write(ownerId, outfits);
}
