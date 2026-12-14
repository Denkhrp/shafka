import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shafka/data/models/weather.dart';
import 'package:shafka/data/repositories/weather_repository.dart';

void main() {
  test('OpenMeteoWeatherRepository перетворює відповідь API на Weather', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'api.open-meteo.com');
      expect(request.url.queryParameters['start_date'], '2026-12-20');
      return http.Response(
        jsonEncode({
          'daily': {
            'weather_code': [3],
            'temperature_2m_mean': [14.2],
            'precipitation_sum': [0.0],
          },
        }),
        200,
      );
    });
    final repo = OpenMeteoWeatherRepository(client: client);

    final weather =
        await repo.fetch(city: kCities.first, date: DateTime(2026, 12, 20));

    expect(weather.sky, SkyCondition.cloudy);
    expect(weather.hasPrecipitation, isFalse);
    expect(weather.temperatureLabel, '+14 °C');
  });

  test('помилка сервера перетворюється на WeatherException', () async {
    final client = MockClient((_) async => http.Response('error', 500));
    final repo = OpenMeteoWeatherRepository(client: client);

    expect(
      repo.fetch(city: kCities.first, date: DateTime(2026, 12, 20)),
      throwsA(isA<WeatherException>()),
    );
  });
}
