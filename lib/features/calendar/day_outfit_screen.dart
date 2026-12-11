import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/widgets.dart';
import '../../state/outfits_provider.dart';
import '../../state/planner_provider.dart';
import '../../state/wardrobe_provider.dart';
import 'outfit_suggestion_screen.dart';

/// «Образ на 17 жовтня» (екран 14): підбір за погодою або вибір готового комплекту.
class DayOutfitScreen extends StatefulWidget {
  const DayOutfitScreen({super.key, required this.date});

  final DateTime date;

  @override
  State<DayOutfitScreen> createState() => _DayOutfitScreenState();
}

class _DayOutfitScreenState extends State<DayOutfitScreen> {
  String? _selectedId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Для «Замінити» одразу позначаємо поточний комплект дня.
    _selectedId = context.read<PlannerProvider>().planFor(widget.date)?.outfitId;
  }

  Future<void> _plan() async {
    final id = _selectedId;
    if (id == null || _saving) return;
    final planner = context.read<PlannerProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await planner.plan(widget.date, id);
      if (!mounted) return;
      Navigator.of(context).pop();
      AppSnackbar.showOn(messenger, 'Образ заплановано', bottomMargin: 208);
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
    final outfits = context.watch<OutfitsProvider>().outfits;
    final wardrobe = context.watch<WardrobeProvider>();

    return AppScreenScaffold(
      title: 'Образ на ${dayMonth(widget.date)}',
      useCloseIcon: true,
      topPadding: 16,
      footer: ActionFooter(
        primaryLabel: 'Запланувати',
        onPrimary: _selectedId == null ? null : _plan,
        isLoading: _saving,
        secondaryLabel: 'Скасувати',
        onSecondary: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ActionBanner(
            title: 'Підібрати образ за погодою',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              settings: const RouteSettings(name: 'suggestion'),
              builder: (_) => OutfitSuggestionScreen(date: widget.date),
            )),
          ),
          const SizedBox(height: 16),
          const Text('Або оберіть готовий комплект', style: AppText.body),
          const SizedBox(height: 12),
          if (outfits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Комплектів ще немає. Створіть їх на вкладці «Комплекти».',
                    textAlign: TextAlign.center, style: AppText.caption),
              ),
            ),
          for (final o in outfits) ...[
            OutfitTile(
              outfit: o,
              items: wardrobe.itemsByIds(o.itemIds),
              compact: true,
              selected: o.id == _selectedId,
              onTap: () => setState(() => _selectedId = o.id),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
