import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Поле вибору (категорія, сезон): виглядає як [AppTextField], по натисканню
/// викликає [onTap] (зазвичай відкриває bottom sheet). 56 dp + рядок помилки 24 dp.
class AppSelectField extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final String? errorText;
  final bool enabled;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final borderColor = hasError ? AppColors.error : AppColors.outline;
    final labelStyle = TextStyle(
        fontSize: 12,
        color: hasError ? AppColors.error : AppColors.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 56,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: enabled ? onTap : null,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelStyle: labelStyle,
                floatingLabelStyle: labelStyle,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                border: _border(borderColor),
                enabledBorder: _border(borderColor),
                disabledBorder: _border(AppColors.outlineVariant),
                errorBorder: _border(AppColors.error),
                suffixIcon: const Icon(Icons.expand_more,
                    color: AppColors.onSurfaceVariant),
              ),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, color: AppColors.onSurface),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 24,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Align(
              alignment: Alignment.topLeft,
              child: hasError
                  ? Text(errorText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: AppColors.error))
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
