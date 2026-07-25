import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// The pill/dot row marking progress across the onboarding flow's 4 stages:
/// Discover Serenity, preferences, downloading, Quran ready.
class OnboardingProgressDots extends StatelessWidget {
  const OnboardingProgressDots({super.key, this.count = 4, required this.activeIndex, this.activeColor = AppColors.primary, this.inactiveColor});

  final int count;
  final int activeIndex;
  final Color activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final inactive = inactiveColor ?? activeColor.withValues(alpha: 0.25);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(color: active ? activeColor : inactive, borderRadius: BorderRadius.circular(4)),
        );
      }),
    );
  }
}
