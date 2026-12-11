import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Індикатор надійності пароля (3 сегменти + підпис) для рядка helper.
class PasswordStrengthHint extends StatelessWidget {
  const PasswordStrengthHint({super.key, required this.length});

  final int length;

  @override
  Widget build(BuildContext context) {
    final strong = length >= 8;
    final color = strong ? AppColors.success : AppColors.error;
    final filled = strong ? 3 : 1;
    final text = strong
        ? 'Надійний пароль · щонайменше 8 символів'
        : 'Закороткий пароль · щонайменше 8 символів';

    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Container(
            width: 24,
            height: 3,
            decoration: BoxDecoration(
              color: i < filled ? color : AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 3),
        ],
        const SizedBox(width: 5),
        Flexible(
          child: Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(fontSize: 11, color: color)),
        ),
      ],
    );
  }
}
