import 'package:flutter/material.dart';

import '../../core/services/analytics_service.dart';
import '../../core/widgets/widgets.dart';
import '../calendar/calendar_screen.dart';
import '../outfits/outfit_builder_screen.dart';
import '../outfits/outfits_screen.dart';
import '../profile/profile_screen.dart';
import '../wardrobe/item_form_screen.dart';
import '../wardrobe/wardrobe_screen.dart';

/// Кореневий каркас із нижньою навігацією (Z5) та FAB (Z6) на вкладках
/// «Гардероб» (нова річ) і «Комплекти» (новий комплект).
/// FAB: правий край 20, 16 dp над навігацією.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _screenNames = ['wardrobe', 'outfits', 'calendar', 'profile'];

  int _index = 0;

  void _onFabPressed() {
    final isWardrobe = _index == 0;
    Navigator.of(context).push(MaterialPageRoute(
      settings: RouteSettings(name: isWardrobe ? 'item_new' : 'outfit_new'),
      builder: (_) =>
          isWardrobe ? const ItemFormScreen() : const OutfitBuilderScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                IndexedStack(
                  index: _index,
                  children: const [
                    WardrobeScreen(),
                    OutfitsScreen(),
                    CalendarScreen(),
                    ProfileScreen(),
                  ],
                ),
                if (_index <= 1)
                  Positioned(
                    right: 20,
                    bottom: 16,
                    child: AppFab(onPressed: _onFabPressed),
                  ),
              ],
            ),
          ),
          AppBottomNav(
            currentIndex: _index,
            onTap: (i) {
              if (i == _index) return;
              setState(() => _index = i);
              AnalyticsService.logScreen(_screenNames[i]);
            },
          ),
        ],
      ),
    );
  }
}
