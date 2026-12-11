import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum BannerType { info, warning, success }

/// Банер (info / warning / success), напр. «Лист надіслано».
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.title,
    required this.message,
    this.type = BannerType.success,
    this.icon,
  });

  final String title;
  final String message;
  final BannerType type;
  final IconData? icon; // власна іконка замість типової

  @override
  Widget build(BuildContext context) {
    final bg = switch (type) {
      BannerType.success => AppColors.successBg,
      BannerType.warning => AppColors.warningBg,
      BannerType.info => AppColors.primaryContainer,
    };
    final typeIcon = switch (type) {
      BannerType.success => Icons.check,
      BannerType.warning => Icons.warning_amber_rounded,
      BannerType.info => Icons.info_outline,
    };
    final fg = type == BannerType.success ? const Color(0xFF1B4D1E) : AppColors.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? typeIcon, size: 20, color: type == BannerType.success ? AppColors.success : fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700, color: fg)),
                const SizedBox(height: 4),
                Text(message, style: TextStyle(fontSize: 12, color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
