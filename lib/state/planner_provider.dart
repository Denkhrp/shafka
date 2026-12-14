import 'dart:async';

import '../core/utils/formatters.dart';
import '../data/models/planned_outfit.dart';
import '../data/repositories/planned_outfits_repository.dart';
import 'safe_notifier.dart';

/// Календар: заплановані образи з Firestore (на день — один документ),
/// вибрана дата та місяць.
class PlannerProvider extends SafeNotifier {
  PlannerProvider(this._repo)
      : _selected = dateOnly(DateTime.now()),
        _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

  final PlannedOutfitsRepository _repo;

  StreamSubscription<List<PlannedOutfit>>? _sub;
  String? _ownerId;
  final Map<String, PlannedOutfit> _byDay = {};
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  DateTime _selected;
  DateTime _visibleMonth;

  LoadStatus get status => _status;
  String? get error => _error;
  DateTime get selectedDate => _selected;
  DateTime get visibleMonth => _visibleMonth;

  PlannedOutfit? planFor(DateTime date) => _byDay[dateKey(date)];
  bool hasPlan(DateTime date) => _byDay.containsKey(dateKey(date));

  void selectDate(DateTime date) {
    _selected = dateOnly(date);
    notifyListeners();
  }

  void changeMonth(int delta) {
    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    notifyListeners();
  }

  void attachOwner(String? uid) {
    if (uid == _ownerId) return;
    _sub?.cancel();
    _sub = null;
    _ownerId = uid;
    _byDay.clear();
    _error = null;
    if (uid == null) {
      _status = LoadStatus.idle;
      Future.microtask(notifyListeners);
    } else {
      _status = LoadStatus.loading;
      Future.microtask(_subscribe);
    }
  }

  void _subscribe() {
    final owner = _ownerId;
    if (owner == null) return;
    _sub?.cancel();
    _sub = _repo.watchPlanned(owner).listen(
      (data) {
        if (owner != _ownerId) return;
        _byDay
          ..clear()
          ..addEntries(data.map((p) => MapEntry(dateKey(p.date), p)));
        _status = LoadStatus.ready;
        _error = null;
        notifyListeners();
      },
      onError: (Object _) {
        if (owner != _ownerId) return;
        _status = LoadStatus.error;
        _error = 'Не вдалося завантажити календар. Спробуйте ще раз.';
        notifyListeners();
      },
    );
  }

  Future<void> load() async => _subscribe();

  /// Планує комплект на день: документ `<uid>_<дата>` замінюється цілком.
  Future<void> plan(DateTime date, String outfitId) {
    final owner = _ownerId;
    if (owner == null) return Future.value();
    final day = dateOnly(date);
    return _repo.setPlan(PlannedOutfit(
      id: FirestorePlannedOutfitsRepository.idFor(owner, day),
      date: day,
      outfitId: outfitId,
      ownerId: owner,
    ));
  }

  /// Прибирає образ із дня; повертає видалений запис (для «Скасувати»).
  PlannedOutfit? remove(DateTime date) {
    final removed = planFor(date);
    if (removed != null) unawaited(_repo.deletePlan(removed.id).catchError((_) {}));
    return removed;
  }

  Future<void> restore(PlannedOutfit entry) => _repo.setPlan(entry);

  /// Видалений комплект знімається з календаря.
  Future<void> removeByOutfit(String outfitId) {
    final ids = _byDay.values
        .where((p) => p.outfitId == outfitId)
        .map((p) => p.id)
        .toList();
    if (ids.isEmpty) return Future.value();
    return _repo.deleteMany(ids);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
