/// Форматування дат і відмінків українською (без пакета intl).

const _monthsNominative = [
  'Січень', 'Лютий', 'Березень', 'Квітень', 'Травень', 'Червень',
  'Липень', 'Серпень', 'Вересень', 'Жовтень', 'Листопад', 'Грудень',
];

const _monthsGenitive = [
  'січня', 'лютого', 'березня', 'квітня', 'травня', 'червня',
  'липня', 'серпня', 'вересня', 'жовтня', 'листопада', 'грудня',
];

const weekdaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Нд'];

/// «Жовтень 2026».
String monthYear(DateTime d) => '${_monthsNominative[d.month - 1]} ${d.year}';

/// «17 жовтня».
String dayMonth(DateTime d) => '${d.day} ${_monthsGenitive[d.month - 1]}';

/// «Сьогодні, 17 жовтня» або «18 жовтня».
String relativeDay(DateTime d, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  return isSameDay(d, today) ? 'Сьогодні, ${dayMonth(d)}' : dayMonth(d);
}

/// «14:20».
String timeHm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// «1 річ», «3 речі», «42 речей».
String pluralThings(int n) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  final String word;
  if (mod10 == 1 && mod100 != 11) {
    word = 'річ';
  } else if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    word = 'речі';
  } else {
    word = 'речей';
  }
  return '$n $word';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Ключ дня для збереження: «2026-10-17».
String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
