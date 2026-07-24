import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';

/// A rotating compass dial: the outer ring rotates with device heading,
/// while the gold needle points toward the Qibla bearing.
class CompassDial extends StatelessWidget {
  final double headingDegrees;
  final double qiblaBearingDegrees;

  const CompassDial({super.key, required this.headingDegrees, required this.qiblaBearingDegrees});

  @override
  Widget build(BuildContext context) {
    // Angle the needle must point at, relative to the device's current
    // heading, so it visually points toward the Qibla regardless of
    // which way the phone is facing.
    final needleAngle = (qiblaBearingDegrees - headingDegrees) * (math.pi / 180);
    final isAligned = _angleDelta(headingDegrees, qiblaBearingDegrees) < 5;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surface,
              boxShadow: AppShadows.floating(dark: isDark),
            ),
          ),
          Transform.rotate(
            angle: -headingDegrees * (math.pi / 180),
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.25), width: 1.5),
              ),
              child: CustomPaint(painter: _DialTicksPainter()),
            ),
          ),
          Transform.rotate(
            angle: needleAngle,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.navigation_rounded,
                  size: 68,
                  color: isAligned ? AppColors.accentGold : AppColors.primary,
                  shadows: [
                    Shadow(
                      color: (isAligned ? AppColors.accentGold : AppColors.primary).withValues(alpha: 0.35),
                      blurRadius: 12,
                    ),
                  ],
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
            ),
          ),
        ],
      ),
    );
  }

  static double _angleDelta(double a, double b) {
    final diff = (a - b).abs() % 360;
    return diff > 180 ? 360 - diff : diff;
  }
}

class _DialTicksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final paint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.4)
      ..strokeWidth = 2;

    for (var i = 0; i < 360; i += 30) {
      final angle = i * math.pi / 180;
      final outer = center + Offset(math.sin(angle), -math.cos(angle)) * radius;
      final inner = center + Offset(math.sin(angle), -math.cos(angle)) * (radius - 10);
      canvas.drawLine(inner, outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
