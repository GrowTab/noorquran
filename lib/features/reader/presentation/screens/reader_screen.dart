import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/ayah_card.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../audio/presentation/utils/audio_track_builder.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../collections/domain/entities/collection.dart';
import '../../../collections/presentation/widgets/collection_picker_sheet.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../notes/presentation/screens/note_editor_sheet.dart';
import '../../../reading_progress/presentation/providers/reading_progress_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../sharing/presentation/screens/verse_share_screen.dart';
import '../providers/reader_providers.dart';

const _totalSurahs = 114;

/// The Surah reader: Arabic text + translation for every Ayah, with
/// per-Ayah play/bookmark/copy/share/tafsir actions and a font-size control.
class ReaderScreen extends ConsumerWidget {
  final int surahNumber;

  const ReaderScreen({super.key, required this.surahNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(surahDetailProvider(surahNumber));
    final fontSize = ref.watch(readerFontSizeProvider);
    final playerState = ref.watch(audioPlayerControllerProvider);
    final currentTrack = playerState.currentTrack;
    final settings = ref.watch(settingsNotifierProvider);

    detail.whenData((d) {
      // Deferred past the build phase (idempotent — updatePosition no-ops
      // when the position hasn't actually changed) since providers can't be
      // mutated synchronously while another widget is building.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final firstAyah = d.ayahs.first;
        ref.read(lastReadNotifierProvider.notifier).updatePosition(
              surahNumber: d.number,
              surahNameArabic: d.nameArabic,
              surahNameEnglish: d.nameEnglish,
              ayahNumber: firstAyah.numberInSurah,
              page: firstAyah.page,
            );
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: detail.when(
          data: (d) => Text(d.nameEnglish),
          loading: () => const Text('Loading…'),
          error: (error, stack) => const Text('Surah'),
        ),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            onPressed: () => ref.read(readerFontSizeProvider.notifier).state =
                (fontSize - 2).clamp(16, 40),
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: 'Increase font size',
            onPressed: () => ref.read(readerFontSizeProvider.notifier).state =
                (fontSize + 2).clamp(16, 40),
            icon: const Icon(Icons.text_increase),
          ),
          IconButton(
            tooltip: 'Mark Surah as read',
            onPressed: detail.maybeWhen(
              data: (d) => () {
                ref
                    .read(readingProgressNotifierProvider.notifier)
                    .logAyahsRead(d.ayahs.map((a) => a.globalNumber).toList());

                final nextSurah = d.number + 1;
                if (nextSurah > _totalSurahs) return;

                // The next Surah's ReaderScreen records its own position
                // (with the correct name/page) once it loads.
                context.replaceSurah(nextSurah);
              },
              orElse: () => null,
            ),
            icon: const Icon(Icons.check_circle_outline),
          ),
        ],
      ),
      body: detail.when(
        data: (d) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(d.nameArabic, style: AppTextStyles.arabicAyah(fontSize: 30, height: 1)),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: d.ayahs.length,
                itemBuilder: (context, index) {
                  final ayah = d.ayahs[index];
                  final isPlaying = currentTrack != null && currentTrack.globalAyahNumber == ayah.globalNumber;
                  final isBookmarked = ref.watch(isBookmarkedProvider(ayah.globalNumber));
                  return AyahCard(
                    ayah: ayah,
                    surahNameEnglish: d.nameEnglish,
                    arabicFontSize: fontSize,
                    lineHeight: settings.lineHeight,
                    showTranslation: settings.showTranslation,
                    showVerseNumber: settings.showVerseNumbers,
                    isBookmarked: isBookmarked,
                    isPlaying: isPlaying,
                    onPlay: () {
                      if (isPlaying) {
                        ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
                      } else {
                        final reciter = ref.read(selectedReciterProvider);
                        final queue = AudioTrackBuilder.fromSurahDetail(d, reciter.edition);
                        ref.read(audioPlayerControllerProvider.notifier).playQueue(queue, startIndex: index);
                      }
                    },
                    onBookmark: () => ref.read(bookmarksNotifierProvider.notifier).toggle(
                          BookmarkedAyah(
                            globalAyahNumber: ayah.globalNumber,
                            surahNumber: d.number,
                            surahNameEnglish: d.nameEnglish,
                            surahNameArabic: d.nameArabic,
                            ayahNumberInSurah: ayah.numberInSurah,
                            arabicText: ayah.arabicText,
                            translationText: ayah.translationText,
                            createdAt: DateTime.now(),
                          ),
                        ),
                    onTafsir: () {},
                    onAddNote: () => NoteEditorSheet.show(
                      context,
                      globalAyahNumber: ayah.globalNumber,
                      surahNumber: d.number,
                      surahNameEnglish: d.nameEnglish,
                      ayahNumberInSurah: ayah.numberInSurah,
                    ),
                    onAddToCollection: () => CollectionPickerSheet.show(
                      context,
                      ayah: CollectionAyah(
                        globalAyahNumber: ayah.globalNumber,
                        surahNumber: d.number,
                        surahNameEnglish: d.nameEnglish,
                        surahNameArabic: d.nameArabic,
                        ayahNumberInSurah: ayah.numberInSurah,
                        arabicText: ayah.arabicText,
                        translationText: ayah.translationText,
                        addedAt: DateTime.now(),
                      ),
                    ),
                    onShareAsImage: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VerseShareScreen(
                          arabicText: ayah.arabicText,
                          translationText: ayah.translationText,
                          surahNameEnglish: d.nameEnglish,
                          ayahNumberInSurah: ayah.numberInSurah,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          itemBuilder: (context, index) => const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: ShimmerBox(height: 140),
          ),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this Surah. Check your connection.',
          onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
        ),
      ),
    );
  }
}
