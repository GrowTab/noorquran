import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';

enum PremiumButtonVariant { primary, secondary, text }

class PremiumButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PremiumButtonVariant variant;
  final bool expand;

  const PremiumButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PremiumButtonVariant.primary,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge;

    Widget child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: AppSpacing.sm)],
        Text(label, style: labelStyle),
      ],
    );

    switch (variant) {
      case PremiumButtonVariant.primary:
        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: AppRadius.lgRadius,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: AppRadius.lgRadius,
            child: InkWell(
              borderRadius: AppRadius.lgRadius,
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.lg),
                child: DefaultTextStyle.merge(
                  style: labelStyle?.copyWith(color: Colors.white),
                  child: IconTheme.merge(data: const IconThemeData(color: Colors.white), child: child),
                ),
              ),
            ),
          ),
        );
      case PremiumButtonVariant.secondary:
        return OutlinedButton(onPressed: onPressed, child: child);
      case PremiumButtonVariant.text:
        return TextButton(onPressed: onPressed, child: child);
    }
  }
}
