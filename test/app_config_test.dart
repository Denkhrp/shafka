import 'package:flutter_test/flutter_test.dart';
import 'package:shafka/core/config/app_config.dart';
import 'package:shafka/core/utils/formatters.dart';

void main() {
  group('AppConfig', () {
    test('dev і prod відрізняються назвою та налаштуванням Crashlytics', () {
      expect(AppConfig.dev.isDev, isTrue);
      expect(AppConfig.prod.isDev, isFalse);
      expect(AppConfig.dev.appName, isNot(AppConfig.prod.appName));
      expect(AppConfig.dev.crashlyticsEnabled, isFalse);
      expect(AppConfig.prod.crashlyticsEnabled, isTrue);
    });

    test('без --dart-define=FLAVOR обирається dev', () {
      expect(AppConfig.fromEnvironment().flavor, AppFlavor.dev);
    });

    test('label збігається з назвою flavor', () {
      expect(AppConfig.dev.label, 'dev');
      expect(AppConfig.prod.label, 'prod');
    });
  });

  group('formatters', () {
    test('pluralThings відмінює «річ»', () {
      expect(pluralThings(1), '1 річ');
      expect(pluralThings(2), '2 речі');
      expect(pluralThings(5), '5 речей');
      expect(pluralThings(11), '11 речей');
      expect(pluralThings(21), '21 річ');
      expect(pluralThings(22), '22 речі');
    });

    test('dayMonth та dateKey', () {
      final d = DateTime(2026, 10, 7);
      expect(dayMonth(d), '7 жовтня');
      expect(dateKey(d), '2026-10-07');
    });
  });
}
