import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Рядок меню висотою 64: іконка зліва, підпис по центру, шеврон справа.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.onSurface;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(icon, size: 22, color: color),
              Expanded(
                child: Center(
                  child: Text(label,
                      style: TextStyle(fontSize: 14, color: color)),
                ),
              ),
              if (!destructive)
                const Icon(Icons.chevron_right,
                    size: 24, color: AppColors.onSurface)
              else
                const SizedBox(width: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Контейнер для групи MenuRow (surface-container, радіус 16, розділювачі 1 dp).
class MenuCard extends StatelessWidget {
  const MenuCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: AppColors.outlineVariant),
            rows[i],
          ],
        ],
      ),
    );
  }
}
