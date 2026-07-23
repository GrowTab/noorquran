import 'package:flutter/material.dart';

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
    final baseStyle = theme.textTheme.bodyMedium;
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
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${result.surahNameEnglish} : ${result.ayahNumberInSurah}',
                style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline),
              ),
              const SizedBox(height: 6),
              RichText(text: TextSpan(children: _highlighted(context))),
            ],
          ),
        ),
      ),
    );
  }
}
