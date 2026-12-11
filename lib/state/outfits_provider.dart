import '../data/models/outfit.dart';
import '../data/repositories/outfit_repository.dart';
import 'safe_notifier.dart';

/// Комплекти: завантаження, створення, редагування, видалення.
class OutfitsProvider extends SafeNotifier {
  OutfitsProvider(this._repo);

  final OutfitRepository _repo;

  String? _ownerId;
  List<Outfit> _outfits = const [];
  LoadStatus _status = LoadStatus.idle;
  String? _error;

  LoadStatus get status => _status;
  String? get error => _error;

  /// Найновіші зверху.
  List<Outfit> get outfits => [..._outfits]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Outfit? byId(String? id) {
    for (final o in _outfits) {
      if (o.id == id) return o;
    }
    return null;
  }

  void attachOwner(String? uid) {
    if (uid == _ownerId) return;
    _ownerId = uid;
    _outfits = const [];
    _error = null;
    if (uid == null) {
      _status = LoadStatus.idle;
      Future.microtask(notifyListeners);
    } else {
      _status = LoadStatus.loading;
      Future.microtask(load);
    }
  }

  Future<void> load() async {
    final owner = _ownerId;
    if (owner == null) return;
    if (_outfits.isEmpty) _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchAll(owner);
      if (owner != _ownerId) return;
      _outfits = data;
      _status = LoadStatus.ready;
    } catch (_) {
      if (owner != _ownerId) return;
      _status = LoadStatus.error;
      _error = 'Не вдалося завантажити комплекти. Спробуйте ще раз.';
    }
    notifyListeners();
  }

  Future<void> add(Outfit outfit) => _commit([outfit, ..._outfits]);

  Future<void> update(Outfit outfit) =>
      _commit([for (final o in _outfits) o.id == outfit.id ? outfit : o]);

  Future<void> delete(String id) =>
      _commit(_outfits.where((o) => o.id != id).toList());

  /// Видалена з гардероба річ прибирається з усіх комплектів.
  Future<void> removeItemEverywhere(String itemId) {
    final changed = _outfits.any((o) => o.itemIds.contains(itemId));
    if (!changed) return Future.value();
    return _commit([
      for (final o in _outfits)
        o.itemIds.contains(itemId)
            ? o.copyWith(itemIds: o.itemIds.where((i) => i != itemId).toList())
            : o,
    ]);
  }

  Future<void> _commit(List<Outfit> next) async {
    final owner = _ownerId;
    if (owner == null) throw StateError('Користувач не авторизований');
    final previous = _outfits;
    _outfits = next;
    notifyListeners();
    try {
      await _repo.saveAll(owner, next);
    } catch (_) {
      _outfits = previous;
      notifyListeners();
      rethrow;
    }
  }
}
