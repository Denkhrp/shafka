import 'dart:async';

import '../data/local/local_storage.dart';
import '../data/models/category.dart';
import '../data/models/item.dart';
import '../data/repositories/items_repository.dart';
import '../data/repositories/photo_storage_repository.dart';
import 'safe_notifier.dart';

/// Речі гардероба: підписка на Firestore (ЛР7, п. 6), фільтр і пошук.
/// Створення й редагування — в ItemEditorProvider, видалення — тут.
/// Дані окремі для кожного користувача (uid із AuthProvider).
class WardrobeProvider extends SafeNotifier {
  WardrobeProvider(this._repo, this._photos, this._storage) {
    _category = Category.tryById(_storage.getString(StorageKeys.wardrobeFilter));
  }

  final ItemsRepository _repo;
  final PhotoStorageRepository _photos;
  final LocalStorage _storage;

  StreamSubscription<List<Item>>? _sub;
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

  /// Відфільтровані речі (потік Firestore вже відсортований: нові зверху).
  List<Item> get visibleItems {
    final q = _query.trim().toLowerCase();
    return _items.where((i) {
      final byCategory = _category == null || i.categoryId == _category!.id;
      final byQuery = q.isEmpty ||
          i.name.toLowerCase().contains(q) ||
          i.color.toLowerCase().contains(q);
      return byCategory && byQuery;
    }).toList();
  }

  Item? byId(String? id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  List<Item> itemsByIds(List<String> ids) =>
      ids.map(byId).whereType<Item>().toList();

  /// Викликається ProxyProvider-ом при зміні користувача.
  void attachOwner(String? uid) {
    if (uid == _ownerId) return;
    _sub?.cancel();
    _sub = null;
    _ownerId = uid;
    _items = const [];
    _error = null;
    if (uid == null) {
      _status = LoadStatus.idle;
      Future.microtask(notifyListeners); // не сповіщаємо під час build
    } else {
      _status = LoadStatus.loading;
      Future.microtask(_subscribe);
    }
  }

  void _subscribe([Completer<void>? firstEvent]) {
    final owner = _ownerId;
    if (owner == null) return;
    _sub?.cancel();
    void done() {
      if (firstEvent != null && !firstEvent.isCompleted) firstEvent.complete();
    }

    _sub = _repo.watchItems(owner).listen(
      (data) {
        if (owner != _ownerId) return;
        _items = data;
        _status = LoadStatus.ready;
        _error = null;
        notifyListeners();
        done();
      },
      onError: (Object _) {
        if (owner != _ownerId) return;
        _status = LoadStatus.error;
        _error = 'Не вдалося завантажити гардероб. Спробуйте ще раз.';
        notifyListeners();
        done();
      },
    );
  }

  /// Pull-to-refresh / «Повторити»: повторна підписка.
  Future<void> load() {
    if (_ownerId == null) return Future.value();
    if (_items.isEmpty) {
      _status = LoadStatus.loading;
      notifyListeners();
    }
    final first = Completer<void>();
    _subscribe(first);
    return first.future.timeout(const Duration(seconds: 6), onTimeout: () {});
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

  void resetFilters() {
    _query = '';
    setCategory(null);
  }

  /// Видаляє документ і файл фото. Список оновиться через потік Firestore.
  Future<void> delete(Item item) async {
    await _repo.deleteItem(item.id);
    final path = item.photoPath;
    if (path != null) {
      try {
        await _photos.delete(path);
      } catch (_) {} // файл можна прибрати пізніше, річ уже видалена
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
