import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_buttons.dart';

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
);

/// Вибір одного значення (категорія, місто). Повертає null, якщо закрито без вибору.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T) labelOf,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: _sheetShape,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.title),
            const SizedBox(height: 8),
            for (final o in options)
              InkWell(
                onTap: () => Navigator.of(ctx).pop(o),
                child: SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                          child: Text(labelOf(o),
                              style: AppText.body.copyWith(fontSize: 16))),
                      if (o == selected)
                        const Icon(Icons.check, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Вибір кількох значень (сезони). Повертає null, якщо закрито без підтвердження.
Future<List<String>?> showMultiChoiceSheet(
  BuildContext context, {
  required String title,
  required List<String> options,
  required List<String> selected,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: _sheetShape,
    builder: (ctx) {
      final current = [...selected];
      return StatefulBuilder(
        builder: (ctx, setState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.title),
                const SizedBox(height: 8),
                for (final o in options)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.trailing,
                    title: Text(o, style: AppText.body.copyWith(fontSize: 16)),
                    value: current.contains(o),
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        current.add(o);
                      } else {
                        current.remove(o);
                      }
                    }),
                  ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Готово',
                  // зберігаємо порядок з довідника (Весна, Літо, Осінь, Зима)
                  onPressed: () => Navigator.of(ctx)
                      .pop(options.where(current.contains).toList()),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
