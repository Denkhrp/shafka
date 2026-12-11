import 'dart:async';

import '../data/local/local_storage.dart';
import '../data/models/weather.dart';
import '../data/repositories/weather_repository.dart';
import 'safe_notifier.dart';

/// Прогноз погоди для підбору образу (не зберігається). Місто — у налаштуваннях.
class WeatherProvider extends SafeNotifier {
  WeatherProvider(this._repo, this._storage) {
    final saved = _storage.getString(StorageKeys.weatherCity);
    if (saved != null && WeatherRepository.cities.contains(saved)) {
      _city = saved;
    }
    Future.microtask(() => load(DateTime.now()));
  }

  final WeatherRepository _repo;
  final LocalStorage _storage;

  String _city = WeatherRepository.cities.first;
  Weather? _weather;
  LoadStatus _status = LoadStatus.idle;
  DateTime _date = DateTime.now();

  String get city => _city;
  Weather? get weather => _weather;
  LoadStatus get status => _status;
  bool get isAvailable => _weather != null && _status == LoadStatus.ready;

  Future<void> load(DateTime date) async {
    _date = date;
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      _weather = await _repo.fetch(city: _city, date: date);
      _status = LoadStatus.ready;
    } catch (_) {
      _weather = null;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> setCity(String city) {
    _city = city;
    unawaited(_storage.setString(StorageKeys.weatherCity, city));
    return load(_date);
  }
}
