import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Renders [text] with every case-insensitive occurrence of [query]
/// highlighted. Falls back to plain text when [query] is empty.
class HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextDirection? textDirection;
  final TextAlign textAlign;

  const HighlightedText({
    super.key,
    required this.text,
    required this.query,
    this.style,
    this.maxLines,
    this.overflow,
    this.textDirection,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow, textDirection: textDirection, textAlign: textAlign);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = trimmedQuery.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) spans.add(TextSpan(text: text.substring(start, index)));
      spans.add(TextSpan(
        text: text.substring(index, index + trimmedQuery.length),
        style: TextStyle(backgroundColor: AppColors.accentGold.withValues(alpha: 0.35), fontWeight: FontWeight.w700),
      ));
      start = index + trimmedQuery.length;
    }

    return RichText(
      textDirection: textDirection ?? Directionality.of(context),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      text: TextSpan(style: style ?? DefaultTextStyle.of(context).style, children: spans),
    );
  }
}
