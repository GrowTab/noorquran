import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/share_card_options.dart';

/// The visual verse card rendered for sharing — Arabic text (+ optional
/// translation), a Surah reference, and a background matching the chosen
/// [ShareCardOptions.backgroundStyle].
class VerseShareCard extends StatelessWidget {
  final String arabicText;
  final String translationText;
  final String surahNameEnglish;
  final int ayahNumberInSurah;
  final ShareCardOptions options;

  const VerseShareCard({
    super.key,
    required this.arabicText,
    required this.translationText,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
    required this.options,
  });

  Decoration get _background {
    switch (options.backgroundStyle) {
      case ShareBackgroundStyle.solid:
      case ShareBackgroundStyle.pattern:
        return const BoxDecoration(color: AppColors.primaryDark);
      case ShareBackgroundStyle.gradient:
        return const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: options.format.aspectRatio,
      child: Container(
        decoration: _background,
        padding: const EdgeInsets.all(28),
        child: Stack(
          children: [
            if (options.backgroundStyle == ShareBackgroundStyle.pattern)
              Positioned.fill(child: CustomPaint(painter: _IslamicPatternPainter())),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.format_quote, color: AppColors.accentGold, size: 28),
                            const SizedBox(height: 16),
                            Text(
                              arabicText,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: AppTextStyles.arabicAyah(fontSize: 26, color: Colors.white, height: 1.7),
                            ),
                            if (options.showTranslation) ...[
                              const SizedBox(height: 16),
                              Text(
                                translationText,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Container(height: 1, width: 48, color: AppColors.accentGold),
                            const SizedBox(height: 12),
                            Text(
                              '$surahNameEnglish : $ayahNumberInSurah',
                              style: const TextStyle(
                                color: AppColors.accentGold,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A repeating 8-point star motif, drawn procedurally so the "pattern"
/// background doesn't depend on a bundled image asset.
class _IslamicPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentGold.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const spacing = 56.0;
    for (double y = -spacing; y < size.height + spacing; y += spacing) {
      for (double x = -spacing; x < size.width + spacing; x += spacing) {
        _drawStar(canvas, paint, Offset(x, y), spacing * 0.4);
      }
    }
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (math.pi / 4) * i;
      final r = i.isEven ? radius : radius * 0.45;
      final point = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
