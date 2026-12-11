import '../core/utils/formatters.dart';
import '../core/widgets/clothing_silhouette.dart';
import 'models/category.dart';
import 'models/item.dart';
import 'models/outfit.dart';
import 'models/planned_outfit.dart';

/// Hardcoded-дані для першого запуску (до інтеграції з Firestore).
class SeedData {
  SeedData._();

  static List<Item> items(String ownerId) {
    final now = DateTime.now();
    Item make(int daysAgo, String id, String name, Category c, ClothingType t,
            String color, List<String> seasons, String notes) =>
        Item(
          id: id,
          name: name,
          categoryId: c.id,
          color: color,
          ownerId: ownerId,
          createdAt: now.subtract(Duration(days: daysAgo)),
          silhouette: t,
          seasons: seasons,
          notes: notes,
        );

    return [
      make(0, 'seed_sweater', 'Светр бежевий', Category.top,
          ClothingType.sweater, 'Бежевий', ['Осінь', 'Весна'], 'М\u2019який базовий светр'),
      make(1, 'seed_jeans', 'Джинси', Category.bottom, ClothingType.trousers,
          'Синій', ['Весна', 'Осінь'], 'Прямий крій'),
      make(2, 'seed_sneakers', 'Кросівки', Category.shoes, ClothingType.sneaker,
          'Білий', ['Весна', 'Літо', 'Осінь'], ''),
      make(3, 'seed_jacket', 'Куртка', Category.top, ClothingType.jacket,
          'Зелений', ['Осінь', 'Зима'], 'Легка демісезонна'),
      make(4, 'seed_dress', 'Сукня', Category.dresses, ClothingType.dress,
          'Рожевий', ['Літо', 'Весна'], ''),
      make(5, 'seed_scarf', 'Шарф', Category.accessories, ClothingType.scarf,
          'Бежевий', ['Осінь', 'Зима'], 'Вовняний'),
      make(6, 'seed_shirt', 'Сорочка', Category.top, ClothingType.shirt,
          'Блакитний', ['Весна', 'Літо'], 'Бавовна'),
      make(7, 'seed_skirt', 'Спідниця', Category.bottom, ClothingType.skirt,
          'Фіолетовий', ['Літо', 'Весна'], ''),
    ];
  }

  static List<Outfit> outfits(String ownerId) {
    final now = DateTime.now();
    Outfit make(int daysAgo, String id, String name, List<String> ids) => Outfit(
          id: id,
          name: name,
          itemIds: ids,
          ownerId: ownerId,
          createdAt: now.subtract(Duration(days: daysAgo)),
        );

    return [
      make(0, 'seed_outfit_park', 'Прогулянка в парку',
          ['seed_sweater', 'seed_jeans', 'seed_sneakers']),
      make(1, 'seed_outfit_work', 'Робочий день',
          ['seed_shirt', 'seed_jeans', 'seed_scarf']),
      make(2, 'seed_outfit_city', 'Зустріч у місті',
          ['seed_sweater', 'seed_jeans', 'seed_jacket']),
      make(3, 'seed_outfit_weekend', 'Вихідні',
          ['seed_sweater', 'seed_jeans', 'seed_sneakers']),
    ];
  }

  /// Заплановані образи навколо сьогоднішнього дня (щоб у календарі були крапки).
  static List<PlannedOutfit> planned(String ownerId) {
    final today = dateOnly(DateTime.now());
    const plan = {
      -4: 'seed_outfit_work',
      -2: 'seed_outfit_city',
      0: 'seed_outfit_park',
      2: 'seed_outfit_weekend',
      3: 'seed_outfit_work',
      6: 'seed_outfit_city',
      9: 'seed_outfit_park',
    };
    return [
      for (final e in plan.entries)
        PlannedOutfit(
          id: 'seed_plan_${e.key}',
          date: DateTime(today.year, today.month, today.day + e.key),
          outfitId: e.value,
          ownerId: ownerId,
        ),
    ];
  }
}
