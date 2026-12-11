import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Z2: верхня панель висотою 56. Без дій праворуч.
/// - pushed: стрілка (або ✕) у кнопці 48×48 на x=8, заголовок на x=72;
/// - root: без стрілки, заголовок на x=20.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.useCloseIcon = false,
  });

  final String title;
  final bool showBack;
  final bool useCloseIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          if (showBack) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(useCloseIcon ? Icons.close : Icons.arrow_back,
                    color: AppColors.onSurface),
              ),
            ),
            const SizedBox(width: 16), // 8 + 48 + 16 = 72
          ] else
            const SizedBox(width: 20),
          Expanded(
            child: Text(title,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.title),
          ),
        ],
      ),
    );
  }
}
