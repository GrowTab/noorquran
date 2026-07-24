import 'package:flutter/material.dart';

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            word.arabicText,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.arabicAyah(fontSize: 34, height: 1.3),
          ),
          const SizedBox(height: 16),
          _row(theme, 'Meaning', word.translation ?? 'Not available from this source.'),
          _row(theme, 'Transliteration', word.transliteration ?? 'Not available from this source.'),
          _row(theme, 'Root', word.root ?? 'Not available from this source.'),
          _row(theme, 'Morphology', word.morphology ?? 'Not available from this source.'),
        ],
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            Text(value, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
}
