import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Двосекційний перемикач («За погодою» / «Випадково»): обрана секція —
/// галочка + фон #EADDFF.
class AppSegmented extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) Container(width: 1, color: AppColors.outline),
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                child: Container(
                  color: i == selectedIndex
                      ? AppColors.primaryContainer
                      : Colors.transparent,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (i == selectedIndex) ...[
                        const Icon(Icons.check,
                            size: 18, color: AppColors.onPrimaryContainer),
                        const SizedBox(width: 6),
                      ],
                      Text(labels[i],
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurface)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
