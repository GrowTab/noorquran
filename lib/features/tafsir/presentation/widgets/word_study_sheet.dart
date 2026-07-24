import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/word_translation.dart';

/// Bottom sheet shown when a word is tapped in the word-by-word view.
/// Only displays fields the API actually returned — root/morphology are
/// explicitly marked unavailable rather than guessed.
class WordStudySheet extends StatelessWidget {
  final WordTranslation word;

  const WordStudySheet({super.key, required this.word});

  static void show(BuildContext context, WordTranslation word) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => WordStudySheet(word: word),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.08),
              borderRadius: AppRadius.mdRadius,
            ),
            child: Text(
              word.arabicText,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: AppTextStyles.arabicAyah(fontSize: 34, height: 1.3),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _row(theme, 'Meaning', word.translation ?? 'Not available from this source.'),
          _row(theme, 'Transliteration', word.transliteration ?? 'Not available from this source.'),
          _row(theme, 'Root', word.root ?? 'Not available from this source.'),
          _row(theme, 'Morphology', word.morphology ?? 'Not available from this source.'),
        ],
      ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.06, end: 0),
    );
  }

  Widget _row(ThemeData theme, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge?.copyWith(color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(value, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
}
