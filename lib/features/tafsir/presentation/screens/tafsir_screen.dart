import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../audio/presentation/utils/audio_track_builder.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../notes/presentation/screens/note_editor_sheet.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../providers/tafsir_providers.dart';
import '../widgets/tafsir_source_dropdown.dart';
import '../widgets/word_by_word_view.dart';

/// Deep-dive Tafsir & study screen for a single Ayah: Arabic text,
/// translation, word-by-word, audio, the selected Tafsir's commentary, and
/// the full complement of reading-support actions (navigation, bookmark,
/// share, copy, notes, font size, reader-mode dark toggle).
class TafsirScreen extends ConsumerWidget {
  final int surahNumber;
  final int ayahNumberInSurah;

  const TafsirScreen({super.key, required this.surahNumber, required this.ayahNumberInSurah});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(surahDetailProvider(surahNumber));
    final fontSize = ref.watch(tafsirFontSizeProvider);
    final readerMode = ref.watch(tafsirReaderModeProvider);
    final sourcesAsync = ref.watch(tafsirSourcesProvider);
    final preferredSourceId = ref.watch(preferredTafsirSourceProvider);

    final content = Scaffold(
      appBar: AppBar(
        title: Text('Tafsir $surahNumber:$ayahNumberInSurah'),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            onPressed: () =>
                ref.read(tafsirFontSizeProvider.notifier).state = (fontSize - 2).clamp(16, 40),
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: 'Increase font size',
            onPressed: () =>
                ref.read(tafsirFontSizeProvider.notifier).state = (fontSize + 2).clamp(16, 40),
            icon: const Icon(Icons.text_increase),
          ),
          IconButton(
            tooltip: readerMode ? 'Exit Reader Mode' : 'Reader Mode',
            onPressed: () => ref.read(tafsirReaderModeProvider.notifier).state = !readerMode,
            icon: Icon(readerMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: detail.when(
        data: (d) {
          final ayahIndex = d.ayahs.indexWhere((a) => a.numberInSurah == ayahNumberInSurah);
          if (ayahIndex == -1) {
            return ErrorRetryView(
              message: 'This Ayah could not be found in this Surah.',
              onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
            );
          }
          final ayah = d.ayahs[ayahIndex];
          final verseKey = '$surahNumber:$ayahNumberInSurah';
          final playerState = ref.watch(audioPlayerControllerProvider);
          final isPlaying = playerState.currentTrack?.globalAyahNumber == ayah.globalNumber;
          final isBookmarked = ref.watch(isBookmarkedProvider(ayah.globalNumber));
          final wordsAsync = ref.watch(wordByWordProvider(verseKey));

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Previous Ayah',
                      onPressed: ayahIndex > 0
                          ? () => context.pushReplacementTafsir(surahNumber, d.ayahs[ayahIndex - 1].numberInSurah)
                          : null,
                      icon: const Icon(Icons.arrow_back_ios_new),
                    ),
                    Text(d.nameEnglish, style: Theme.of(context).textTheme.titleMedium),
                    IconButton(
                      tooltip: 'Next Ayah',
                      onPressed: ayahIndex < d.ayahs.length - 1
                          ? () => context.pushReplacementTafsir(surahNumber, d.ayahs[ayahIndex + 1].numberInSurah)
                          : null,
                      icon: const Icon(Icons.arrow_forward_ios),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  ayah.arabicText,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.arabicAyah(fontSize: fontSize, height: 1.9),
                ),
                const SizedBox(height: 12),
                Text(ayah.translationText, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 12),
                wordsAsync.when(
                  data: (words) => words.isEmpty
                      ? const SizedBox.shrink()
                      : WordByWordView(words: words),
                  loading: () => const ShimmerBox(height: 60),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      tooltip: isPlaying ? 'Pause' : 'Play recitation',
                      onPressed: () {
                        if (isPlaying) {
                          ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
                        } else {
                          final reciter = ref.read(selectedReciterProvider);
                          final queue = AudioTrackBuilder.fromSurahDetail(d, reciter.edition);
                          ref.read(audioPlayerControllerProvider.notifier).playQueue(queue, startIndex: ayahIndex);
                        }
                      },
                      icon: Icon(isPlaying ? Icons.pause_circle_filled : Icons.play_circle_outline, size: 36),
                    ),
                    IconButton(
                      tooltip: 'Bookmark',
                      onPressed: () => ref.read(bookmarksNotifierProvider.notifier).toggle(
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
                      icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
                    ),
                    IconButton(
                      tooltip: 'Share',
                      onPressed: () => Share.share('${ayah.arabicText}\n\n${ayah.translationText}\n\n— ${d.nameEnglish} : $ayahNumberInSurah'),
                      icon: const Icon(Icons.share_outlined),
                    ),
                    IconButton(
                      tooltip: 'Copy',
                      onPressed: () => Clipboard.setData(
                        ClipboardData(text: '${ayah.arabicText}\n\n${ayah.translationText}'),
                      ),
                      icon: const Icon(Icons.copy_outlined),
                    ),
                    IconButton(
                      tooltip: 'Add note',
                      onPressed: () => NoteEditorSheet.show(
                        context,
                        globalAyahNumber: ayah.globalNumber,
                        surahNumber: d.number,
                        surahNameEnglish: d.nameEnglish,
                        ayahNumberInSurah: ayah.numberInSurah,
                      ),
                      icon: const Icon(Icons.note_add_outlined),
                    ),
                    IconButton(
                      tooltip: 'Surah introduction',
                      onPressed: () => context.pushSurahIntroduction(surahNumber),
                      icon: const Icon(Icons.info_outline),
                    ),
                  ],
                ),
                const Divider(height: 32),
                sourcesAsync.when(
                  data: (sources) {
                    if (sources.isEmpty) {
                      return const Text('No Tafsir sources are currently available.');
                    }
                    final selectedId = preferredSourceId ?? sources.first.id;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TafsirSourceDropdown(
                          sources: sources,
                          selectedId: selectedId,
                          onChanged: (id) => ref.read(preferredTafsirSourceProvider.notifier).select(id),
                        ),
                        const SizedBox(height: 16),
                        Consumer(
                          builder: (context, ref, _) {
                            final tafsirAsync = ref.watch(
                              tafsirContentProvider((resourceId: selectedId, verseKey: verseKey)),
                            );
                            return tafsirAsync.when(
                              data: (tafsir) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tafsir.text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6)),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Source: ${tafsir.resourceName}${tafsir.authorName.isNotEmpty ? ' — ${tafsir.authorName}' : ''}',
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                  ),
                                ],
                              ),
                              loading: () => const ShimmerBox(height: 160),
                              error: (error, _) => ErrorRetryView(
                                message: 'Could not load Tafsir for this Ayah. Check your connection.',
                                onRetry: () => ref.invalidate(
                                  tafsirContentProvider((resourceId: selectedId, verseKey: verseKey)),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                  loading: () => const ShimmerBox(height: 220),
                  error: (error, _) => ErrorRetryView(
                    message: 'Could not load Tafsir sources. Check your connection.',
                    onRetry: () => ref.invalidate(tafsirSourcesProvider),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: ShimmerBox(height: 300),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this Surah. Check your connection.',
          onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
        ),
      ),
    );

    if (!readerMode) return content;

    return Theme(
      data: ThemeData.dark(useMaterial3: true).copyWith(
        textTheme: AppTextStyles.textTheme(Colors.white70),
      ),
      child: content,
    );
  }
}
