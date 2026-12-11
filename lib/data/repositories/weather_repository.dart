import '../../core/utils/formatters.dart';
import '../models/weather.dart';

/// Прогноз погоди. Зараз — hardcoded-відповіді; пізніше — запит до Open-Meteo.
class WeatherRepository {
  static const cities = ['Львів', 'Київ', 'Одеса', 'Харків'];

  static const _forecasts = <String, (double, SkyCondition, bool)>{
    'Львів': (14.0, SkyCondition.cloudy, false),
    'Київ': (11.0, SkyCondition.rain, true),
    'Одеса': (19.0, SkyCondition.clear, false),
    'Харків': (7.0, SkyCondition.partlyCloudy, false),
  };

  Future<Weather> fetch({required String city, required DateTime date}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final base = _forecasts[city] ?? _forecasts['Львів']!;
    final isToday = isSameDay(date, DateTime.now());
    final shift = isToday ? 0 : (date.day % 4) - 1; // невеликі відмінності по днях
    return Weather(
      date: dateOnly(date),
      temperature: base.$1 + shift,
      sky: base.$2,
      hasPrecipitation: base.$3,
      updatedAt: DateTime.now(),
    );
  }
}
