enum SkyCondition { clear, partlyCloudy, cloudy, rain, snow }

/// Прогноз погоди (Open-Meteo). Не зберігається — лише для підбору образу.
class Weather {
  const Weather({
    required this.date,
    required this.temperature,
    required this.sky,
    required this.hasPrecipitation,
    required this.updatedAt,
  });

  final DateTime date;
  final double temperature;
  final SkyCondition sky;
  final bool hasPrecipitation;
  final DateTime updatedAt;

  /// «+14 °C», «−3 °C».
  String get temperatureLabel {
    final t = temperature.round();
    if (t > 0) return '+$t °C';
    if (t < 0) return '\u2212${t.abs()} °C';
    return '0 °C';
  }

  /// «Хмарно, без опадів».
  String get description {
    final text = switch (sky) {
      SkyCondition.clear => 'Ясно',
      SkyCondition.partlyCloudy => 'Мінлива хмарність',
      SkyCondition.cloudy => 'Хмарно',
      SkyCondition.rain => 'Дощ',
      SkyCondition.snow => 'Сніг',
    };
    return hasPrecipitation ? text : '$text, без опадів';
  }
}
