import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class BlurOverlay extends StatelessWidget {
  final Widget child;
  final bool isBlurred;
  final String? message;
  final IconData? icon;

  const BlurOverlay({
    required this.child,
    required this.isBlurred,
    this.message,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!isBlurred) return child;

    return Stack(
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: child,
        ),
        Positioned.fill(
          child: Container(
            color: Colors.white.withValues(alpha: 0.3),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon ?? Icons.lock_outline,
                    size: 48,
                    color: AppColors.locked,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message ?? '모든 가족이 답변을 완료하면\n확인할 수 있어요',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.subText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
