import 'package:flutter/material.dart';

import 'app_buttons.dart';

/// Z4: фіксований нижній блок висотою 120:
/// primary 48 → відступ 8 → secondary-слот 40 → відступ 24.
/// Primary-кнопка завжди на одному місці (y = 680), навіть без secondary.
class ActionFooter extends StatelessWidget {
  const ActionFooter({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.isLoading = false,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
              label: primaryLabel, onPressed: onPrimary, isLoading: isLoading),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: secondaryLabel == null
                ? null
                : Center(
                    child: AppTextButton(
                        label: secondaryLabel!,
                        onPressed: isLoading ? null : onSecondary)),
          ),
        ],
      ),
    );
  }
}
