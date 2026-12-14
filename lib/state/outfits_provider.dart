import 'dart:async';

import '../data/models/outfit.dart';
import '../data/repositories/outfits_repository.dart';
import 'safe_notifier.dart';

/// Комплекти: підписка на Firestore, видалення, прибирання речі з комплектів.
/// Створення й редагування — в OutfitEditorProvider.
class OutfitsProvider extends SafeNotifier {
  OutfitsProvider(this._repo);

  final OutfitsRepository _repo;

  StreamSubscription<List<Outfit>>? _sub;
  String? _ownerId;
  List<Outfit> _outfits = const [];
  LoadStatus _status = LoadStatus.idle;
  String? _error;

  LoadStatus get status => _status;
  String? get error => _error;
  List<Outfit> get outfits => _outfits;

  Outfit? byId(String? id) {
    for (final o in _outfits) {
      if (o.id == id) return o;
    }
    return null;
  }

  void attachOwner(String? uid) {
    if (uid == _ownerId) return;
    _sub?.cancel();
    _sub = null;
    _ownerId = uid;
    _outfits = const [];
    _error = null;
    if (uid == null) {
      _status = LoadStatus.idle;
      Future.microtask(notifyListeners);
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

    _sub = _repo.watchOutfits(owner).listen(
      (data) {
        if (owner != _ownerId) return;
        _outfits = data;
        _status = LoadStatus.ready;
        _error = null;
        notifyListeners();
        done();
      },
      onError: (Object _) {
        if (owner != _ownerId) return;
        _status = LoadStatus.error;
        _error = 'Не вдалося завантажити комплекти. Спробуйте ще раз.';
        notifyListeners();
        done();
      },
    );
  }

  Future<void> load() {
    if (_ownerId == null) return Future.value();
    if (_outfits.isEmpty) {
      _status = LoadStatus.loading;
      notifyListeners();
    }
    final first = Completer<void>();
    _subscribe(first);
    return first.future.timeout(const Duration(seconds: 6), onTimeout: () {});
  }

  Future<void> delete(String id) => _repo.deleteOutfit(id);

  /// Видалена з гардероба річ прибирається з усіх комплектів (одна пакетна операція).
  Future<void> removeItemEverywhere(String itemId) {
    final changed = _outfits
        .where((o) => o.itemIds.contains(itemId))
        .map((o) => o.copyWith(
            itemIds: o.itemIds.where((i) => i != itemId).toList()))
        .toList();
    if (changed.isEmpty) return Future.value();
    return _repo.updateMany(changed);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
