import 'package:flutter/material.dart';

import '../../core/constants/avatar_presets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/widgets.dart';

/// Вибір фото профілю з готових HTTPS-зображень.
/// Повертає: обраний URL, '' (без фото — ініціали) або null (закрито без вибору).
Future<String?> showAvatarPicker(
  BuildContext context, {
  required String initials,
  String? selectedUrl,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Оберіть фото', style: AppText.title),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _Option(
                selected: selectedUrl == null || selectedUrl.isEmpty,
                onTap: () => Navigator.of(ctx).pop(''),
                child: UserAvatar(initials: initials, size: 80),
              ),
              for (final url in kAvatarPresets)
                _Option(
                  selected: url == selectedUrl,
                  onTap: () => Navigator.of(ctx).pop(url),
                  child: UserAvatar(initials: initials, imageUrl: url, size: 80),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({required this.selected, required this.onTap, required this.child});

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: child,
      ),
    );
  }
}
