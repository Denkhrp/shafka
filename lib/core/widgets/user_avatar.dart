import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Аватар з ініціалами: фон #E8DEF8, текст #21005D,
/// опційно зелена «онлайн»-крапка або значок камери.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.size = 40,
    this.showOnlineDot = false,
    this.showCameraBadge = false,
    this.imageUrl,
    this.imageBytes,
  });

  final String initials;
  final double size;
  final bool showOnlineDot;
  final bool showCameraBadge;
  final Uint8List? imageBytes; // щойно обране фото (ще не завантажене)
  final String? imageUrl; // HTTPS-фото; якщо немає чи не завантажилось — ініціали

  Widget _initialsText() => Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.32,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimaryContainer,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: AppColors.secondaryContainer, shape: BoxShape.circle),
            child: imageBytes != null
                ? ClipOval(
                    child: Image.memory(imageBytes!,
                        width: size, height: size, fit: BoxFit.cover),
                  )
                : (imageUrl != null && imageUrl!.isNotEmpty)
                ? ClipOval(
                    child: Image.network(
                      imageUrl!,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _initialsText(),
                    ),
                  )
                : _initialsText(),
          ),
          if (showOnlineDot)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 1.5),
                ),
              ),
            ),
          if (showCameraBadge)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: const Icon(Icons.photo_camera,
                    size: 14, color: AppColors.onPrimary),
              ),
            ),
        ],
      ),
    );
  }
}
