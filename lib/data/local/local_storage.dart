import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Ключі локального сховища.
class StorageKeys {
  StorageKeys._();

  /// Останній обраний фільтр категорії у «Гардеробі» (id категорії).
  static const wardrobeFilter = 'settings.wardrobe_filter';

  /// Місто для прогнозу погоди.
  static const weatherCity = 'settings.weather_city';
}

/// Обгортка над SharedPreferences: прості налаштування (рядки)
/// та кеш колекцій у вигляді JSON-списків.
class LocalStorage {
  LocalStorage._(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorage> create() async =>
      LocalStorage._(await SharedPreferences.getInstance());

  // ---- налаштування ----

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> remove(String key) => _prefs.remove(key);

  // ---- кеш колекцій ----

  /// Повертає null, якщо запису немає або він пошкоджений.
  List<Map<String, dynamic>>? readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> list) =>
      _prefs.setString(key, jsonEncode(list));
}
