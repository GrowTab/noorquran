import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/ayah_card.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../audio/presentation/utils/audio_track_builder.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../collections/domain/entities/collection.dart';
import '../../../collections/presentation/widgets/collection_picker_sheet.dart';
import '../../../notes/presentation/screens/note_editor_sheet.dart';
import '../../../reading_progress/presentation/providers/reading_progress_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../sharing/presentation/screens/verse_share_screen.dart';
import '../providers/juz_providers.dart';

class JuzReaderScreen extends ConsumerWidget {
  final int juzNumber;

  const JuzReaderScreen({super.key, required this.juzNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(juzDetailProvider(juzNumber));
    final fontSize = ref.watch(juzReaderFontSizeProvider);
    final playerState = ref.watch(audioPlayerControllerProvider);
    final currentTrack = playerState.currentTrack;
    final settings = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Juz $juzNumber'),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            // juzReaderFontSizeProvider re-derives from settingsNotifierProvider,
            // so persisting here keeps it in sync with Settings and the
            // Surah/Tafsir readers instead of drifting independently.
            onPressed: () =>
                ref.read(settingsNotifierProvider.notifier).setArabicFontSize((fontSize - 2).clamp(16, 40)),
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: 'Increase font size',
            onPressed: () =>
                ref.read(settingsNotifierProvider.notifier).setArabicFontSize((fontSize + 2).clamp(16, 40)),
            icon: const Icon(Icons.text_increase),
          ),
          IconButton(
            tooltip: 'Mark Juz as read',
            onPressed: detail.maybeWhen(
              data: (d) => () => ref
                  .read(readingProgressNotifierProvider.notifier)
                  .logAyahsRead(d.ayahs.map((a) => a.ayah.globalNumber).toList()),
              orElse: () => null,
            ),
            icon: const Icon(Icons.check_circle_outline),
          ),
        ],
      ),
      body: detail.when(
        data: (d) => ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: d.ayahs.length,
          itemBuilder: (context, index) {
            final juzAyah = d.ayahs[index];
            final isNewSurah = index == 0 || d.ayahs[index - 1].surahNumber != juzAyah.surahNumber;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isNewSurah)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md, top: AppSpacing.xs),
                    child: Text(
                      juzAyah.surahNameEnglish,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                AyahCard(
                  ayah: juzAyah.ayah,
                  surahNameEnglish: juzAyah.surahNameEnglish,
                  arabicFontSize: fontSize,
                  lineHeight: settings.lineHeight,
                  showTranslation: settings.showTranslation,
                  showVerseNumber: settings.showVerseNumbers,
                  isBookmarked: ref.watch(isBookmarkedProvider(juzAyah.ayah.globalNumber)),
                  isPlaying: currentTrack != null && currentTrack.globalAyahNumber == juzAyah.ayah.globalNumber,
                  onPlay: () {
                    final isPlaying =
                        currentTrack != null && currentTrack.globalAyahNumber == juzAyah.ayah.globalNumber;
                    if (isPlaying) {
                      ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
                    } else {
                      final reciter = ref.read(selectedReciterProvider);
                      final queue = AudioTrackBuilder.fromJuzDetail(d, reciter.edition);
                      ref.read(audioPlayerControllerProvider.notifier).playQueue(queue, startIndex: index);
                    }
                  },
                  onBookmark: () => ref.read(bookmarksNotifierProvider.notifier).toggle(
                        BookmarkedAyah(
                          globalAyahNumber: juzAyah.ayah.globalNumber,
                          surahNumber: juzAyah.surahNumber,
                          surahNameEnglish: juzAyah.surahNameEnglish,
                          surahNameArabic: juzAyah.surahNameEnglish,
                          ayahNumberInSurah: juzAyah.ayah.numberInSurah,
                          arabicText: juzAyah.ayah.arabicText,
                          translationText: juzAyah.ayah.translationText,
                          createdAt: DateTime.now(),
                        ),
                      ),
                  onTafsir: () {},
                  onAddNote: () => NoteEditorSheet.show(
                    context,
                    globalAyahNumber: juzAyah.ayah.globalNumber,
                    surahNumber: juzAyah.surahNumber,
                    surahNameEnglish: juzAyah.surahNameEnglish,
                    ayahNumberInSurah: juzAyah.ayah.numberInSurah,
                  ),
                  onAddToCollection: () => CollectionPickerSheet.show(
                    context,
                    ayah: CollectionAyah(
                      globalAyahNumber: juzAyah.ayah.globalNumber,
                      surahNumber: juzAyah.surahNumber,
                      surahNameEnglish: juzAyah.surahNameEnglish,
                      surahNameArabic: juzAyah.surahNameEnglish,
                      ayahNumberInSurah: juzAyah.ayah.numberInSurah,
                      arabicText: juzAyah.ayah.arabicText,
                      translationText: juzAyah.ayah.translationText,
                      addedAt: DateTime.now(),
                    ),
                  ),
                  onShareAsImage: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => VerseShareScreen(
                        arabicText: juzAyah.ayah.arabicText,
                        translationText: juzAyah.ayah.translationText,
                        surahNameEnglish: juzAyah.surahNameEnglish,
                        ayahNumberInSurah: juzAyah.ayah.numberInSurah,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 6,
          itemBuilder: (context, index) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: AppSkeleton(height: 140),
          ),
        ),
        error: (error, stack) => ErrorRetryView(
          message: 'Could not load this Juz. Check your connection.',
          onRetry: () => ref.invalidate(juzDetailProvider(juzNumber)),
        ),
      ),
    );
  }
}
