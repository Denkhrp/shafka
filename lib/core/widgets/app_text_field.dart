import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Текстове поле для використання всередині [Form]: 56 dp, плаваюча мітка на рамці,
/// під полем зарезервований рядок 24 dp (helper / error).
/// Підтримує validator (FormField), зовнішній errorText (напр. відповідь сервера),
/// стани: default / focused / error / read-only / password.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.isPassword = false,
    this.readOnly = false,
    this.enabled = true,
    this.errorText,
    this.helperText,
    this.helper,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.multiline = false,
    this.fieldHeight = 56,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode autovalidateMode;
  final bool isPassword;
  final bool readOnly;
  final bool enabled;
  final String? errorText; // має пріоритет над validator
  final String? helperText;
  final Widget? helper;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  /// Багаторядкове поле (нотатки): висота [fieldHeight], текст зверху.
  final bool multiline;
  final double fieldHeight;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: widget.controller?.text ?? '',
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (state) {
        final error = widget.errorText ?? state.errorText;
        final hasError = error != null;
        final labelStyle = TextStyle(
          fontSize: 12,
          color: hasError ? AppColors.error : AppColors.onSurfaceVariant,
        );

        Widget? bottom;
        if (hasError) {
          bottom = Text(error,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: AppColors.error));
        } else if (widget.helper != null) {
          bottom = widget.helper;
        } else if (widget.helperText != null) {
          bottom = Text(widget.helperText!,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption);
        }

        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: widget.fieldHeight,
                child: TextField(
                  controller: widget.controller,
                  readOnly: widget.readOnly,
                  enabled: widget.enabled,
                  obscureText: widget.isPassword && _obscure,
                  keyboardType: widget.multiline
                      ? TextInputType.multiline
                      : widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  maxLines: widget.multiline ? null : 1,
                  expands: widget.multiline,
                  onChanged: (v) {
                    state.didChange(v);
                    widget.onChanged?.call(v);
                  },
                  textAlignVertical: widget.multiline
                      ? TextAlignVertical.top
                      : TextAlignVertical.center,
                  style: const TextStyle(fontSize: 16, color: AppColors.onSurface),
                  decoration: InputDecoration(
                    labelText: widget.label,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    labelStyle: labelStyle,
                    floatingLabelStyle: labelStyle,
                    filled: widget.readOnly,
                    fillColor: AppColors.surfaceContainer,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: _border(
                        hasError ? AppColors.error : AppColors.outline, 1),
                    enabledBorder: _border(
                        hasError ? AppColors.error : AppColors.outline, 1),
                    disabledBorder: _border(AppColors.outlineVariant, 1),
                    focusedBorder: _border(
                        hasError ? AppColors.error : AppColors.primary, 2),
                    suffixIcon: widget.isPassword
                        ? IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: hasError
                                  ? AppColors.error
                                  : AppColors.onSurfaceVariant,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              SizedBox(
                height: 24,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, top: 4),
                  child: Align(alignment: Alignment.topLeft, child: bottom),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
