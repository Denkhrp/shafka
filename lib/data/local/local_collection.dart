import 'local_storage.dart';

/// Локальний кеш колекції об'єктів одного власника: ключ `<name>:<ownerId>`.
class LocalCollection<T> {
  LocalCollection({
    required this.storage,
    required this.name,
    required this.fromJson,
    required this.toJson,
  });

  final LocalStorage storage;
  final String name;
  final T Function(Map<String, dynamic>) fromJson;
  final Map<String, dynamic> Function(T) toJson;

  String _key(String ownerId) => '$name:$ownerId';

  /// null — кешу ще немає (перший запуск) або він пошкоджений.
  List<T>? read(String ownerId) {
    final raw = storage.readJsonList(_key(ownerId));
    if (raw == null) return null;
    try {
      return raw.map(fromJson).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String ownerId, List<T> items) =>
      storage.writeJsonList(_key(ownerId), items.map(toJson).toList());
}
