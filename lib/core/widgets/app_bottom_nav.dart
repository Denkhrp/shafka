import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Z5: нижня навігація висотою 80, 4 однакові вкладки.
/// Активна: пілюля 64×32 (#EADDFF) + жирний підпис.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.checkroom_outlined, 'Гардероб'),
    (Icons.auto_awesome_outlined, 'Комплекти'),
    (Icons.calendar_today_outlined, 'Календар'),
    (Icons.person, 'Профіль'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 80,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: i == currentIndex
                                  ? AppColors.primaryContainer
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(_items[i].$1,
                                size: 24,
                                color: i == currentIndex
                                    ? AppColors.onPrimaryContainer
                                    : AppColors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _items[i].$2,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: i == currentIndex
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
