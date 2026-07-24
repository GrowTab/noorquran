import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/search_result.dart';

/// A single Ayah match, with the search keyword highlighted within the
/// matched text snippet returned by the API.
class SearchResultTile extends StatelessWidget {
  final SearchResult result;
  final String keyword;
  final VoidCallback onTap;

  const SearchResultTile({super.key, required this.result, required this.keyword, required this.onTap});

  List<TextSpan> _highlighted(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodyMedium?.copyWith(height: 1.5);
    final highlightStyle = baseStyle?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary);

    if (keyword.trim().isEmpty) return [TextSpan(text: result.matchedText, style: baseStyle)];

    final text = result.matchedText;
    final lowerText = text.toLowerCase();
    final lowerKeyword = keyword.trim().toLowerCase();

    final spans = <TextSpan>[];
    var start = 0;
    var index = lowerText.indexOf(lowerKeyword, start);

    while (index != -1) {
      if (index > start) spans.add(TextSpan(text: text.substring(start, index), style: baseStyle));
      spans.add(TextSpan(text: text.substring(index, index + lowerKeyword.length), style: highlightStyle));
      start = index + lowerKeyword.length;
      index = lowerText.indexOf(lowerKeyword, start);
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start), style: baseStyle));

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.lgRadius,
        child: InkWell(
          borderRadius: AppRadius.lgRadius,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.accentGold.withValues(alpha: 0.12),
                        borderRadius: AppRadius.smRadius,
                      ),
                      child: Text(
                        '${result.surahNameEnglish} : ${result.ayahNumberInSurah}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.accentGold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                RichText(text: TextSpan(children: _highlighted(context))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
