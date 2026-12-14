import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/utils/formatters.dart';
import '../models/weather.dart';

/// Місто з координатами для запиту прогнозу.
class City {
  const City(this.name, this.latitude, this.longitude);

  final String name;
  final double latitude;
  final double longitude;
}

const kCities = [
  City('Львів', 49.8397, 24.0297),
  City('Київ', 50.4501, 30.5234),
  City('Одеса', 46.4825, 30.7233),
  City('Харків', 49.9935, 36.2304),
];

class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Прогноз погоди на день (не зберігається).
abstract class WeatherRepository {
  Future<Weather> fetch({required City city, required DateTime date});
}

/// REST-клієнт Open-Meteo (https://open-meteo.com, без API-ключа).
class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<Weather> fetch({required City city, required DateTime date}) async {
    final day = dateKey(date);
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'daily': 'weather_code,temperature_2m_mean,precipitation_sum',
      'timezone': 'auto',
      'start_date': day,
      'end_date': day,
    });

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw WeatherException('Сервіс погоди повернув ${response.statusCode}');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final daily = json['daily'] as Map<String, dynamic>;
      final temperature = (daily['temperature_2m_mean'] as List).first as num;
      final code = (daily['weather_code'] as List).first as num;
      final precipitation = (daily['precipitation_sum'] as List).first as num;

      final sky = _skyFromCode(code.toInt());
      return Weather(
        date: dateOnly(date),
        temperature: temperature.toDouble(),
        sky: sky,
        hasPrecipitation: precipitation > 0.1 ||
            sky == SkyCondition.rain ||
            sky == SkyCondition.snow,
        updatedAt: DateTime.now(),
      );
    } on WeatherException {
      rethrow;
    } catch (_) {
      throw const WeatherException('Погода недоступна');
    }
  }

  /// Коди WMO → стан неба.
  static SkyCondition _skyFromCode(int code) {
    if (code == 0) return SkyCondition.clear;
    if (code <= 2) return SkyCondition.partlyCloudy;
    if (code == 3 || code == 45 || code == 48) return SkyCondition.cloudy;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return SkyCondition.snow;
    }
    return SkyCondition.rain; // 51–67, 80–82, 95–99
  }
}
