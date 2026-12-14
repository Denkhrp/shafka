import 'dart:async';

import '../data/local/local_storage.dart';
import '../data/models/weather.dart';
import '../data/repositories/weather_repository.dart';
import 'safe_notifier.dart';

/// Прогноз погоди (Open-Meteo) для підбору образу; не зберігається.
/// Обране місто запам'ятовується в налаштуваннях.
class WeatherProvider extends SafeNotifier {
  WeatherProvider(this._repo, this._storage) {
    final saved = _storage.getString(StorageKeys.weatherCity);
    _city = kCities.firstWhere((c) => c.name == saved, orElse: () => kCities.first);
    Future.microtask(() => load(DateTime.now()));
  }

  final WeatherRepository _repo;
  final LocalStorage _storage;

  late City _city;
  Weather? _weather;
  LoadStatus _status = LoadStatus.idle;
  DateTime _date = DateTime.now();
  int _requestId = 0;

  String get city => _city.name;
  Weather? get weather => _weather;
  LoadStatus get status => _status;
  bool get isAvailable => _weather != null && _status == LoadStatus.ready;

  Future<void> load(DateTime date) async {
    _date = date;
    final id = ++_requestId; // ігноруємо застарілі відповіді
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      final result = await _repo.fetch(city: _city, date: date);
      if (id != _requestId) return;
      _weather = result;
      _status = LoadStatus.ready;
    } catch (_) {
      if (id != _requestId) return;
      _weather = null;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> setCity(String name) {
    _city = kCities.firstWhere((c) => c.name == name, orElse: () => _city);
    unawaited(_storage.setString(StorageKeys.weatherCity, _city.name));
    return load(_date);
  }
}
