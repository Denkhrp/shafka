import 'dart:math';

import '../core/widgets/clothing_silhouette.dart';
import '../data/models/category.dart';
import '../data/models/item.dart';
import '../data/models/weather.dart';

/// Підбір образу з речей гардероба. Детермінований для однакового [seed];
/// «Інший варіант» просто збільшує seed.
class OutfitSuggester {
  OutfitSuggester._();

  static List<Item> suggest({
    required List<Item> items,
    required int seed,
    Weather? weather, // null — випадковий підбір без урахування погоди
  }) {
    final rnd = Random(seed);

    Item? pick(Iterable<Item> pool) {
      final list = pool.toList();
      return list.isEmpty ? null : list[rnd.nextInt(list.length)];
    }

    bool isJacket(Item i) => i.silhouette == ClothingType.jacket;
    List<Item> inCategory(Category c) =>
        items.where((i) => i.categoryId == c.id).toList();

    final tops = inCategory(Category.top).where((i) => !isJacket(i));
    final jackets = items.where(isJacket);
    final bottoms = inCategory(Category.bottom);
    final dresses = inCategory(Category.dresses);
    final shoes = inCategory(Category.shoes);
    final accessories = inCategory(Category.accessories);

    final result = <Item?>[];
    final useDress = dresses.isNotEmpty && weather == null && rnd.nextInt(4) == 0;
    if (useDress) {
      result.add(pick(dresses));
    } else {
      result..add(pick(tops))..add(pick(bottoms));
    }
    result.add(pick(shoes));

    if (weather != null) {
      final t = weather.temperature;
      if (t < 16 || weather.hasPrecipitation) result.add(pick(jackets));
      if (t < 8) result.add(pick(accessories));
    }
    return result.whereType<Item>().toList();
  }
}
