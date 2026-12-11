import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Банер-кнопка на лавандовому фоні зі шевроном («Підібрати образ за погодою»).
class ActionBanner extends StatelessWidget {
  const ActionBanner({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon = Icons.auto_awesome,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.onPrimaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPrimaryContainer)),
                    if (subtitle != null)
                      Text(subtitle!,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onPrimaryContainer)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  size: 24, color: AppColors.onPrimaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}
