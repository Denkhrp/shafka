import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/outfit.dart';
import '../../state/outfits_provider.dart';
import '../../state/planner_provider.dart';
import '../../state/wardrobe_provider.dart';
import '../../state/weather_provider.dart';
import 'day_outfit_screen.dart';
import 'outfit_suggestion_screen.dart';

/// Вкладка «Календар» (екрани 13 і 13B): місячна сітка з позначками запланованих
/// днів та панель образу на вибраний день.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  void _openDayPicker(BuildContext context, DateTime date) {
    Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'day_outfit'),
      builder: (_) => DayOutfitScreen(date: date),
    ));
  }

  void _openSuggestion(BuildContext context, DateTime date) {
    Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'suggestion'),
      builder: (_) => OutfitSuggestionScreen(date: date),
    ));
  }

  void _removePlan(BuildContext context, PlannerProvider planner, DateTime date) {
    final removed = planner.remove(date);
    if (removed == null) return;
    AppSnackbar.show(
      context,
      'Образ прибрано з дня',
      actionLabel: 'Скасувати',
      onAction: () => planner.restore(removed),
      bottomMargin: 208, // над кнопками внизу вкладки
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<PlannerProvider>();
    final outfits = context.watch<OutfitsProvider>();
    final selected = planner.selectedDate;
    final plan = planner.planFor(selected);
    final outfit = outfits.byId(plan?.outfitId);
    final isPlanned = plan != null && outfit != null;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const AppTopBar(title: 'Календар', showBack: false),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MonthGrid(planner: planner),
                  const SizedBox(height: 16),
                  Text(relativeDay(selected),
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onSurface)),
                  const SizedBox(height: 12),
                  if (isPlanned)
                    _PlannedCard(outfit: outfit, date: selected)
                  else
                    const _EmptyDayCard(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: isPlanned
                  ? [
                      AppOutlinedButton(
                        label: 'Прибрати',
                        destructive: true,
                        onPressed: () => _removePlan(context, planner, selected),
                      ),
                      const SizedBox(height: 8),
                      PrimaryButton(
                        label: 'Замінити',
                        onPressed: () => _openDayPicker(context, selected),
                      ),
                    ]
                  : [
                      AppOutlinedButton(
                        label: 'Підібрати образ',
                        onPressed: () => _openSuggestion(context, selected),
                      ),
                      const SizedBox(height: 8),
                      PrimaryButton(
                        label: 'Обрати комплект',
                        onPressed: () => _openDayPicker(context, selected),
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Заголовок місяця зі стрілками, дні тижня та сітка днів.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.planner});

  final PlannerProvider planner;

  @override
  Widget build(BuildContext context) {
    final month = planner.visibleMonth;
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1; // Пн = 0
    final rows = ((leading + daysInMonth) / 7).ceil();
    final today = dateOnly(DateTime.now());

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              IconButton(
                onPressed: () => planner.changeMonth(-1),
                icon: const Icon(Icons.chevron_left, color: AppColors.primary),
              ),
              Expanded(
                child: Center(
                  child: Text(monthYear(month),
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface)),
                ),
              ),
              IconButton(
                onPressed: () => planner.changeMonth(1),
                icon: const Icon(Icons.chevron_right, color: AppColors.primary),
              ),
            ],
          ),
        ),
        Row(
          children: [
            for (final d in weekdaysShort)
              Expanded(
                child: Center(
                  child: Text(d,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.onSurfaceVariant)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: _buildCell(r * 7 + c - leading + 1, month, daysInMonth,
                      today),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildCell(int day, DateTime month, int daysInMonth, DateTime today) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: 44);
    final date = DateTime(month.year, month.month, day);
    return _DayCell(
      day: day,
      isSelected: isSameDay(date, planner.selectedDate),
      isToday: isSameDay(date, today),
      hasPlan: planner.hasPlan(date),
      onTap: () => planner.selectDate(date),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.hasPlan,
    required this.onTap,
  });

  final int day;
  final bool isSelected;
  final bool isToday;
  final bool hasPlan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: (isToday && !isSelected)
                    ? Border.all(color: AppColors.primary, width: 1.5)
                    : null,
              ),
              child: Text('$day',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                      color: isSelected
                          ? AppColors.onPrimary
                          : AppColors.onSurface)),
            ),
            if (hasPlan)
              Positioned(
                bottom: 1,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Картка запланованого образу: колаж, назва, кількість речей, погода (для сьогодні).
class _PlannedCard extends StatelessWidget {
  const _PlannedCard({required this.outfit, required this.date});

  final Outfit outfit;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<WardrobeProvider>().itemsByIds(outfit.itemIds);
    final weather = context.watch<WeatherProvider>().weather;
    final showWeather = weather != null &&
        isSameDay(date, DateTime.now()) &&
        isSameDay(weather.date, date);

    return Container(
      width: double.infinity,
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: OutfitCollage(
              items: items,
              background: AppColors.surfaceContainer,
              maxItems: 2,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(outfit.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface)),
                const SizedBox(height: 4),
                Text(pluralThings(outfit.itemIds.length), style: AppText.caption),
                if (showWeather) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(skyIcon(weather!.sky),
                          size: 16, color: AppColors.onSurface),
                      const SizedBox(width: 6),
                      Text(weather.temperatureLabel,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.onSurface)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Порожній день: «На цей день образ не заплановано».
class _EmptyDayCard extends StatelessWidget {
  const _EmptyDayCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                color: AppColors.primaryContainer, shape: BoxShape.circle),
            child: const Icon(Icons.checkroom_outlined,
                size: 22, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          const Text('На цей день образ не заплановано',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface)),
          const SizedBox(height: 4),
          const Text('Оберіть готовий комплект або підберіть новий образ.',
              textAlign: TextAlign.center, style: AppText.caption),
        ],
      ),
    );
  }
}
