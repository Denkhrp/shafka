import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Допоміжні методи Crashlytics.
class CrashReporting {
  CrashReporting._();

  /// Навмисна помилка для перевірки Crashlytics (лабораторна №4).
  /// Звіт з'являється в консолі Firebase після наступного запуску застосунку.
  /// Після демонстрації відповідний пункт в інтерфейсі слід прибрати.
  static void generateTestCrash() {
    if (kIsWeb) {
      throw StateError('Тестова помилка Crashlytics');
    }
    FirebaseCrashlytics.instance.crash();
  }
}
