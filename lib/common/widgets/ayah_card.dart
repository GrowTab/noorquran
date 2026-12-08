import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/reader/domain/entities/ayah.dart';

class AyahCard extends StatelessWidget {
  final Ayah ayah;
  final String surahNameEnglish;
  final double arabicFontSize;
  final bool isBookmarked;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onTafsir;
  final double lineHeight;
  final bool showTranslation;
  final bool showVerseNumber;
  final VoidCallback? onAddNote;
  final VoidCallback? onAddToCollection;
  final VoidCallback? onShareAsImage;

  /// Replaces the plain Arabic text, e.g. with a word by word interactive one.
  final Widget? arabicWidget;

  const AyahCard({
    super.key,
    required this.ayah,
    required this.surahNameEnglish,
    required this.arabicFontSize,
    required this.isBookmarked,
    required this.isPlaying,
    required this.onPlay,
    required this.onBookmark,
    required this.onTafsir,
    this.lineHeight = 1.9,
    this.showTranslation = true,
    this.showVerseNumber = true,
    this.onAddNote,
    this.onAddToCollection,
    this.onShareAsImage,
    this.arabicWidget,
  });

  String get _shareText => '${ayah.arabicText}\n\n${ayah.translationText}\n\n— $surahNameEnglish : ${ayah.numberInSurah}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: isPlaying ? AppColors.accentGold.withValues(alpha: 0.08) : theme.colorScheme.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(
          color: isPlaying ? AppColors.accentGold.withValues(alpha: 0.5) : theme.colorScheme.onSurface.withValues(alpha: 0.06),
          width: isPlaying ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showVerseNumber)
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isPlaying ? AppColors.accentGold.withValues(alpha: 0.18) : theme.colorScheme.surfaceContainerHigh,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${ayah.numberInSurah}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isPlaying ? AppColors.accentGold : theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                tooltip: 'Play',
                onPressed: onPlay,
                icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_outline),
              ),
              IconButton(
                tooltip: 'Bookmark',
                onPressed: onBookmark,
                icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
              ),
              IconButton(
                tooltip: 'Share',
                onPressed: () => Share.share(_shareText),
                icon: const Icon(Icons.share_outlined),
              ),
              PopupMenuButton<VoidCallback>(
                tooltip: 'More',
                icon: const Icon(Icons.more_vert),
                onSelected: (action) => action(),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: () => Clipboard.setData(ClipboardData(text: _shareText)),
                    child: const Row(
                      children: [
                        Icon(Icons.copy_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Copy'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: onTafsir,
                    child: const Row(
                      children: [
                        Icon(Icons.menu_book_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Tafsir'),
                      ],
                    ),
                  ),
                  if (onAddNote != null)
                    PopupMenuItem(
                      value: onAddNote,
                      child: const Row(
                        children: [
                          Icon(Icons.note_add_outlined, size: 20),
                          SizedBox(width: 12),
                          Text('Add Note'),
                        ],
                      ),
                    ),
                  if (onAddToCollection != null)
                    PopupMenuItem(
                      value: onAddToCollection,
                      child: const Row(
                        children: [
                          Icon(Icons.folder_open_outlined, size: 20),
                          SizedBox(width: 12),
                          Text('Add to Collection'),
                        ],
                      ),
                    ),
                  if (onShareAsImage != null)
                    PopupMenuItem(
                      value: onShareAsImage,
                      child: const Row(
                        children: [
                          Icon(Icons.image_outlined, size: 20),
                          SizedBox(width: 12),
                          Text('Share as Image'),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: arabicWidget ??
                Text(
                  ayah.arabicText,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.arabicAyah(fontSize: arabicFontSize, height: lineHeight),
                ),
          ),
          if (showTranslation) ...[
            const SizedBox(height: AppSpacing.md),
            Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.06)),
            const SizedBox(height: AppSpacing.sm),
            Text(ayah.translationText, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
