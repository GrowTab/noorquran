import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A gradient backdrop overlaid with a repeating geometric star motif,
/// evoking traditional Islamic tile work. Purely decorative and cheap to
/// paint (static geometry, no per-frame rebuilds).
class IslamicPatternBackground extends StatelessWidget {
  const IslamicPatternBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [AppColors.primaryDark, Color(0xFF0C2620), AppColors.backgroundDark]
              : const [AppColors.primaryDark, AppColors.primary, AppColors.secondaryDark],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _IslamicPatternPainter(
                lineColor: AppColors.accentGold.withValues(alpha: isDark ? 0.08 : 0.12),
              ),
            ),
          ),
          ?child,
        ],
      ),
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  const _IslamicPatternPainter({required this.lineColor});

  final Color lineColor;

  static const double _tile = 64;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var y = -_tile; y < size.height + _tile; y += _tile) {
      for (var x = -_tile; x < size.width + _tile; x += _tile) {
        _drawStar(canvas, paint, Offset(x, y), _tile / 2.4);
      }
    }
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double radius) {
    const points = 8;
    final path = Path();
    for (var i = 0; i < points; i++) {
      final angle = (i * 2 * math.pi) / points;
      final r = i.isEven ? radius : radius * 0.55;
      final offset = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        path.moveTo(offset.dx, offset.dy);
      } else {
        path.lineTo(offset.dx, offset.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _IslamicPatternPainter oldDelegate) => oldDelegate.lineColor != lineColor;
}
