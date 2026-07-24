import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glass;
  final Gradient? gradient;
  final Color? color;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.glass = false,
    this.gradient,
    this.color,
    this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = borderRadius ?? AppRadius.lgRadius;

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: glass ? Colors.white.withValues(alpha: isDark ? 0.06 : 0.5) : (color ?? theme.colorScheme.surface),
        gradient: gradient,
        borderRadius: radius,
        border: glass ? Border.all(color: Colors.white.withValues(alpha: isDark ? 0.1 : 0.4)) : null,
        boxShadow: AppShadows.card(dark: isDark),
      ),
      child: child,
    );

    if (glass) {
      content = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: content,
        ),
      );
    }

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(borderRadius: radius, onTap: onTap, child: content),
      );
    }

    return content;
  }
}
