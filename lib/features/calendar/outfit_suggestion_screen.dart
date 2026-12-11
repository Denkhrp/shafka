import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id_generator.dart';
import '../../core/widgets/widgets.dart';
import '../../data/models/item.dart';
import '../../data/models/outfit.dart';
import '../../data/repositories/weather_repository.dart';
import '../../domain/outfit_suggester.dart';
import '../../state/auth_provider.dart';
import '../../state/outfits_provider.dart';
import '../../state/safe_notifier.dart';
import '../../state/planner_provider.dart';
import '../../state/wardrobe_provider.dart';
import '../../state/weather_provider.dart';

/// «Підбір образу» (екрани 15 і 16): режими «За погодою» / «Випадково»,
/// «Інший варіант», збереження комплекту та (за бажанням) додавання в календар.
class OutfitSuggestionScreen extends StatefulWidget {
  const OutfitSuggestionScreen({super.key, required this.date});

  final DateTime date;

  @override
  State<OutfitSuggestionScreen> createState() => _OutfitSuggestionScreenState();
}

class _OutfitSuggestionScreenState extends State<OutfitSuggestionScreen> {
  late DateTime _date = dateOnly(widget.date);
  int _mode = 0; // 0 — за погодою, 1 — випадково
  int _seed = 0;
  bool _addToCalendar = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WeatherProvider>().load(_date);
    });
  }

  Future<void> _changeDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = dateOnly(picked));
    context.read<WeatherProvider>().load(_date);
  }

  Future<void> _changeCity(WeatherProvider weather) async {
    final city = await showChoiceSheet<String>(
      context,
      title: 'Місто',
      options: WeatherRepository.cities,
      labelOf: (c) => c,
      selected: weather.city,
    );
    if (city != null) await weather.setCity(city);
  }

  void _setMode(int mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      _seed = 0;
      _addToCalendar = mode == 0; // як у дизайні: для випадкового вимкнено
    });
  }

  Future<void> _save(List<Item> suggested) async {
    if (_saving || suggested.isEmpty) return;
    final outfits = context.read<OutfitsProvider>();
    final planner = context.read<PlannerProvider>();
    final ownerId = context.read<AuthProvider>().uid ?? 'local';
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      final outfit = Outfit(
        id: IdGenerator.next(),
        name: _mode == 0
            ? 'Образ за погодою, ${dayMonth(_date)}'
            : 'Випадковий образ, ${dayMonth(_date)}',
        itemIds: suggested.map((i) => i.id).toList(),
        ownerId: ownerId,
        createdAt: DateTime.now(),
      );
      await outfits.add(outfit);
      if (_addToCalendar) await planner.plan(_date, outfit.id);
      navigator.popUntil((route) => route.isFirst);
      AppSnackbar.showOn(messenger, 'Комплект збережено');
    } catch (_) {
      if (mounted) {
        AppSnackbar.show(context, 'Не вдалося зберегти. Спробуйте ще раз.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final weatherState = context.watch<WeatherProvider>();
    final weather = weatherState.weather;
    final useWeather = _mode == 0 && weather != null;

    final suggested = OutfitSuggester.suggest(
      items: wardrobe.items,
      seed: _seed,
      weather: useWeather ? weather : null,
    );
    final columns = suggested.length == 4 ? 2 : 3;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar(title: 'Підбір образу'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSegmented(
                      labels: const ['За погодою', 'Випадково'],
                      selectedIndex: _mode,
                      onChanged: _setMode,
                    ),
                    const SizedBox(height: 16),
                    if (_mode == 0 && weatherState.status != LoadStatus.error)
                      _WeatherCard(
                        date: _date,
                        state: weatherState,
                        onChangeCity: () => _changeCity(weatherState),
                        onChangeDate: _changeDate,
                      )
                    else ...[
                      const InfoBanner(
                        type: BannerType.warning,
                        icon: Icons.wifi_off,
                        title: 'Погода недоступна',
                        message:
                            'Немає мережі. Образ підібрано випадково, без урахування температури.',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(relativeDay(_date),
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface)),
                          const Spacer(),
                          GestureDetector(
                            onTap: _changeDate,
                            child: Text('Змінити',
                                style: AppText.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Text('Підібраний образ',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurface)),
                    const SizedBox(height: 2),
                    Text(
                        suggested.isEmpty
                            ? 'Додайте більше речей у гардероб'
                            : '${pluralThings(suggested.length)} пасують одна до одної',
                        style: AppText.caption),
                    const SizedBox(height: 12),
                    if (suggested.isNotEmpty)
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: suggested.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemBuilder: (_, i) => ItemTile(
                            item: suggested[i], label: suggested[i].name),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Додати в календар на ${dayMonth(_date)}',
                              style: AppText.body.copyWith(fontSize: 12)),
                        ),
                        Switch(
                          value: _addToCalendar,
                          onChanged: (v) => setState(() => _addToCalendar = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppOutlinedButton(
                    label: 'Інший варіант',
                    icon: Icons.refresh,
                    onPressed: suggested.isEmpty
                        ? null
                        : () => setState(() => _seed++),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'Зберегти комплект',
                    isLoading: _saving,
                    onPressed: suggested.isEmpty ? null : () => _save(suggested),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: Center(
                      child: AppTextButton(
                        label: 'Скасувати',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Картка погоди: температура, опис, місто, дата та «Змінити».
class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.date,
    required this.state,
    required this.onChangeCity,
    required this.onChangeDate,
  });

  final DateTime date;
  final WeatherProvider state;
  final VoidCallback onChangeCity;
  final VoidCallback onChangeDate;

  @override
  Widget build(BuildContext context) {
    final weather = state.weather;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.weatherBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (weather == null)
            const SizedBox(
              height: 48,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: AppColors.primary),
                ),
              ),
            )
          else ...[
            Row(
              children: [
                Icon(skyIcon(weather.sky),
                    size: 26, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(weather.temperatureLabel,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface)),
              ],
            ),
            const SizedBox(height: 4),
            Text('${weather.description} \u00B7 оновлено ${timeHm(weather.updatedAt)}',
                style: AppText.caption),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: onChangeCity,
                child: Container(
                  height: 28,
                  padding: const EdgeInsets.only(left: 10, right: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.city,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.onSurface)),
                      const Icon(Icons.expand_more,
                          size: 18, color: AppColors.onSurface),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(relativeDay(date), style: AppText.caption),
              ),
              GestureDetector(
                onTap: onChangeDate,
                child: Text('Змінити',
                    style: AppText.caption.copyWith(
                        fontWeight: FontWeight.w700, color: AppColors.primary)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
