import '../../core/widgets/clothing_silhouette.dart';

/// Категорія речі — фіксований довідник (локально в застосунку).
/// Однакові назви у фільтрах, картках і формах.
class Category {
  const Category(this.id, this.name, this.silhouettes);

  final String id;
  final String name;

  /// Допустимі силуети-заглушки (поки немає реального фото).
  final List<ClothingType> silhouettes;

  static const top = Category('top', 'Верх',
      [ClothingType.sweater, ClothingType.shirt, ClothingType.jacket]);
  static const bottom =
      Category('bottom', 'Низ', [ClothingType.trousers, ClothingType.skirt]);
  static const dresses = Category('dresses', 'Сукні', [ClothingType.dress]);
  static const shoes = Category('shoes', 'Взуття', [ClothingType.sneaker]);
  static const accessories =
      Category('accessories', 'Аксесуари', [ClothingType.scarf]);

  static const all = [top, bottom, dresses, shoes, accessories];

  static Category? tryById(String? id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static Category byId(String id) => tryById(id) ?? top;

  /// Силует для категорії: лишає поточний, якщо він їй підходить.
  ClothingType silhouetteFor([ClothingType? current]) =>
      (current != null && silhouettes.contains(current))
          ? current
          : silhouettes.first;
}

/// Доступні сезони для речі.
const kSeasons = ['Весна', 'Літо', 'Осінь', 'Зима'];
