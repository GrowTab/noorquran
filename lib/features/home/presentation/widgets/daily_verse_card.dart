import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/daily_verse.dart';

/// "Daily Verse" card: today's featured Ayah with Arabic text + translation.
class DailyVerseCard extends StatelessWidget {
  final DailyVerse verse;

  const DailyVerseCard({super.key, required this.verse});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: AppColors.accentGold),
              const SizedBox(width: 6),
              Text('Verse of the Day', style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            verse.arabicText,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.arabicAyah(fontSize: 24),
          ),
          const SizedBox(height: 12),
          Text(verse.translationText, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            '${verse.surahNameEnglish} : ${verse.ayahNumberInSurah}',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.08, end: 0);
  }
}
