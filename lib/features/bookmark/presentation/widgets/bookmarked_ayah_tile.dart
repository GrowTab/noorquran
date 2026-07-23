import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/bookmarked_ayah.dart';

/// A single saved Ayah in the Bookmarks list, swipeable to remove.
class BookmarkedAyahTile extends StatelessWidget {
  final BookmarkedAyah ayah;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const BookmarkedAyahTile({super.key, required this.ayah, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey(ayah.globalAyahNumber),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: theme.colorScheme.error, borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${ayah.surahNameEnglish} : ${ayah.ayahNumberInSurah}',
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline),
                    ),
                    Icon(Icons.bookmark, size: 18, color: theme.colorScheme.primary),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ayah.arabicText,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.arabicAyah(fontSize: 22),
                ),
                const SizedBox(height: 8),
                Text(ayah.translationText, style: theme.textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
