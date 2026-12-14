import 'package:flutter_test/flutter_test.dart';
import 'package:shafka/core/widgets/clothing_silhouette.dart';
import 'package:shafka/data/models/category.dart';
import 'package:shafka/data/models/item.dart';
import 'package:shafka/data/models/weather.dart';
import 'package:shafka/domain/outfit_suggester.dart';

Item item(String id, Category c, ClothingType t,
        {List<String> seasons = const []}) =>
    Item(
      id: id,
      name: id,
      categoryId: c.id,
      color: '',
      ownerId: 'u1',
      createdAt: DateTime(2026, 1, 1),
      silhouette: t,
      seasons: seasons,
    );

Weather weather(double t, {bool precipitation = false}) => Weather(
      date: DateTime(2026, 12, 20),
      temperature: t,
      sky: SkyCondition.cloudy,
      hasPrecipitation: precipitation,
      updatedAt: DateTime(2026, 12, 20, 12),
    );

void main() {
  group('seasonsFor', () {
    test('температура визначає сезони за специфікацією', () {
      expect(OutfitSuggester.seasonsFor(3), ['Зима']);
      expect(OutfitSuggester.seasonsFor(5), ['Зима']);
      expect(OutfitSuggester.seasonsFor(10), ['Осінь', 'Весна']);
      expect(OutfitSuggester.seasonsFor(14), ['Осінь', 'Весна']);
      expect(OutfitSuggester.seasonsFor(18), ['Весна', 'Осінь', 'Літо']);
      expect(OutfitSuggester.seasonsFor(25), ['Літо']);
    });
  });

  group('suggest', () {
    final sweater = item('sweater', Category.top, ClothingType.sweater,
        seasons: ['Осінь']);
    final winterCoat = item('coat', Category.top, ClothingType.jacket,
        seasons: ['Зима']);
    final jeans = item('jeans', Category.bottom, ClothingType.trousers);
    final sneakers = item('sneakers', Category.shoes, ClothingType.sneaker);
    final scarf = item('scarf', Category.accessories, ClothingType.scarf);

    test('беруться лише речі потрібного сезону; без сезону — універсальні', () {
      final result = OutfitSuggester.suggest(
        items: [sweater, winterCoat, jeans, sneakers],
        seed: 1,
        weather: weather(12),
      );
      final ids = result.ids;
      expect(ids, containsAll(['sweater', 'jeans', 'sneakers']));
      expect(ids, isNot(contains('coat')));
      expect(result.isComplete, isTrue);
    });

    test('за температури до +10 додається аксесуар', () {
      final result = OutfitSuggester.suggest(
        items: [sweater, jeans, sneakers, scarf],
        seed: 1,
        weather: weather(8),
      );
      expect(result.ids, contains('scarf'));
    });

    test('у режимі «Випадково» сезон не враховується', () {
      final result = OutfitSuggester.suggest(
        items: [winterCoat, jeans, sneakers],
        seed: 1,
      );
      expect(result.ids, contains('coat'));
    });

    test('повідомляє, чого бракує', () {
      final result = OutfitSuggester.suggest(
        items: [sweater, jeans],
        seed: 1,
        weather: weather(12),
      );
      expect(result.missing, contains('Взуття'));
      expect(result.isComplete, isFalse);
    });

    test('«Інший варіант» дає відмінну комбінацію', () {
      final items = [
        item('t1', Category.top, ClothingType.sweater),
        item('t2', Category.top, ClothingType.shirt),
        item('b1', Category.bottom, ClothingType.trousers),
        item('b2', Category.bottom, ClothingType.skirt),
        sneakers,
      ];
      final first = OutfitSuggester.suggest(items: items, seed: 0);
      final second = OutfitSuggester.suggest(
        items: items,
        seed: 1,
        avoid: first.ids,
      );
      expect(second.ids, isNot(equals(first.ids)));
    });
  });
}
