import 'dart:async';

import '../data/local/local_storage.dart';
import '../data/models/category.dart';
import '../data/models/item.dart';
import '../data/repositories/item_repository.dart';
import 'safe_notifier.dart';

/// Речі гардероба: завантаження списку (п. 3.3), фільтр/пошук, створення,
/// редагування та видалення (п. 3.4). Дані окремі для кожного користувача.
class WardrobeProvider extends SafeNotifier {
  WardrobeProvider(this._repo, this._storage) {
    _category = Category.tryById(_storage.getString(StorageKeys.wardrobeFilter));
  }

  final ItemRepository _repo;
  final LocalStorage _storage;

  String? _ownerId;
  List<Item> _items = const [];
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  Category? _category; // null = «Усі»
  String _query = '';

  List<Item> get items => _items;
  LoadStatus get status => _status;
  String? get error => _error;
  Category? get category => _category;
  String get query => _query;
  int get totalCount => _items.length;

  /// Відфільтровані речі, найновіші зверху.
  List<Item> get visibleItems {
    final q = _query.trim().toLowerCase();
    final list = _items.where((i) {
      final byCategory = _category == null || i.categoryId == _category!.id;
      final byQuery = q.isEmpty ||
          i.name.toLowerCase().contains(q) ||
          i.color.toLowerCase().contains(q);
      return byCategory && byQuery;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Item? byId(String? id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  /// Речі за списком id (зберігає порядок, пропускає видалені).
  List<Item> itemsByIds(List<String> ids) =>
      ids.map(byId).whereType<Item>().toList();

  /// Викликається ProxyProvider-ом при зміні користувача.
  void attachOwner(String? uid) {
    if (uid == _ownerId) return;
    _ownerId = uid;
    _items = const [];
    _error = null;
    if (uid == null) {
      _status = LoadStatus.idle;
      Future.microtask(notifyListeners);
    } else {
      _status = LoadStatus.loading;
      Future.microtask(load); // не сповіщаємо під час build
    }
  }

  Future<void> load() async {
    final owner = _ownerId;
    if (owner == null) return;
    if (_items.isEmpty) _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchAll(owner);
      if (owner != _ownerId) return;
      _items = data;
      _status = LoadStatus.ready;
    } catch (_) {
      if (owner != _ownerId) return;
      _status = LoadStatus.error;
      _error = 'Не вдалося завантажити гардероб. Спробуйте ще раз.';
    }
    notifyListeners();
  }

  void setCategory(Category? category) {
    _category = category;
    notifyListeners();
    final key = StorageKeys.wardrobeFilter;
    unawaited(category == null
        ? _storage.remove(key)
        : _storage.setString(key, category.id));
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  /// «Скинути пошук»: прибирає і запит, і фільтр категорії.
  void resetFilters() {
    _query = '';
    setCategory(null);
  }

  Future<void> add(Item item) => _commit([item, ..._items]);

  Future<void> update(Item item) =>
      _commit([for (final i in _items) i.id == item.id ? item : i]);

  Future<void> delete(String id) =>
      _commit(_items.where((i) => i.id != id).toList());

  /// Оптимістичне оновлення: список змінюється одразу, при збої — відкат.
  Future<void> _commit(List<Item> next) async {
    final owner = _ownerId;
    if (owner == null) throw StateError('Користувач не авторизований');
    final previous = _items;
    _items = next;
    notifyListeners();
    try {
      await _repo.saveAll(owner, next);
    } catch (_) {
      _items = previous;
      notifyListeners();
      rethrow;
    }
  }
}
