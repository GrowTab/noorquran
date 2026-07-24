import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/word_translation.dart';
import 'word_study_sheet.dart';

/// Word-by-word row: each Arabic word sits above its short translation and
/// is tappable to open the full Word Study sheet.
class WordByWordView extends StatelessWidget {
  final List<WordTranslation> words;

  const WordByWordView({super.key, required this.words});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        textDirection: TextDirection.rtl,
        children: words
            .map(
              (word) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Material(
                  color: theme.colorScheme.surfaceContainerHigh.withValues(alpha: isDark ? 0.5 : 0.9),
                  borderRadius: AppRadius.mdRadius,
                  child: InkWell(
                    borderRadius: AppRadius.mdRadius,
                    onTap: () => WordStudySheet.show(context, word),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          Text(
                            word.arabicText,
                            style: AppTextStyles.arabicAyah(fontSize: 24, height: 1.2, color: AppColors.primary),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            word.translation ?? '—',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
