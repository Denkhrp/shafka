import 'dart:async';

import '../core/utils/formatters.dart';
import '../core/utils/id_generator.dart';
import '../data/models/planned_outfit.dart';
import '../data/repositories/planned_outfit_repository.dart';
import 'safe_notifier.dart';

/// Календар: заплановані образи (на день — один запис), вибрана дата та місяць.
class PlannerProvider extends SafeNotifier {
  PlannerProvider(this._repo)
      : _selected = dateOnly(DateTime.now()),
        _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);

  final PlannedOutfitRepository _repo;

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
    _ownerId = uid;
    _byDay.clear();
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
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final data = await _repo.fetchAll(owner);
      if (owner != _ownerId) return;
      _byDay
        ..clear()
        ..addEntries(data.map((p) => MapEntry(dateKey(p.date), p)));
      _status = LoadStatus.ready;
    } catch (_) {
      if (owner != _ownerId) return;
      _status = LoadStatus.error;
      _error = 'Не вдалося завантажити календар. Спробуйте ще раз.';
    }
    notifyListeners();
  }

  /// Планує комплект на день (замінює наявний запис).
  Future<void> plan(DateTime date, String outfitId) {
    final day = dateOnly(date);
    final existing = planFor(day);
    final entry = existing?.copyWith(outfitId: outfitId) ??
        PlannedOutfit(
          id: IdGenerator.next(),
          date: day,
          outfitId: outfitId,
          ownerId: _ownerId ?? 'local',
        );
    _byDay[dateKey(day)] = entry;
    notifyListeners();
    return _persist();
  }

  /// Прибирає образ із дня; повертає видалений запис (для «Скасувати»).
  PlannedOutfit? remove(DateTime date) {
    final removed = _byDay.remove(dateKey(date));
    if (removed != null) {
      notifyListeners();
      unawaited(_persist());
    }
    return removed;
  }

  Future<void> restore(PlannedOutfit entry) {
    _byDay[dateKey(entry.date)] = entry;
    notifyListeners();
    return _persist();
  }

  /// Видалений комплект знімається з календаря.
  Future<void> removeByOutfit(String outfitId) {
    final before = _byDay.length;
    _byDay.removeWhere((_, p) => p.outfitId == outfitId);
    if (_byDay.length == before) return Future.value();
    notifyListeners();
    return _persist();
  }

  Future<void> _persist() async {
    final owner = _ownerId;
    if (owner == null) return;
    await _repo.saveAll(owner, _byDay.values.toList());
  }
}
