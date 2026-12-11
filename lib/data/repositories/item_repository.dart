import '../local/local_collection.dart';
import '../local/local_storage.dart';
import '../models/item.dart';
import '../seed_data.dart';

/// Речі гардероба. Зараз — локальний кеш + hardcoded seed;
/// пізніше тут з'явиться Firestore (інтерфейс провайдерів не зміниться).
class ItemRepository {
  ItemRepository(LocalStorage storage)
      : _local = LocalCollection<Item>(
          storage: storage,
          name: 'items',
          fromJson: Item.fromJson,
          toJson: (i) => i.toJson(),
        );

  final LocalCollection<Item> _local;

  Future<List<Item>> fetchAll(String ownerId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300)); // імітація мережі
    final cached = _local.read(ownerId);
    if (cached != null) return cached;
    final seed = SeedData.items(ownerId);
    await _local.write(ownerId, seed);
    return seed;
  }

  Future<void> saveAll(String ownerId, List<Item> items) =>
      _local.write(ownerId, items);
}
