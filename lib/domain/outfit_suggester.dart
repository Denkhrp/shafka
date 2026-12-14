import 'dart:math';

import '../data/models/category.dart';
import '../data/models/item.dart';
import '../data/models/weather.dart';

/// Результат підбору: речі образу, чого бракує та пояснення (ФВ-9).
class OutfitSuggestion {
  const OutfitSuggestion({
    required this.items,
    required this.missing,
    required this.explanation,
  });

  final List<Item> items;

  /// Категорії, яких бракує для повного образу («Верх», «Взуття»…).
  final List<String> missing;
  final String explanation;

  bool get isComplete => missing.isEmpty && items.isNotEmpty;
  Set<String> get ids => items.map((i) => i.id).toSet();
}

/// Підбір образу за правилами з специфікації (ФВ-9).
class OutfitSuggester {
  OutfitSuggester._();

  /// Сезони для температури: до +5 — зима; +6…+14 — осінь або весна;
  /// +15…+22 — весна, осінь або літо; від +23 — літо.
  static List<String> seasonsFor(double temperature) {
    final t = temperature.round();
    if (t <= 5) return const ['Зима'];
    if (t <= 14) return const ['Осінь', 'Весна'];
    if (t <= 22) return const ['Весна', 'Осінь', 'Літо'];
    return const ['Літо'];
  }

  /// [weather] == null — режим «Випадково» (сезон і погода не враховуються).
  /// [avoid] — склад попереднього варіанта: «Інший варіант» дає іншу комбінацію.
  static OutfitSuggestion suggest({
    required List<Item> items,
    required int seed,
    Weather? weather,
    Set<String>? avoid,
  }) {
    final seasons = weather == null ? null : seasonsFor(weather.temperature);

    // Речі без вказаного сезону вважаються універсальними.
    List<Item> candidates(Category c) => items
        .where((i) =>
            i.categoryId == c.id &&
            (seasons == null ||
                i.seasons.isEmpty ||
                i.seasons.any(seasons.contains)))
        .toList();

    final tops = candidates(Category.top);
    final bottoms = candidates(Category.bottom);
    final dresses = candidates(Category.dresses);
    final shoes = candidates(Category.shoes);
    final accessories = candidates(Category.accessories);

    final needAccessory =
        weather != null && (weather.temperature.round() <= 10 || weather.hasPrecipitation);

    // Чого бракує.
    final missing = <String>[];
    final hasPair = tops.isNotEmpty && bottoms.isNotEmpty;
    if (!hasPair && dresses.isEmpty) {
      if (tops.isEmpty) missing.add(Category.top.name);
      if (bottoms.isEmpty) missing.add(Category.bottom.name);
    }
    if (shoes.isEmpty) missing.add(Category.shoes.name);

    List<Item> build(Random rnd) {
      T pick<T>(List<T> list) => list[rnd.nextInt(list.length)];
      final result = <Item>[];
      final useDress =
          dresses.isNotEmpty && (!hasPair || rnd.nextInt(3) == 0);
      if (useDress) {
        result.add(pick(dresses));
      } else if (hasPair) {
        result..add(pick(tops))..add(pick(bottoms));
      }
      if (shoes.isNotEmpty) result.add(pick(shoes));
      if (needAccessory && accessories.isNotEmpty) result.add(pick(accessories));
      return result;
    }

    // Кілька спроб, щоб отримати комбінацію, відмінну від попередньої.
    var result = build(Random(seed));
    if (avoid != null && avoid.isNotEmpty) {
      for (var attempt = 1; attempt <= 20; attempt++) {
        final ids = result.map((i) => i.id).toSet();
        if (ids.length != avoid.length || !ids.containsAll(avoid)) break;
        result = build(Random(seed * 7919 + attempt));
      }
    }

    final String explanation;
    if (weather == null) {
      explanation = 'Образ підібрано випадково, без урахування погоди.';
    } else {
      final names = seasons!.map((s) => s.toLowerCase()).join(', ');
      explanation = 'За ${weather.temperatureLabel} підходить сезон: $names.'
          '${needAccessory && accessories.isNotEmpty ? ' Додано аксесуар через холод або опади.' : ''}';
    }

    return OutfitSuggestion(
      items: result,
      missing: missing,
      explanation: explanation,
    );
  }
}
