import 'dart:math' as math;

import 'package:flutter/material.dart';

class IslamicPatternArt extends StatelessWidget {
  final double size;
  final Color color;

  const IslamicPatternArt({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PatternPainter(color: color)),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final Color color;

  const _PatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;

    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final factor in [1.0, 0.78, 0.56]) {
      canvas.drawCircle(center, radius * factor, ringPaint);
    }

    final starPaint = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final rotation in [0.0, math.pi / 8]) {
      final path = Path();
      for (var i = 0; i < 8; i++) {
        final angle = rotation + (i * math.pi / 4);
        final point = Offset(center.dx + radius * 0.9 * math.cos(angle), center.dy + radius * 0.9 * math.sin(angle));
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) => oldDelegate.color != color;
}
