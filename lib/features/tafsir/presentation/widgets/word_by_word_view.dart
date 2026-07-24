import 'package:flutter/material.dart';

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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        textDirection: TextDirection.rtl,
        children: words
            .map(
              (word) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => WordStudySheet.show(context, word),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      children: [
                        Text(word.arabicText, style: AppTextStyles.arabicAyah(fontSize: 24, height: 1.2)),
                        const SizedBox(height: 4),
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
            )
            .toList(),
      ),
    );
  }
}
