import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Z6: FAB 56×56, радіус 16, фон primary-container, іконка «+».
class AppFab extends StatelessWidget {
  const AppFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryContainer,
      elevation: 3,
      shadowColor: Colors.black54,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onPressed,
        child: const SizedBox(
          width: 56,
          height: 56,
          child: Icon(Icons.add, size: 28, color: AppColors.onPrimaryContainer),
        ),
      ),
    );
  }
}
